// The login of the report site: one username and password for everyone, and a cookie that keeps a browser signed in.
import { colors, text } from "./page.ts";

const week = 7 * 24 * 60 * 60;
/** `__Host-` makes the browser send it only to this address, and only encrypted. */
const cookie = "__Host-login";
const bytes = (value: string) => new TextEncoder().encode(value);

/** Only somebody who knows the password can make it. So a new password signs everyone out. */
async function sign(ends: string, password: string): Promise<string> {
  const algorithm = { name: "HMAC", hash: "SHA-256" };
  const key = await crypto.subtle.importKey("raw", bytes(password), algorithm, false, ["sign"]);
  return [...new Uint8Array(await crypto.subtle.sign("HMAC", key, bytes(ends)))]
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

/** Compares signatures of both, because comparing the texts themselves takes longer the more of them is right. */
const isSame = async (one: string, other: string, password: string): Promise<boolean> =>
  (await sign(one, password)) === (await sign(other, password));

export async function isSignedIn(request: Request, password: string, now = Date.now()): Promise<boolean> {
  const cookies = request.headers.get("Cookie") ?? "";
  const [, ends, signature] = new RegExp(`(?:^|; )${cookie}=(\\d+)\\.(\\w+)(?:;|$)`).exec(cookies) ?? [];
  if (!ends || !signature || Number(ends) < now) return false;
  return isSame(signature, await sign(ends, password), password);
}

/** Answers the form of the login page. Every page has it at its own address, so the browser then opens the page that was asked for. */
export async function signIn(request: Request, password: string, now = Date.now()): Promise<Response> {
  // Something else than our form is a wrong login too.
  const form = await request.formData().catch(() => new FormData());
  const read = (name: string) => {
    const value = form.get(name);
    return typeof value === "string" ? value : "";
  };
  const username = read("username");
  if (username !== "andromeda" || !(await isSame(read("password"), password, password)))
    return loginPage(username);
  const ends = `${now + week * 1000}`;
  const value = `${cookie}=${ends}.${await sign(ends, password)}`;
  return new Response(null, {
    status: 303,
    headers: {
      Location: request.url,
      "Set-Cookie": `${value}; Path=/; Max-Age=${week}; Secure; HttpOnly; SameSite=Lax`,
    },
  });
}

const style = `${colors}
* { box-sizing: border-box; }
body { margin: 0; min-height: 100vh; display: grid; place-items: center; padding: 1.5rem; background: var(--page); color: var(--ink);
  font: 1rem/1.5 system-ui, -apple-system, "Segoe UI", sans-serif; }
main { width: 100%; max-width: 24rem; padding: 2rem; background: var(--card); border: 1px solid var(--line); border-radius: .75rem; }
img { display: block; width: 15rem; max-width: 100%; height: auto; margin: 0 auto 1.75rem; }
label { display: block; margin-bottom: 1rem; font-size: .875rem; font-weight: 600; }
input { display: block; width: 100%; margin-top: .375rem; padding: .625rem .75rem; font: inherit; font-size: 1rem; font-weight: 400;
  color: var(--ink); background: var(--page); border: 1px solid light-dark(#8a8a8a, #707070); border-radius: .5rem; }
input:focus-visible, button:focus-visible { outline: 2px solid var(--link); outline-offset: 1px; }
.wrong { color: var(--bad-ink); font-size: .875rem; margin: 0 0 1rem; } form:has(.wrong) input { border-color: var(--bad-ink); }
button { width: 100%; margin-top: .5rem; padding: .6875rem; font: inherit; font-weight: 600; color: #fff; background: light-dark(#1b64be, #2f76d2); border: 0; border-radius: .5rem; cursor: pointer; }
.hint { margin: 1rem 0 0; text-align: center; font-size: .8125rem; color: var(--quiet); }`;

/** `wrong` is the username of a login that did not work. */
export function loginPage(wrong?: string): Response {
  const isWrong = wrong !== undefined;
  const html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="icon" href="/icon.png">
<title>Sign in, Andromeda Report</title>
<style>${style}</style>
</head>
<body><main>
<h1 style="margin: 0"><img src="/andromeda.webp" alt="Andromeda" width="480" height="116"></h1>
<form method="post">
<label>Username<input name="username" autocomplete="username" autocapitalize="none" spellcheck="false" required${isWrong ? ` value="${text(wrong)}"` : " autofocus"}></label>
<label>Password<input name="password" type="password" autocomplete="current-password" required${isWrong ? " autofocus" : ""}></label>
${isWrong ? `<p class="wrong" role="alert">The username or the password is wrong.</p>` : ""}
<button>Sign in</button>
</form>
<p class="hint">You stay signed in for 1 week.</p>
</main></body>
</html>
`;
  return new Response(html, {
    status: 401,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      // It is at the address of another page, which has to come after the login.
      "Cache-Control": "no-store",
      "Content-Security-Policy":
        "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'",
    },
  });
}
