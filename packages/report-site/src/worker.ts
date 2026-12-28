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
  async fetch(request: Request, { REPORTS }: { REPORTS: Bucket }): Promise<Response> {
    if (!["GET", "HEAD"].includes(request.method)) return new Response("Only for reading.", { status: 405 });
    const { pathname } = new URL(request.url);
    const key = pathname.slice(1);
    const file = await REPORTS.get(key === "" || key.endsWith("/") ? `${key}index.html` : key, {
      onlyIf: request.headers,
    });
    // Search engines should not list the reports.
    const headers = new Headers({ "X-Robots-Tag": "noindex" });
    if (!file) {
      headers.set("Content-Type", "text/html; charset=utf-8");
      const text = `<!DOCTYPE html><title>Not here</title><p>This report is not here. Only the newest ones stay. <a href="/runs/">See all runs</a></p>`;
      return new Response(text, { status: 404, headers });
    }
    file.writeHttpMetadata(headers);
    headers.set("ETag", file.httpEtag);
    // The names of these files change with their content. For the others, the browser asks whether they are still the newest.
    const staysTheSame = /\/data\/attachments\/|\.js$/.test(pathname);
    headers.set("Cache-Control", staysTheSame ? "public, max-age=31536000, immutable" : "no-cache");
    return file.body ? new Response(file.body, { headers }) : new Response(null, { status: 304, headers });
  },
};
