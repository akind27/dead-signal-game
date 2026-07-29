import type { Metadata } from "next";

export const metadata: Metadata = {
  title: {
    absolute: "Dead Signal: Signal Shift — Play in your browser",
  },
  description:
    "Race through a paranormal dispatch shift in this original single-player arcade game for web and mobile.",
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
        <p className="tagline">One operator. One shift. Keep the signal moving.</p>
        <p className="description">
          Grab unstable packages, work the icon-matched stations, and dispatch
          every signal before its ticket expires.
        </p>

        <a className="play-button" href="/game/index.html">
          <span>START SIGNAL SHIFT</span>
          <span aria-hidden="true">→</span>
        </a>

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
