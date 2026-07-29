import type { Metadata } from "next";

export const metadata: Metadata = {
  title: {
    absolute: "Midnight Diner Rush — Play free in your browser",
  },
  description:
    "Chop, cook, plate, wash and serve in an original single-player pixel-art kitchen rush.",
};

export default function Home() {
  return (
    <main className="launch-shell">
      <div className="launch-art" aria-hidden="true" />
      <div className="launch-vignette" aria-hidden="true" />

      <section className="launch-copy" aria-labelledby="game-title">
        <p className="eyebrow">THE NIGHT SHIFT STARTS NOW</p>
        <h1 id="game-title">
          MIDNIGHT
          <br />
          DINER RUSH
        </h1>
        <p className="tagline">Chop fast. Cook smart. Keep the plates moving.</p>
        <p className="description">
          An original single-player kitchen scramble with real ingredients,
          animated pixel art and quick visual guidance.
        </p>

        <a className="play-button" href="/game/index.html">
          <span>START COOKING</span>
          <span aria-hidden="true">→</span>
        </a>

        <details className="install-note">
          <summary>Install on your phone</summary>
          <p>
            Android: choose Install app in your browser. iPhone: open in Safari,
            choose Share → Add to Home Screen, then turn on Open as Web App.
          </p>
        </details>
      </section>

      <aside className="build-note" aria-label="Build information">
        <span>GODOT · WEB + PWA</span>
        <span>NO LOGIN · SAVES ON THIS DEVICE</span>
      </aside>
    </main>
  );
}
