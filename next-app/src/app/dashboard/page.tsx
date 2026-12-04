import Link from "next/link";
import { serverClient } from "@/lib/supabase/server";
import { PageHeading } from "@/components/page-heading";
import { GuestAuthPrompt } from "@/components/guest-auth-prompt";
import { Icon } from "@/components/icon";
import Image from "next/image";
export const dynamic = "force-dynamic";
export default async function Dashboard() {
  const client = await serverClient(),
    user = client ? (await client.auth.getUser()).data.user : null;
  if (!user)
    return (
      <>
        <PageHeading
          eyebrow="Your student portal"
          title="A familiar place to begin."
        />
        <GuestAuthPrompt />
      </>
    );
  const saved = await client!
    .from("favorites")
    .select("content_id", { count: "exact", head: true })
    .eq("user_id", user.id);
  return (
    <>
      <PageHeading
        eyebrow="Your CampusGuide"
        title="Welcome back, student."
        description="Make your next stop a little easier. Your campus guide is ready."
        action={
          <Link className="button secondary" href="/auth">
            <Icon name="user" size={17} />
            Your account
          </Link>
        }
      />
      <div className="dashboard-feature">
        <div>
          <p className="eyebrow">Make a place familiar</p>
          <h2>
            Your next stop
            <br />
            starts here.
          </h2>
          <p>Find an office or plan a route using the supplied campus map.</p>
          <Link className="button" href="/campus">
            Explore the campus <Icon name="arrow" size={17} />
          </Link>
        </div>
        <Image
          src="/images/DNSC_MAP.jpg"
          alt="DNSC campus overview"
          width={1024}
          height={589}
        />
      </div>
      <h2 className="section-title">Your student essentials</h2>
      <div className="dashboard-links">
        {[
          [
            "/procedures",
            "book",
            "Student procedures",
            "Prepare for enrollment, identification and document requests.",
          ],
          [
            "/ask",
            "chat",
            "Ask Campus",
            "A practical answer to your next campus question.",
          ],
          [
            "/favorites",
            "star",
            "Favorites & personal notes",
            saved.error
              ? "Open your saved places and reminders."
              : `${saved.count ?? 0} saved items. Refresh to see changes from your other device.`,
          ],
          [
            "/information",
            "notes",
            "School information",
            "Get to know the college and student community.",
          ],
        ].map(([href, icon, title, text]) => (
          <Link className="surface" href={href} key={href}>
            <Icon name={icon as "book"} />
            <h3>{title}</h3>
            <p>{text}</p>
            <Icon name="arrow" size={18} />
          </Link>
        ))}
      </div>
    </>
  );
}
