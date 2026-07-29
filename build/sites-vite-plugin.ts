import { access, cp, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { resolve } from "node:path";
import type { Plugin } from "vite";

const MAX_HOSTED_ASSET_BYTES = 20 * 1024 * 1024;

async function exists(path: string): Promise<boolean> {
  try {
    await access(path);
    return true;
  } catch (error) {
    if ((error as NodeJS.ErrnoException).code === "ENOENT") {
      return false;
    }
    throw error;
  }
}

// Packages Sites metadata and migrations after Vite finishes compiling.
export function sites(): Plugin {
  let root = process.cwd();

  return {
    name: "sites",
    apply: "build",
    configResolved(config) {
      root = config.root;
    },
    async closeBundle() {
      const outputDirectory = resolve(root, "dist", ".openai");
      const hostingConfig = resolve(root, ".openai", "hosting.json");
      const drizzleSource = resolve(root, "drizzle");
      const gameWasm = resolve(root, "dist", "client", "game", "index.wasm");

      await rm(outputDirectory, { recursive: true, force: true });
      await mkdir(outputDirectory, { recursive: true });

      if (await exists(hostingConfig)) {
        await cp(hostingConfig, resolve(outputDirectory, "hosting.json"));
      }
      if (await exists(drizzleSource)) {
        await cp(drizzleSource, resolve(outputDirectory, "drizzle"), {
          recursive: true,
        });
      }

      // Sites limits static assets to 25 MiB. Keep the local Godot export
      // untouched, but store deterministic deploy chunks below that ceiling.
      if (await exists(gameWasm)) {
        const wasm = await readFile(gameWasm);
        const partCount = Math.ceil(wasm.byteLength / MAX_HOSTED_ASSET_BYTES);
        for (let index = 0; index < partCount; index += 1) {
          const start = index * MAX_HOSTED_ASSET_BYTES;
          const end = Math.min(start + MAX_HOSTED_ASSET_BYTES, wasm.byteLength);
          await writeFile(`${gameWasm}.part${index}`, wasm.subarray(start, end));
        }
        await rm(gameWasm);
      }
    },
  };
}
