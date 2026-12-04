import type { Metadata } from "next";
import Link from "next/link";
import Image from "next/image";
import "./globals.css";
export const metadata: Metadata = {
  title: "CampusGuide | New Student Campus Assistant",
  description:
    "Find your way around DNSC. Campus locations, student procedures, answers and your personal notes.",
  icons: { icon: "/images/campus_guide_logo.png" },
};
const links = [
  ["/", "Home"],
  ["/campus", "Campus map"],
  ["/procedures", "Procedures"],
  ["/ask", "Ask Campus"],
  ["/information", "School info"],
  ["/favorites", "Favorites & notes"],
  ["/auth", "Account"],
];
export default function Layout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>
        <a href="#main" className="skip">
          Skip to content
        </a>
        <header>
          <Link href="/" className="brand">
            <Image
              src="/images/campus_guide_logo.png"
              width={48}
              height={48}
              alt=""
              priority
            />
            <span>
              CampusGuide<small>DAVAO DEL NORTE STATE COLLEGE</small>
            </span>
          </Link>
          <nav aria-label="Main navigation">
            {links.map(([href, label]) => (
              <Link key={href} href={href}>
                {label}
              </Link>
            ))}
          </nav>
        </header>
        <main id="main">{children}</main>
        <footer>
          CampusGuide · Your first steps at DNSC.
          <br />
          Confirm current office hours and requirements with the responsible
          office.
        </footer>
      </body>
    </html>
  );
}
