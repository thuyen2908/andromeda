import type { Page } from "@playwright/test";

import type { Notes } from "../shared/notes.ts";

declare global {
  interface Window {
    noteMessage: (what: string, text: string) => Promise<void>;
  }
}

/** Notes every message that the app shows, and errors of the server and the browser. Call it before the page opens. */
export async function watch(page: Page, notes: Notes): Promise<void> {
  await page.exposeFunction("noteMessage", (what: string, text: string) => notes.add(what, text));
  await page.addInitScript(() => {
    const seen = new WeakMap<Element, string>();
    const look = () => {
      for (const alert of document.querySelectorAll<HTMLElement>("[role=alert]")) {
        const text = alert.innerText.trim();
        if (!text || seen.get(alert) === text) continue;
        seen.set(alert, text);
        // Next.js tells screen readers in the same way which page is open.
        const what = alert.id === "__next-route-announcer__" ? "page" : "message of the app";
        void window.noteMessage(what, text);
      }
    };
    new MutationObserver(look).observe(document, { childList: true, characterData: true, subtree: true });
  });

  page.on("pageerror", (error) => notes.add("browser error", error.message));
  page.on("console", (message) => {
    if (message.type() === "error") notes.add("browser error", message.text());
  });
  // Only the path, because the server has an address of its own, and the rest can hold a key.
  page.on("response", (response) => {
    if (response.status() < 400) return;
    notes.add(
      "server error",
      `${response.status()} ${response.request().method()} ${new URL(response.url()).pathname}`,
    );
  });
  page.on("requestfailed", (request) => {
    const reason = request.failure()?.errorText ?? "";
    if (reason === "net::ERR_ABORTED") return; // The page itself stopped it, for example to open another one.
    notes.add("no answer", `${reason} ${request.method()} ${new URL(request.url()).pathname}`);
  });
}
