import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = {
  title: {
    absolute: "Dead Signal — Play the vertical slice",
  },
  description:
    "Investigate a town that remembers. Play the original paranormal deduction game in your browser or install it to your home screen.",
};

export default function Home() {
  return (
    <main className="launch-shell">
      <div className="launch-art" aria-hidden="true" />
      <div className="launch-vignette" aria-hidden="true" />

      <section className="launch-copy" aria-labelledby="game-title">
        <p className="frequency">BLACK FREQUENCY ARCHIVE · 04:13 UTC</p>
        <h1 id="game-title">
          DEAD
          <br />
          SIGNAL
        </h1>
        <p className="tagline">A town remembers what the radio repeats.</p>
        <p className="description">
          Investigate a new seeded incident, document logical evidence, and
          contain the signal before it learns your voice.
        </p>

        <Link className="play-button" href="/game/index.html">
          <span>PLAY DEAD SIGNAL</span>
          <span aria-hidden="true">→</span>
        </Link>

        <details className="install-note">
          <summary>Install on your phone</summary>
          <p>
            Android: use your browser&apos;s Install action. iPhone: open the
            game in Safari, choose Share → Add to Home Screen, then enable Open
            as Web App.
          </p>
        </details>
      </section>

      <aside className="build-note" aria-label="Build information">
        <span>GODOT WEB · PWA</span>
        <span>LOCAL SAVE · NO ACCOUNT REQUIRED</span>
      </aside>
    </main>
  );
}
