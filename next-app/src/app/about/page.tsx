import Link from "next/link";
import { Icon } from "@/components/icon";
export default function About() {
  return (
    <div className="section-wrap about-page">
      <p className="eyebrow">Made for a confident start</p>
      <h1>
        A campus companion,
        <br />
        built for new beginnings.
      </h1>
      <p className="lead">
        CampusGuide helps freshmen, transferees and new students find their way
        around Davao del Norte State College.
      </p>
      <div className="about-columns">
        <section>
          <h2>
            Seven essentials.
            <br />
            One familiar guide.
          </h2>
          <p>
            Authentication, home and navigation, campus map and locations,
            student procedures, Ask Campus, school information, and favorites
            with personal notes.
          </p>
          <p>
            The Flutter Android app and this Next.js web frontend share Supabase
            authentication and private saved records. The same account works
            across platforms; refresh to synchronize changes.
          </p>
          <Link className="text-link" href="/campus">
            Start exploring <Icon name="arrow" size={17} />
          </Link>
        </section>
        <section>
          <h2>Clear about our limits.</h2>
          <p>
            This is a student project, not an official transaction or emergency
            service. Public references and the supplied campus map inform the
            guide. Changing requirements and unverified original details need
            confirmation from DNSC.
          </p>
          <p>
            Map-based guidance — physical verification pending. Mapped paths do
            not certify access, walking times or building entrances.
          </p>
          <a href="https://dnsc.edu.ph/" target="_blank" rel="noreferrer">
            Official DNSC website <Icon name="external" size={14} />
          </a>
        </section>
      </div>
      <div className="about-credits">
        <h3>Project & credits</h3>
        <a href="https://github.com/skyrie31/campus-guide">
          CampusGuide source on GitHub
        </a>
        <p>
          DM Sans and Source Serif 4 are bundled under their SIL Open Font
          Licenses: <a href="/licenses/DMSans-OFL.txt">DM Sans license</a> ·{" "}
          <a href="/licenses/SourceSerif4-OFL.txt">Source Serif license</a>.
        </p>
        <p>
          Original CampusGuide logo and DNSC map are preserved from the project.
          Campus map and college information remain attributed to DNSC.
        </p>
      </div>
    </div>
  );
}
