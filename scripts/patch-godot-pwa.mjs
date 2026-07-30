import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

const workerPath = resolve("public/game/index.service.worker.js");
let worker = readFileSync(workerPath, "utf8");

const installOriginal =
  "\tevent.waitUntil(caches.open(CACHE_NAME).then((cache) => cache.addAll(CACHED_FILES)));";
const installUpdated = [
  "\tevent.waitUntil(Promise.all([",
  "\t\tcaches.open(CACHE_NAME).then((cache) => cache.addAll(CACHED_FILES)),",
  "\t\tself.skipWaiting(),",
  "\t]));",
].join("\n");

const activateOriginal = [
  "\t).then(function () {",
  "\t\t// Enable navigation preload if available.",
  "\t\treturn ('navigationPreload' in self.registration) ? self.registration.navigationPreload.enable() : Promise.resolve();",
  "\t}));",
].join("\n");
const activateUpdated = [
  "\t).then(function () {",
  "\t\t// Enable navigation preload if available.",
  "\t\treturn ('navigationPreload' in self.registration) ? self.registration.navigationPreload.enable() : Promise.resolve();",
  "\t}).then(() => self.clients.claim()).then(() => self.clients.matchAll({ type: 'window' })).then(",
  "\t\t(clients) => Promise.all(clients.map((client) => client.navigate(client.url)))",
  "\t));",
].join("\n");

if (!worker.includes("client.navigate(client.url)")) {
  if (!worker.includes(installOriginal) || !worker.includes(activateOriginal)) {
    throw new Error("Godot service worker format changed; cache-update patch was not applied.");
  }
  worker = worker.replace(installOriginal, installUpdated);
  worker = worker.replace(activateOriginal, activateUpdated);
  writeFileSync(workerPath, worker);
}

if (!worker.includes(installUpdated) || !worker.includes(activateUpdated)) {
  throw new Error("Godot PWA updater is missing forced activation or client reload.");
}

console.log("Godot PWA cache updater verified.");
