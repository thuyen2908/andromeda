// Gives the page of wasmdroid its files, and the phone in it a way to the internet. Only this computer can reach it.
import { lookup } from "node:dns/promises";
import { once } from "node:events";
import { statSync } from "node:fs";
import { createServer, type IncomingMessage, request, type Server, type ServerResponse } from "node:http";
import { BlockList, connect, isIP, type Socket } from "node:net";
import { extname } from "node:path";
import { pipeline } from "node:stream/promises";

import { type WebSocket, WebSocketServer } from "ws";

import { type Phone, readPart } from "./files.ts";

/** The page is built with this port. */
const port = 8497;
export const pageAddress = `http://127.0.0.1:${port}/`;
/** The phone calls this address to reach `adb` on this computer. No real computer has it, because it is only for documentation. */
export const bridge = { host: "192.0.2.1", port: 7555 };

const types: Record<string, string> = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json",
  ".wasm": "application/wasm",
  ".svg": "image/svg+xml",
};
/** Without these, a browser gives the page no shared memory, and the phone needs it. */
const isolated = {
  "cross-origin-opener-policy": "same-origin",
  "cross-origin-embedder-policy": "require-corp",
  "cross-origin-resource-policy": "same-origin",
  "cache-control": "no-cache",
  // The page looks for this mark, to know that the answer is not an error page of somebody else.
  "x-wasmdroid": "1",
};

/** Only a test takes another port. */
export async function serve(phone: Phone, on = port): Promise<Server> {
  const server = createServer((asked, response) => {
    answer(phone, asked, response).catch(() => response.destroy());
  });
  const sockets = new WebSocketServer({ noServer: true });
  server.on("upgrade", (asked, socket, head) => {
    // Another page in some browser on this computer must not use our way to the internet.
    if (asked.url !== "/wisp/" || asked.headers.origin !== new URL(pageAddress).origin) socket.destroy();
    else sockets.handleUpgrade(asked, socket, head, relay);
  });
  server.listen(on, "127.0.0.1");
  await once(server, "listening");
  return server;
}

async function answer(phone: Phone, asked: IncomingMessage, response: ServerResponse): Promise<void> {
  const { pathname } = new URL(asked.url ?? "/", pageAddress);
  // On its website, the page shows a captcha here. The version for the own computer has none, and only asks.
  if (pathname === "/session") {
    response.writeHead(200, { ...isolated, "content-type": "application/json" }).end('{"ok":true}');
    return;
  }
  const big = phone.big.get(pathname);
  if (big) {
    const { size } = statSync(big);
    // Anything else, such as only the end of a file, gets the whole file.
    const range = /^bytes=(\d+)-(\d*)$/.exec(asked.headers.range ?? "");
    const [, from = "0", to] = range ?? [];
    const start = Number(from);
    const end = to ? Math.min(Number(to), size - 1) : size - 1;
    response.writeHead(range ? 206 : 200, {
      ...isolated,
      "accept-ranges": "bytes",
      "content-type": "application/octet-stream",
      "content-length": end - start + 1,
      etag: `"${size}"`,
      ...(range ? { "content-range": `bytes ${start}-${end}/${size}` } : {}),
    });
    if (asked.method === "HEAD") response.end();
    else await pipeline(readPart(big, start, end), response);
    return;
  }
  const name = pathname === "/" ? "index.html" : pathname.slice(1);
  const file = phone.page[name];
  if (file) response.writeHead(200, { ...isolated, "content-type": types[extname(name)] ?? "text/plain" });
  else response.writeHead(404, isolated);
  response.end(file);
}

// The page speaks Wisp, version 1: many connections in one WebSocket. https://github.com/MercuryWorkshop/wisp-protocol
// Each message is a type, the number of the connection, and the content.
const [open, data, more, close] = [1, 2, 3, 4];
/** How many messages the page may send before it has to wait for us. */
const credit = 128;

