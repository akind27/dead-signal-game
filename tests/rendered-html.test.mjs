import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { access, readFile } from "node:fs/promises";
import { join } from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));

async function render() {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("test", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);

  return worker.fetch(
    new Request("http://localhost/", {
      headers: { accept: "text/html" },
    }),
    {
      ASSETS: {
        fetch: async () => new Response("Not found", { status: 404 }),
      },
    },
    {
      waitUntil() {},
      passThroughOnException() {},
    },
  );
}

test("renders the Midnight Diner Rush launcher", async () => {
  const response = await render();
  assert.equal(response.status, 200);
  assert.match(response.headers.get("content-type") ?? "", /^text\/html\b/i);
  const html = await response.text();
  assert.match(
    html,
    /<title>Midnight Diner Rush — Play free in your browser<\/title>/i,
  );
  assert.match(html, /START COOKING/);
  assert.match(html, /\/game\/index\.html/);
  assert.match(html, /Chop fast\. Cook smart\. Keep the plates moving\./);
  assert.match(html, /https:\/\/dead-signal-akind\.akind10\.chatgpt\.site\/og\.png/);
  assert.doesNotMatch(html, /OPENAI_API_KEY|Sign in with OpenAI/i);
  assert.doesNotMatch(html, /codex-preview|react-loading-skeleton/i);
});

test("includes the exported game entrypoint", async () => {
  await access(new URL("../public/game/index.html", import.meta.url));
});

test("PWA updates replace stale installed game builds", async () => {
  const worker = await readFile(
    join(root, "public", "game", "index.service.worker.js"),
    "utf8",
  );
  assert.match(worker, /self\.skipWaiting\(\)/);
  assert.match(worker, /self\.clients\.claim\(\)/);
  assert.match(worker, /client\.navigate\(client\.url\)/);
});

test("production chunks reassemble to the exact Godot runtime", async () => {
  const source = await readFile(join(root, "public", "game", "index.wasm"));
  const first = await readFile(join(root, "dist", "client", "game", "index.wasm.part0"));
  const second = await readFile(join(root, "dist", "client", "game", "index.wasm.part1"));
  const reconstructed = Buffer.concat([first, second]);
  const digest = (value) => createHash("sha256").update(value).digest("hex");

  assert.equal(reconstructed.byteLength, source.byteLength);
  assert.equal(digest(reconstructed), digest(source));
  await assert.rejects(
    access(join(root, "dist", "client", "game", "index.wasm")),
  );
});

test("worker streams Godot runtime chunks in order", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("wasm-test", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const parts = new Map([
    ["/game/index.wasm.part0", new Uint8Array([0, 97, 115, 109])],
    ["/game/index.wasm.part1", new Uint8Array([1, 2, 3, 4])],
  ]);
  const response = await worker.fetch(
    new Request("http://localhost/game/index.wasm"),
    {
      ASSETS: {
        fetch: async (request) => {
          const bytes = parts.get(new URL(request.url).pathname);
          return bytes
            ? new Response(bytes, {
                headers: { "content-length": String(bytes.byteLength) },
              })
            : new Response("Not found", { status: 404 });
        },
      },
    },
    {
      waitUntil() {},
      passThroughOnException() {},
    },
  );

  assert.equal(response.status, 200);
  assert.equal(response.headers.get("content-type"), "application/wasm");
  assert.deepEqual(
    new Uint8Array(await response.arrayBuffer()),
    new Uint8Array([0, 97, 115, 109, 1, 2, 3, 4]),
  );
});
