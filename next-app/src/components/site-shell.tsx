"use client";
import { useRef, useState, type ReactNode } from "react";
import Link from "next/link";
import Image from "next/image";
import { usePathname } from "next/navigation";
import { Icon } from "./icon";
import { ProfileIdentity, useProfile } from "./profile-provider";

const modules = [
  ["/dashboard", "Your dashboard", "home"],
  ["/campus", "Campus map & directions", "map"],
  ["/procedures", "Student procedures", "notes"],
  ["/ask", "Ask Campus", "chat"],
  ["/information", "School information", "book"],
  ["/search", "Search the guide", "search"],
  ["/favorites", "Favorites & notes", "star"],
  ["/auth", "Your account", "user"],
];
export function Brand({ compact = false }: { compact?: boolean }) {
  return (
    <Link href="/" className="brand" aria-label="CampusGuide home">
      <Image
        src="/images/campus_guide_logo.png"
        width={40}
        height={48}
        alt=""
        priority
      />
      <span>
        CampusGuide{!compact && <small>Your first steps at DNSC</small>}
      </span>
    </Link>
  );
}
export function SiteShell({
  children,
  signedIn: initialSignedIn,
}: {
  children: ReactNode;
  signedIn: boolean;
}) {
  const account = useProfile();
  const signedIn = initialSignedIn && !!account.user;
  const path = usePathname(),
    [menu, setMenu] = useState(false),
    [moduleMenu, setModuleMenu] = useState(false),
    menuButton = useRef<HTMLButtonElement>(null);
  const marketing = ["/", "/about", "/download"].includes(path),
    auth = path === "/auth";
  const close = () => setMenu(false);
  return (
    <>
      <a href="#main" className="skip">
        Skip to content
      </a>
      <header
        className="site-header"
        onKeyDown={(event) => {
          if (event.key === "Escape") {
            close();
            menuButton.current?.focus();
          }
        }}
      >
        <div className="header-inner">
          <Brand />
          <nav className="desktop-nav" aria-label="Main navigation">
            <Link href="/" aria-current={path === "/" ? "page" : undefined}>
              Home
            </Link>
            <Link href="/#features">Features</Link>
            <Link
              href="/campus"
              aria-current={path === "/campus" ? "page" : undefined}
            >
              Campus Guide
            </Link>
            <Link
              href="/about"
              aria-current={path === "/about" ? "page" : undefined}
            >
              About
            </Link>
          </nav>
          <div className="header-actions">
            <Link className="sign-in" href={signedIn ? "/dashboard" : "/auth"}>
              {signedIn ? <ProfileIdentity compact /> : "Sign In"}
              <Icon name="arrow" size={16} />
            </Link>
            <Link className="button small header-download" href="/download">
              <Icon name="download" size={16} />
              Download App
            </Link>
            <button
              ref={menuButton}
              className="icon-button mobile-menu-toggle"
              aria-label={menu ? "Close navigation" : "Open navigation"}
              aria-expanded={menu}
              aria-controls="mobile-navigation"
              onClick={() => setMenu(!menu)}
            >
              <Icon name={menu ? "close" : "menu"} />
            </button>
          </div>
        </div>
        {menu && (
          <nav
            id="mobile-navigation"
            className="mobile-nav"
            aria-label="Mobile navigation"
          >
            {[
              ["/", "Home"],
              ["/#features", "Features"],
              ["/campus", "Campus Guide"],
              ["/about", "About"],
              [
                signedIn ? "/dashboard" : "/auth",
                signedIn ? "Student portal" : "Sign In",
              ],
              ["/download", "Download App"],
            ].map(([href, title]) => (
              <Link onClick={close} key={title} href={href}>
                {title}
                <Icon name="arrow" size={16} />
              </Link>
            ))}
          </nav>
        )}
      </header>
      <div className={!marketing && !auth ? "app-frame" : "marketing-frame"}>
        {!marketing && !auth && (
          <aside className="app-sidebar">
            <p className="eyebrow">
              {signedIn ? "Your campus, together" : "Explore CampusGuide"}
            </p>
            <nav aria-label="Campus modules">
              {modules.map(([href, label, icon]) => (
                <Link
                  className={path === href ? "active" : ""}
                  aria-current={path === href ? "page" : undefined}
                  key={href}
                  href={href}
                >
                  <Icon name={icon} size={19} />
                  {label}
                </Link>
              ))}
            </nav>
            <div className="sidebar-note">
              <Icon name="shield" />
              <p>
                {signedIn
                  ? "Your notes and saved places are private to your account."
                  : "Browse the guide freely. Sign in to keep favorites and personal notes."}
              </p>
              <Link href="/download">
                Take the guide with you <Icon name="arrow" size={15} />
              </Link>
            </div>
          </aside>
        )}
        <div className="main-column">
          {!marketing && !auth && (
            <div className="module-switch">
              <button
                className="secondary"
                aria-expanded={moduleMenu}
                onClick={() => setModuleMenu(!moduleMenu)}
              >
                Browse CampusGuide{" "}
                <Icon name={moduleMenu ? "close" : "menu"} size={18} />
              </button>
              {moduleMenu && (
                <nav aria-label="Mobile campus modules">
                  {modules.map(([href, label]) => (
                    <Link
                      onClick={() => setModuleMenu(false)}
                      href={href}
                      key={href}
                    >
                      {label}
                    </Link>
                  ))}
                </nav>
              )}
            </div>
          )}
          <main
            id="main"
            className={
              marketing ? "marketing-main" : auth ? "auth-main" : "app-main"
            }
          >
            {children}
          </main>
        </div>
      </div>
      <footer
        className={marketing ? "site-footer" : "site-footer compact-footer"}
      >
        <div className="footer-inner">
          <div>
            <Brand compact />
            <p>
              A student-built guide for your first days at
              <br className="desktop-only" /> Davao del Norte State College.
            </p>
          </div>
          <nav aria-label="Footer navigation">
            <Link href="/campus">Campus Guide</Link>
            <Link href="/procedures">Student procedures</Link>
            <Link href="/ask">Ask Campus</Link>
            <Link href="/download">Android download</Link>
          </nav>
          <div>
            <a href="https://dnsc.edu.ph/" target="_blank" rel="noreferrer">
              Official DNSC website <Icon name="external" size={15} />
            </a>
            <a href="mailto:president@dnsc.edu.ph">president@dnsc.edu.ph</a>
            <a href="tel:+63846453064">+63 084-645-3064</a>
            <p>New Visayas, Panabo City, Philippines</p>
          </div>
        </div>
        <div className="footer-bottom">
          <span>CampusGuide · Made for a confident start.</span>
          <span>
            Student project. Confirm current campus arrangements with DNSC.
          </span>
        </div>
      </footer>
    </>
  );
}
