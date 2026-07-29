import assert from "node:assert/strict";
import { access } from "node:fs/promises";
import test from "node:test";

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

test("renders the Dead Signal launcher", async () => {
  const response = await render();
  assert.equal(response.status, 200);
  assert.match(response.headers.get("content-type") ?? "", /^text\/html\b/i);
  const html = await response.text();
  assert.match(html, /<title>Dead Signal — Play the vertical slice<\/title>/i);
  assert.match(html, /PLAY DEAD SIGNAL/);
  assert.match(html, /\/game\/index\.html/);
  assert.match(html, /A town remembers what the radio repeats\./);
  assert.doesNotMatch(html, /codex-preview|react-loading-skeleton/i);
});

test("includes the exported game entrypoint", async () => {
  await access(new URL("../public/game/index.html", import.meta.url));
});
