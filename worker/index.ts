/** Cloudflare Worker entry point for the vinext-starter template. */
import { handleImageOptimization, DEFAULT_DEVICE_SIZES, DEFAULT_IMAGE_SIZES } from "vinext/server/image-optimization";
import handler from "vinext/server/app-router-entry";

interface Env {
  ASSETS: Fetcher;
  DB: D1Database;
  IMAGES: {
    input(stream: ReadableStream): {
      transform(options: Record<string, unknown>): {
        output(options: { format: string; quality: number }): Promise<{ response(): Response }>;
      };
    };
  };
}

interface ExecutionContext {
  waitUntil(promise: Promise<unknown>): void;
  passThroughOnException(): void;
}

const GODOT_WASM_PARTS = [
  "/game/index.wasm.part0",
  "/game/index.wasm.part1",
];

async function streamGodotWasm(request: Request, assets: Fetcher): Promise<Response> {
  const partResponses = await Promise.all(
    GODOT_WASM_PARTS.map((path) =>
      assets.fetch(new Request(new URL(path, request.url))),
    ),
  );
  if (partResponses.some((response) => !response.ok || !response.body)) {
    return new Response("Godot runtime chunk unavailable", { status: 503 });
  }

  const contentLength = partResponses.reduce(
    (total, response) => total + Number(response.headers.get("content-length") ?? 0),
    0,
  );
  const headers = new Headers({
    "content-type": "application/wasm",
    "cache-control": "public, max-age=0, must-revalidate",
  });
  if (contentLength > 0) {
    headers.set("content-length", String(contentLength));
  }
  if (request.method === "HEAD") {
    return new Response(null, { headers });
  }

  const readers = partResponses.map((response) => response.body!.getReader());
  let readerIndex = 0;
  const body = new ReadableStream<Uint8Array>({
    async pull(controller) {
      while (readerIndex < readers.length) {
        const result = await readers[readerIndex].read();
        if (result.done) {
          readerIndex += 1;
          continue;
        }
        controller.enqueue(result.value);
        return;
      }
      controller.close();
    },
    async cancel(reason) {
      await Promise.all(readers.map((reader) => reader.cancel(reason)));
    },
  });

  return new Response(body, { headers });
}

// Image security config. SVG sources with .svg extension auto-skip the
// optimization endpoint on the client side (served directly, no proxy).
// To route SVGs through the optimizer (with security headers), set
// dangerouslyAllowSVG: true in next.config.js and uncomment below:
// const imageConfig: ImageConfig = { dangerouslyAllowSVG: true };

const worker = {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    const url = new URL(request.url);

    if (url.pathname === "/game/index.wasm" && env?.ASSETS) {
      return streamGodotWasm(request, env.ASSETS);
    }

    if (url.pathname === "/_vinext/image") {
      const allowedWidths = [...DEFAULT_DEVICE_SIZES, ...DEFAULT_IMAGE_SIZES];
      return handleImageOptimization(request, {
        fetchAsset: (path) => env.ASSETS.fetch(new Request(new URL(path, request.url))),
        transformImage: async (body, { width, format, quality }) => {
          const result = await env.IMAGES.input(body).transform(width > 0 ? { width } : {}).output({ format, quality });
          return result.response();
        },
      }, allowedWidths);
    }

    return handler.fetch(request, env, ctx);
  },
};

export default worker;
