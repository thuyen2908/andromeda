// The program at Cloudflare that shows the files of the bucket. `mise run report:deploy` puts it online.

/** The part of Cloudflare's bucket that we use, see https://developers.cloudflare.com/r2/api/workers/workers-api-reference/ */
export interface Bucket {
  get(key: string, options: { onlyIf: Headers }): Promise<StoredFile | null>;
}
interface StoredFile {
  httpEtag: string;
  writeHttpMetadata(headers: Headers): void;
  /** Missing when the browser has this version already. */
  body?: ReadableStream;
}

export default {
  /** `access` is there only when Cloudflare Access has checked who is asking. */
  async fetch(
    request: Request,
    { REPORTS }: { REPORTS: Bucket },
    { access }: { access?: object },
  ): Promise<Response> {
    // The login page comes before this program. When somebody switches it off, nobody gets in, and not everybody.
    if (!access) return new Response("Only for people who signed in.", { status: 403 });
    if (!["GET", "HEAD"].includes(request.method)) return new Response("Only for reading.", { status: 405 });
    const { pathname } = new URL(request.url);
    const key = pathname.slice(1);
    const file = await REPORTS.get(key === "" || key.endsWith("/") ? `${key}index.html` : key, {
      onlyIf: request.headers,
    });
    if (!file) {
      const headers = { "Content-Type": "text/html; charset=utf-8" };
      const text = `<!DOCTYPE html><title>Not here</title><p>This report is not here. Only the newest ones stay. <a href="/runs/">See all runs</a></p>`;
      return new Response(text, { status: 404, headers });
    }
    const headers = new Headers();
    file.writeHttpMetadata(headers);
    headers.set("ETag", file.httpEtag);
    // The names of these files change with their content. For the others, the browser asks whether they are still the newest.
    const staysTheSame = /\/data\/attachments\/|\.js$/.test(pathname);
    headers.set("Cache-Control", `private, ${staysTheSame ? "max-age=31536000, immutable" : "no-cache"}`);
    return file.body ? new Response(file.body, { headers }) : new Response(null, { status: 304, headers });
  },
};
