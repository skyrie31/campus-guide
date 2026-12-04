import Link from "next/link";
const modules = [
  [
    "/campus",
    "Explore the campus",
    "Find offices, buildings and services on the DNSC campus map.",
  ],
  [
    "/procedures",
    "Know your next step",
    "Requirements and guides for common student transactions.",
  ],
  [
    "/ask",
    "Ask Campus",
    "Get answers to common questions with keyword-based search.",
  ],
  [
    "/information",
    "Get to know DNSC",
    "School background, vision, mission, institutes and contacts.",
  ],
  [
    "/favorites",
    "Keep what matters",
    "Save locations and procedures, and add your own personal notes.",
  ],
  [
    "/auth",
    "Your student account",
    "Sign in to access your saved records on mobile and web.",
  ],
];
export default function Home() {
  return (
    <>
      <section className="hero">
        <p className="eyebrow">New here? Start here.</p>
        <h1>
          A little guidance.
          <br />A confident first step.
        </h1>
        <p className="lead">
          Your campus companion for finding places, understanding procedures,
          and settling into life at DNSC.
        </p>
        <div className="actions">
          <Link className="button" href="/campus">
            Explore campus
          </Link>
          <Link className="button secondary" href="/ask">
            Ask a question
          </Link>
        </div>
      </section>
      <h2>Everything you need to get started</h2>
      <div className="grid">
        {modules.map(([href, title, body]) => (
          <article key={href} className="card">
            <h2>
              <Link href={href}>{title}</Link>
            </h2>
            <p>{body}</p>
          </article>
        ))}
      </div>
    </>
  );
}
