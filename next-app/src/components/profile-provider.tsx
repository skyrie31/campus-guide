"use client";
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { usePathname, useRouter } from "next/navigation";
import { browserClient } from "@/lib/supabase/client";
import { configured } from "@/lib/supabase/config";
import {
  avatarBucket,
  ownAvatar,
  readProfile,
  type Profile,
  profileName,
  initials,
} from "@/lib/profile";
export type AccountIdentity = {
  id: string;
  email?: string;
  pendingEmail?: string;
};
type State = {
  user: AccountIdentity | null;
  profile: Profile | null;
  avatar: string | null;
  error: string;
  loading: boolean;
};
const Context = createContext<State & { refresh: () => Promise<void> }>({
  user: null,
  profile: null,
  avatar: null,
  error: "",
  loading: false,
  refresh: async () => {},
});
export const useProfile = () => useContext(Context);
export function ProfileProvider({
  initialUser,
  children,
}: {
  initialUser: AccountIdentity | null;
  children: ReactNode;
}) {
  const [state, setState] = useState<State>({
    user: initialUser,
    profile: null,
    avatar: null,
    error: "",
    loading: !!initialUser,
  });
  const version = useRef(0),
    activeOwner = useRef(initialUser?.id),
    objectUrl = useRef<string | null>(null);
  const router = useRouter(),
    path = usePathname();
  const revoke = useCallback(() => {
    if (objectUrl.current) URL.revokeObjectURL(objectUrl.current);
    objectUrl.current = null;
  }, []);
  const refresh = useCallback(async () => {
    const ticket = ++version.current;
    try {
      const client = browserClient(),
        { data, error } = await client.auth.getUser();
      if (ticket !== version.current) return;
      const u = !error && data.user?.email_confirmed_at ? data.user : null;
      if (!u) {
        activeOwner.current = undefined;
        revoke();
        setState({
          user: null,
          profile: null,
          avatar: null,
          error: "",
          loading: false,
        });
        return;
      }
      if (activeOwner.current !== u.id) {
        revoke();
        setState({
          user: { id: u.id, email: u.email },
          profile: null,
          avatar: null,
          error: "",
          loading: true,
        });
      }
      activeOwner.current = u.id;
      const identity = { id: u.id, email: u.email, pendingEmail: u.new_email };
      setState((previous) => ({
        ...previous,
        user: identity,
        loading: true,
        error: "",
      }));
      let profile: Profile | null = null,
        avatar: string | null = null,
        message = "";
      try {
        profile = await readProfile(client, u.id);
        if (profile.avatar_path) {
          ownAvatar(u.id, profile.avatar_path);
          const r = await client.storage
            .from(avatarBucket)
            .download(profile.avatar_path);
          if (r.error)
            message = "Your avatar could not be loaded. Refresh to retry.";
          else if (ticket === version.current)
            avatar = URL.createObjectURL(r.data);
        }
      } catch (e) {
        message =
          e instanceof Error
            ? e.message
            : "Your private profile could not be loaded.";
      }
      if (ticket !== version.current) {
        if (avatar) URL.revokeObjectURL(avatar);
        return;
      }
      revoke();
      objectUrl.current = avatar;
      setState({
        user: identity,
        profile,
        avatar,
        error: message,
        loading: false,
      });
    } catch {
      if (ticket === version.current) {
        revoke();
        setState({
          user: null,
          profile: null,
          avatar: null,
          error: "Your session could not be verified. Sign in again.",
          loading: false,
        });
      }
    }
  }, [revoke]);
  useEffect(() => {
    // A signed-out root layout is retained during client navigation too.
    // It must observe later sign-ins and resumed tabs, not just sign-outs.
    if (!configured) return;
    queueMicrotask(() => void refresh());
    const {
      data: { subscription },
    } = browserClient().auth.onAuthStateChange((_event, session) => {
      if (session?.user.id !== activeOwner.current) {
        ++version.current;
        activeOwner.current = session?.user.id;
        revoke();
        setState({
          user: null,
          profile: null,
          avatar: null,
          error: "",
          // Auth.getUser still verifies the new identity before private UI is
          // shown. Do not redirect while that verification is in flight.
          loading: !!session,
        });
        queueMicrotask(() => router.refresh());
      }
      queueMicrotask(() => void refresh());
    });
    const resumed = () => {
      if (document.visibilityState === "visible") void refresh();
    };
    window.addEventListener("pageshow", resumed);
    document.addEventListener("visibilitychange", resumed);
    return () => {
      subscription.unsubscribe();
      version.current += 1;
      window.removeEventListener("pageshow", resumed);
      document.removeEventListener("visibilitychange", resumed);
      revoke();
    };
  }, [refresh, revoke, router]);
  useEffect(() => {
    if (
      !state.user &&
      !state.loading &&
      ["/dashboard", "/favorites", "/account"].includes(path)
    )
      router.replace("/auth");
  }, [state.user, state.loading, path, router]);
  const protectedPage = ["/dashboard", "/favorites", "/account"].includes(path);
  return (
    <Context.Provider value={{ ...state, refresh }}>
      {protectedPage && !state.user ? (
        <p role="status">Returning to sign in…</p>
      ) : (
        children
      )}
    </Context.Provider>
  );
}
export function ProfileAvatar({
  size = "normal",
  hideImage = false,
}: {
  size?: "normal" | "small";
  hideImage?: boolean;
}) {
  const { user, profile, avatar } = useProfile();
  const name = profileName(profile, user?.email);
  return (
    <span
      className={`profile-avatar ${size === "small" ? "small" : ""}`}
      aria-label={`${name}'s avatar`}
    >
      {/* Private authenticated Blob: never send it through a public image optimizer. */}
      {/* eslint-disable-next-line @next/next/no-img-element */}
      {avatar && !hideImage ? <img src={avatar} alt="" /> : initials(name)}
    </span>
  );
}
export function ProfileIdentity({ compact = false }: { compact?: boolean }) {
  const { user, profile } = useProfile();
  if (!user) return null;
  return (
    <span className="profile-identity">
      <ProfileAvatar size={compact ? "small" : "normal"} />
      <span>{profileName(profile, user.email)}</span>
    </span>
  );
}
