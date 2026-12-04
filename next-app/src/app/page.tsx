import Link from "next/link";
import Image from "next/image";
import { Icon } from "@/components/icon";
import { flutterPreview } from "@/lib/previews";
const previews = [
  ["home", "A calmer start", "Your most useful campus actions, together."],
  ["campus", "Find your way", "The original campus map, wherever you are."],
  [
    "procedures",
    "Know the next step",
    "Requirements and student guides in your pocket.",
  ],
  ["faq", "A little clarity", "Answers grounded in the campus guide."],
  [
    "favorites",
    "Saved for later",
    "Useful places and procedures, kept together.",
  ],
  ["notes", "Keep it close", "Your own private reminders beside saved places."],
];
export default function Home() {
  return (
    <>
      <section className="landing-hero section-wrap">
        <div className="hero-copy">
          <p className="eyebrow">
            <span className="eyebrow-line" />
            Your first steps at DNSC
          </p>
          <h1>
            Navigate your campus.
            <br />
            <em>Start with confidence.</em>
          </h1>
          <p className="hero-description">
            A familiar place starts with a little guidance. Find campus
            facilities, understand student procedures and keep the information
            you need close.
          </p>
          <div className="actions hero-actions">
            <Link className="button" href="/download">
              <Icon name="download" />
              Download Android App
            </Link>
            <Link className="text-link" href="/campus">
              Explore Web App <Icon name="arrow" />
            </Link>
          </div>
          <p className="hero-footnote">
            Built for freshmen, transferees and new DNSC students.
          </p>
          <div className="hero-proof">
            <Icon name="shield" size={18} />
            <span>One student account. Your notes stay yours.</span>
          </div>
        </div>
        <div className="hero-visual">
          <div className="hero-map-fragment">
            <Image
              src="/images/DNSC_MAP.jpg"
              width={1024}
              height={589}
              alt=""
            />
          </div>
          <div className="phone-frame">
            <Image
              src={flutterPreview("home")}
              width={390}
              height={844}
              priority
              alt="Actual CampusGuide Flutter Home screen"
            />
            <span className="phone-speaker" />
          </div>
          <div className="visual-caption">
            <span>CampusGuide for Android</span>
            <small>Actual application preview</small>
          </div>
        </div>
      </section>
      <section id="features" className="features-section section-wrap">
        <div className="section-intro">
          <p className="eyebrow">A guide. A little reassurance.</p>
          <h2>
            Less searching.
            <br />
            More settling in.
          </h2>
          <p>
            From your first visit to the details you want to remember,
            CampusGuide brings the essentials into one clear place.
          </p>
        </div>
        <div className="feature-editorial">
          <Link href="/campus" className="feature-map">
            <div className="feature-top">
              <Icon name="map" size={27} />
              <Icon name="arrow" />
            </div>
            <h3>Make the campus familiar.</h3>
            <p>
              Explore the map, find a building and follow map-based walking
              guidance where a pathway is identified.
            </p>
            <div className="feature-map-image">
              <Image
                src="/images/DNSC_MAP.jpg"
                width={1024}
                height={589}
                alt="Original DNSC campus map"
              />
            </div>
          </Link>
          <div className="feature-list">
            {[
              [
                "/procedures",
                "notes",
                "Your next step, made clearer.",
                "Prepare for enrollment, student ID, document requests and clearance.",
              ],
              [
                "/ask",
                "chat",
                "A question is a good place to start.",
                "Ask about a place, a procedure or school information. Get a grounded answer.",
              ],
              [
                "/information",
                "book",
                "Get to know your college.",
                "Explore DNSC's background, identity and official student resources.",
              ],
              [
                "/favorites",
                "star",
                "A place for what matters to you.",
                "Save useful places and procedures. Keep private notes beside them.",
              ],
            ].map(([href, icon, title, body]) => (
              <Link href={href} className="feature-row" key={href}>
                <Icon name={icon} size={25} />
                <div>
                  <h3>{title}</h3>
                  <p>{body}</p>
                </div>
                <Icon name="arrow" size={18} />
              </Link>
            ))}
          </div>
        </div>
      </section>
      <section className="first-days-section">
        <div className="section-wrap first-days-grid">
          <div>
            <p className="eyebrow">New here? You belong here.</p>
            <h2>
              Your first days,
              <br />
              <em>one step at a time.</em>
            </h2>
            <p>
              A few useful starting points for freshmen and transferees. Check
              current requirements with the responsible office before your
              visit.
            </p>
            <Link className="text-link" href="/dashboard">
              Open your student dashboard <Icon name="arrow" />
            </Link>
          </div>
          <ol className="getting-started">
            {[
              [
                "/content/PROC005",
                "Prepare for admission",
                "Start with the reviewed freshman and transferee preparation guides.",
              ],
              [
                "/content/PROC002",
                "Find student ID guidance",
                "See the original guide and the office reference.",
              ],
              [
                "/campus",
                "Find a place on campus",
                "Search buildings and offices, then use a map reference or supported route.",
              ],
              [
                "/ask",
                "Ask the question on your mind",
                "Explore common questions without needing exact keywords.",
              ],
            ].map(([href, title, body], i) => (
              <li key={href}>
                <span>0{i + 1}</span>
                <Link href={href}>
                  <h3>
                    {title}
                    <Icon name="arrow" size={18} />
                  </h3>
                  <p>{body}</p>
                </Link>
              </li>
            ))}
          </ol>
        </div>
      </section>
      <section className="mobile-showcase section-wrap">
        <div className="section-heading-row">
          <div>
            <p className="eyebrow">The guide goes with you</p>
            <h2>
              At your desk.
              <br />
              <em>In your pocket.</em>
            </h2>
          </div>
          <p>
            Use the web guide on any device, or take the Flutter Android app
            along. The same account connects your saved places and private
            notes. Refresh to see your latest changes.
          </p>
        </div>
        <div className="preview-gallery">
          {previews.map(([file, title, body]) => (
            <figure key={file}>
              <div className="preview-device">
                <Image
                  src={flutterPreview(file)}
                  width={390}
                  height={844}
                  alt={`Actual Flutter ${file} screen${file === "notes" ? " with a synthetic example reminder" : ""}`}
                />
              </div>
              <figcaption>
                <h3>{title}</h3>
                <p>{body}</p>
              </figcaption>
            </figure>
          ))}
        </div>
        <p className="fine-print">
          Actual Flutter web renders at mobile size. Personal reminders use
          synthetic example data; native Android screenshots are pending.
        </p>
      </section>
      <section className="download-band section-wrap">
        <Image
          src="/images/campus_guide_logo.png"
          width={76}
          height={92}
          alt=""
        />
        <div>
          <p className="eyebrow">Your campus companion</p>
          <h2>A confident start is closer.</h2>
          <p>
            Check the available Android build and installation instructions, or
            keep exploring on the web.
          </p>
        </div>
        <div className="actions">
          <Link className="button light" href="/download">
            <Icon name="download" />
            Get CampusGuide
          </Link>
          <Link className="light-link" href="/campus">
            Use the web guide <Icon name="arrow" />
          </Link>
        </div>
      </section>
    </>
  );
}
