import { createReadStream, existsSync, statSync } from "node:fs";
import { createServer } from "node:http";
import { extname, resolve, sep } from "node:path";

const repositoryRoot = process.cwd();
const webRoot = resolve(repositoryRoot, "apps/family_mobile/build/web");
const host = process.env.AP_MOBILE_WEB_HOST ?? "127.0.0.1";
const port = Number.parseInt(process.env.AP_MOBILE_WEB_PORT ?? "7357", 10);

if (!Number.isSafeInteger(port) || port < 1 || port > 65535) {
  throw new Error("AP_MOBILE_WEB_PORT must be an integer between 1 and 65535.");
}

const indexPath = resolve(webRoot, "index.html");
if (!existsSync(indexPath)) {
  throw new Error("Family App Web build is missing. Run `corepack pnpm mobile:build:web` first.");
}

const contentTypes = new Map([
  [".css", "text/css; charset=utf-8"],
  [".html", "text/html; charset=utf-8"],
  [".ico", "image/x-icon"],
  [".js", "text/javascript; charset=utf-8"],
  [".json", "application/json; charset=utf-8"],
  [".map", "application/json; charset=utf-8"],
  [".otf", "font/otf"],
  [".png", "image/png"],
  [".svg", "image/svg+xml"],
  [".ttf", "font/ttf"],
  [".wasm", "application/wasm"],
  [".webp", "image/webp"]
]);

const server = createServer((request, response) => {
  try {
    if (request.method !== "GET" && request.method !== "HEAD") {
      response.writeHead(405, {
        Allow: "GET, HEAD",
        "Content-Type": "text/plain; charset=utf-8"
      });
      response.end("Method not allowed");
      return;
    }

    const requestUrl = new URL(request.url ?? "/", `http://${host}:${port}`);
    const pathname = decodeURIComponent(requestUrl.pathname);
    const requestedPath = resolve(webRoot, `.${pathname}`);
    const insideWebRoot = requestedPath === webRoot || requestedPath.startsWith(`${webRoot}${sep}`);

    if (!insideWebRoot) {
      response.writeHead(403, { "Content-Type": "text/plain; charset=utf-8" });
      response.end("Forbidden");
      return;
    }

    const hasRequestedFile =
      pathname !== "/" && existsSync(requestedPath) && statSync(requestedPath).isFile();
    const acceptsHtml = request.headers.accept?.includes("text/html") ?? false;
    if (pathname !== "/" && !hasRequestedFile && !acceptsHtml) {
      response.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
      response.end("Not found");
      return;
    }
    const candidate = hasRequestedFile ? requestedPath : indexPath;
    const contentType =
      contentTypes.get(extname(candidate).toLowerCase()) ?? "application/octet-stream";

    response.writeHead(200, {
      "Cache-Control": "no-store",
      "Content-Type": contentType,
      "X-Content-Type-Options": "nosniff"
    });
    if (request.method === "HEAD") {
      response.end();
    } else {
      createReadStream(candidate).pipe(response);
    }
  } catch (error) {
    response.writeHead(400, { "Content-Type": "text/plain; charset=utf-8" });
    response.end("Bad request");
    console.error(error);
  }
});

server.listen(port, host, () => {
  console.log(`Family App Web preview: http://${host}:${port}`);
});

const close = () => server.close(() => process.exit(0));
process.on("SIGINT", close);
process.on("SIGTERM", close);