function relay(page: WebSocket): void {
  const connections = new Map<number, { socket: Promise<Socket>; got: number }>();
  const send = (type: number, id: number, content: Buffer) => {
    const head = Buffer.alloc(5);
    head.writeUInt8(type);
    head.writeUInt32LE(id, 1);
    page.send(Buffer.concat([head, content]));
  };
  const allowMore = (id: number) => {
    const count = Buffer.alloc(4);
    count.writeUInt32LE(credit);
    send(more, id, count);
  };
  const end = (id: number, reason: number) => {
    if (connections.delete(id)) send(close, id, Buffer.from([reason]));
  };
  const listen = (id: number, socket: Socket) => {
    let look: NodeJS.Timeout | undefined;
    socket.setNoDelay(true);
    socket.on("data", (chunk: Buffer) => {
      send(data, id, chunk);
      // The phone reads slower than the internet sends.
      if (page.bufferedAmount < 2 ** 22) return;
      socket.pause();
      look = setInterval(() => {
        if (page.bufferedAmount > 2 ** 20) return;
        clearInterval(look);
        socket.resume();
      }, 20);
    });
    socket.on("error", () => end(id, 3));
    socket.on("close", () => {
      clearInterval(look);
      end(id, 2);
    });
  };

  page.on("message", (message: Buffer) => {
    const type = message.readUInt8();
    const id = message.readUInt32LE(1);
    const content = message.subarray(5);
    if (type === open) {
      const socket = connectTo(content.toString("utf8", 3), content.readUInt16LE(1));
      connections.set(id, { socket, got: 0 });
      socket.then(
        (ready) => listen(id, ready),
        () => end(id, 3),
      );
    }
    const connection = connections.get(id);
    if (!connection) return;
    if (type === data) {
      // In the right order, also while the connection is still opening.
      connection.socket.then(
        (socket) => socket.write(content),
        () => {},
      );
      connection.got += 1;
      if (connection.got % (credit / 2) === 0) allowMore(id);
    } else if (type === close) {
      connections.delete(id);
      connection.socket.then(
        (socket) => socket.destroy(),
        () => {},
      );
    }
  });
  page.on("close", () => {
    for (const { socket } of connections.values()) {
      socket.then(
        (ready) => ready.destroy(),
        () => {},
      );
    }
  });
  allowMore(0);
}

/** This computer, its networks, and everything else that is not on the internet. */
const inside = new BlockList();
for (const net of [
  "0.0.0.0/8",
  "10.0.0.0/8",
  "100.64.0.0/10",
  "127.0.0.0/8",
  "169.254.0.0/16",
  "172.16.0.0/12",
  "192.168.0.0/16",
  "224.0.0.0/3",
]) {
  const [address = "", bits] = net.split("/");
  inside.addSubnet(address, Number(bits), "ipv4");
}
for (const net of ["::/127", "64:ff9b::/96", "fc00::/7", "fe80::/10", "ff00::/8"]) {
  const [address = "", bits] = net.split("/");
  inside.addSubnet(address, Number(bits), "ipv6");
}

async function connectTo(host: string, to: number): Promise<Socket> {
  const direct = async (address: string) => {
    const socket = connect(to, address);
    await once(socket, "connect");
    return socket;
  };
  if (host === bridge.host && to === bridge.port) return direct("127.0.0.1");
  // The app only uses names. An address could be a computer in our own network, which an app must not reach from here.
  if (isIP(host) || !/^[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z][a-z0-9-]*$/i.test(host)) {
    throw new Error(`The phone may not reach ${host}.`);
  }
  // Only the proxy of Claude's cloud, because it lets through nothing but the hosts on the list of the environment.
  // Any other one could lead into the network of a company, and we could not check the address.
  const isCloud = process.env["CLAUDE_CODE_REMOTE"] === "true";
  const address = isCloud ? (process.env["HTTPS_PROXY"] ?? process.env["https_proxy"]) : undefined;
  if (!address) {
    // A name can also lead inside. Then connects to what was checked, because a second look-up could answer something else.
    const [found] = await lookup(host, { all: true });
    if (!found || inside.check(found.address, found.family === 6 ? "ipv6" : "ipv4")) {
      throw new Error(`The phone may not reach ${host}.`);
    }
    return direct(found.address);
  }
  // In Claude's cloud, this is the only way out.
  const proxy = new URL(address);
  const login = decodeURIComponent(`${proxy.username}:${proxy.password}`);
  const question = request({
    host: proxy.hostname,
    port: proxy.port || 80,
    method: "CONNECT",
    path: `${host}:${to}`,
    headers: proxy.username
      ? { "proxy-authorization": `Basic ${Buffer.from(login).toString("base64")}` }
      : {},
  }).end();
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- what Node gives to "connect"
  const [answered, socket] = (await once(question, "connect")) as [IncomingMessage, Socket];
  if (answered.statusCode === 200) return socket;
  socket.destroy();
  throw new Error(`The proxy refused ${host}: ${answered.statusCode}.`);
}
