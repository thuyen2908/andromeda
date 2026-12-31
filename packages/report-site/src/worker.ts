// The program at Cloudflare that shows the files of the bucket. `mise run report:setup` puts it online.

/** The part of Cloudflare's bucket that we use, see https://developers.cloudflare.com/r2/api/workers/workers-api-reference/ */
export interface Bucket {
  get(key: string, options: { onlyIf: Headers; range?: Headers }): Promise<StoredFile | null>;
  head(key: string): Promise<{ size: number } | null>;
}
interface StoredFile {
  size: number;
  httpEtag: string;
  /** What is in `body`. It is there also for a whole file. */
  range?: { offset: number; length: number };
  writeHttpMetadata(headers: Headers): void;
  /** Missing when the browser has this version already. */
  body?: ReadableStream;
}

/**
 * Where the part starts that a browser asks for, or 0 when it asks for the end of a file.
 * A server may ignore everything else, such as several parts at once.
 */
function startOfPart(range: string | null): number | undefined {
  const [, first, last] = /^bytes=(\d*)-(\d*)$/.exec(range ?? "") ?? [];
  if (first) return !last || Number(first) <= Number(last) ? Number(first) : undefined;
  return Number(last) > 0 ? 0 : undefined;
}

const afterTheEnd = (size: number) =>
  new Response(null, { status: 416, headers: { "Content-Range": `bytes */${size}` } });

const hash = async (text: string) =>
  new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text))).join();

/** One login for everyone. Without a password in the settings of the program, nobody gets in. */
async function mayRead(request: Request, password: string | undefined): Promise<boolean> {
  if (!password) return false;
  const right = `Basic ${btoa(`andromeda:${password}`)}`;
  // Hashes, because comparing the texts takes longer the more of the password is right.
  return (await hash(request.headers.get("Authorization") ?? "")) === (await hash(right));
}

interface Settings {
  REPORTS: Bucket;
  /** `mise run report:setup` takes it from fnox.toml. */
  REPORTS_PASSWORD?: string;
}

export default {
  async fetch(request: Request, { REPORTS, REPORTS_PASSWORD }: Settings): Promise<Response> {
    if (!(await mayRead(request, REPORTS_PASSWORD))) {
      const headers = { "WWW-Authenticate": 'Basic realm="Andromeda Report"' };
      return new Response("This page needs the username and the password of the reports.", {
        status: 401,
        headers,
      });
    }
    if (!["GET", "HEAD"].includes(request.method)) return new Response("Only for reading.", { status: 405 });
    const { pathname } = new URL(request.url);
    const key = pathname.endsWith("/") ? `${pathname.slice(1)}index.html` : pathname.slice(1);
    const isAttachment = pathname.includes("/data/attachments/");
    // A player jumps in a video by asking for a part. Only attachments, because the name of one never gets another content.
    // So a part always fits the parts that the browser has already.
    const start = startOfPart(request.headers.get("Range"));
    const part = isAttachment && request.method === "GET" && start !== undefined;

    let file: StoredFile | null;
    try {
      file = await REPORTS.get(key, {
        onlyIf: request.headers,
        ...(part ? { range: request.headers } : {}),
      });
    } catch (error) {
      // The number of Cloudflare for a part after the end of the file. `wrangler dev` sends the whole file instead, see below.
      if (!part || !String(error).includes("(10039)")) throw error;
      return afterTheEnd((await REPORTS.head(key))?.size ?? 0);
    }
    if (!file) {
      const headers = { "Content-Type": "text/html; charset=utf-8" };
      const text = `<!DOCTYPE html><title>Not here</title><p>This report is not here. Only the newest ones stay. <a href="/runs/">See all runs</a></p>`;
      return new Response(text, { status: 404, headers });
    }

    const headers = new Headers();
    file.writeHttpMetadata(headers);
    headers.set("ETag", file.httpEtag);
    if (isAttachment) headers.set("Accept-Ranges", "bytes");
    // The names of these files change with their content. For the others, the browser asks whether they are still the newest.
    const staysTheSame = isAttachment || pathname.endsWith(".js");
    headers.set("Cache-Control", `private, ${staysTheSame ? "max-age=31536000, immutable" : "no-cache"}`);
    if (!file.body) return new Response(null, { status: 304, headers });
    if (part && start >= file.size) {
      await file.body.cancel();
      return afterTheEnd(file.size);
    }

    const { offset, length } = (part && file.range) || { offset: 0, length: file.size };
    headers.set("Content-Length", `${length}`);
    if (request.method === "HEAD") {
      await file.body.cancel();
      return new Response(null, { headers });
    }
    if (part) headers.set("Content-Range", `bytes ${offset}-${offset + length - 1}/${file.size}`);
    return new Response(file.body, { status: part ? 206 : 200, headers });
  },
};
