import type { Metadata } from "next";
import localFont from "next/font/local";
import { SiteShell } from "@/components/site-shell";
import { serverClient } from "@/lib/supabase/server";
import "./globals.css";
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
  let signedIn = false;
  try {
    const client = await serverClient();
    if (client) signedIn = !!(await client.auth.getUser()).data.user;
  } catch {
    /* Personal routes verify independently and remain protected. */
  }
  return (
    <html lang="en" className={`${sans.variable} ${serif.variable}`}>
      <body>
        <SiteShell signedIn={signedIn}>{children}</SiteShell>
      </body>
    </html>
  );
}
