import Link from "next/link";
import { androidDownload } from "@/lib/android-download";
import { Icon } from "@/components/icon";
import Image from "next/image";
import { flutterPreview } from "@/lib/previews";
export const dynamic = "force-dynamic";
export default async function Download() {
  const apk = await androidDownload();
  return (
    <div className="section-wrap download-page">
      <div className="download-intro">
        <div>
          <p className="eyebrow">CampusGuide on Android</p>
          <h1>
            Your guide.
            <br />
            Ready to go with you.
          </h1>
          <p className="lead">
            Explore the map, prepare for procedures and keep your personal
            reminders with the Flutter mobile app.
          </p>
          {apk ? (
            <>
              <a className="button" href="/api/download/android">
                <Icon name="download" size={19} />
                {apk.kind === "github"
                  ? "Download Android APK"
                  : "Download local evaluation APK"}
              </a>
              <dl className="download-facts">
                <div>
                  <dt>Version</dt>
                  <dd>{apk.version}</dd>
                </div>
                <div>
                  <dt>File size</dt>
                  <dd>
                    {(apk.bytes / 1024 / 1024).toFixed(1)} MiB (
                    {apk.bytes.toLocaleString("en-US")} bytes)
                  </dd>
                </div>
                <div>
                  <dt>Build date</dt>
                  <dd>{apk.builtOn}</dd>
                </div>
                <div>
                  <dt>Signing</dt>
                  <dd>{apk.signing}</dd>
                </div>
              </dl>
              <p className="fine-print hash">SHA-256: {apk.sha256}</p>
              {apk.kind === "local" && (
                <p className="notice">
                  Local evaluation candidate only. A dedicated release key,
                  native device testing and publication approval are still
                  required before a public GitHub Release.
                </p>
              )}
            </>
          ) : (
            <div className="notice">
              <strong>Public Android download is not published yet.</strong>
              <p>
                Use the web guide now. The Android download will appear after
                release signing, device testing and approved publication.
              </p>
            </div>
          )}
          <Link className="text-link" href="/campus">
            Use the web guide <Icon name="arrow" size={17} />
          </Link>
        </div>
        <figure className="download-phone">
          <div className="phone-frame">
            <Image
              src={flutterPreview("home")}
              width={390}
              height={844}
              alt="Actual CampusGuide Flutter home screen"
            />
          </div>
          <figcaption>Actual Flutter application screen</figcaption>
        </figure>
      </div>
      <div className="download-instructions">
        <section>
          <h2>Install on Android</h2>
          <ol>
            <li>
              Download the APK on an Android device when the verified release is
              available.
            </li>
            <li>
              Open the downloaded file. If Android asks, allow this trusted
              source to install the app, then restore that setting afterward.
            </li>
            <li>
              Open CampusGuide. Sign in with your confirmed shared student
              account.
            </li>
          </ol>
          <p>
            Requires Android 7.0 (API 24) or later. Device compatibility and
            first-install behavior remain pending native verification.
          </p>
        </section>
        <section>
          <h2>Using an iPhone?</h2>
          <p>
            An iOS package has not been built or published. Open CampusGuide in
            your browser to access the campus map and public guide, and sign in
            for private favorites and notes.
          </p>
          <Link className="button secondary" href="/">
            Open the web experience <Icon name="arrow" size={17} />
          </Link>
        </section>
      </div>
    </div>
  );
}
