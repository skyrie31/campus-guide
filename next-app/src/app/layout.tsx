import type { Metadata } from "next";
import localFont from "next/font/local";
import { SiteShell } from "@/components/site-shell";
import { serverClient } from "@/lib/supabase/server";
import "./globals.css";
import "./account.css";
import {
  ProfileProvider,
  type AccountIdentity,
} from "@/components/profile-provider";
const sans = localFont({
  src: "../../../assets/fonts/DMSans.ttf",
  variable: "--font-sans",
  display: "swap",
  weight: "100 900",
});
const serif = localFont({
  src: "../../../assets/fonts/SourceSerif4.ttf",
  variable: "--font-serif",
  display: "swap",
  weight: "200 900",
});
export const metadata: Metadata = {
  title: {
    default: "CampusGuide | Your first steps at DNSC",
    template: "%s | CampusGuide",
  },
  description:
    "Find campus places, follow student procedures and keep useful information close. A student-built guide to Davao del Norte State College.",
  icons: { icon: "/images/campus_guide_logo.png" },
};
export default async function Layout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  let identity: AccountIdentity | null = null;
  try {
    const client = await serverClient();
    const user = client ? (await client.auth.getUser()).data.user : null;
    if (user?.email_confirmed_at) identity = { id: user.id, email: user.email };
  } catch {
    /* Personal routes verify independently and remain protected. */
  }
  return (
    <html lang="en" className={`${sans.variable} ${serif.variable}`}>
      <body>
        <ProfileProvider
          key={identity?.id ?? "signed-out"}
          initialUser={identity}
        >
          <SiteShell signedIn={!!identity}>{children}</SiteShell>
        </ProfileProvider>
      </body>
    </html>
  );
}
