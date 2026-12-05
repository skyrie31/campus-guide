"use client";
/* eslint-disable @next/next/no-img-element -- Owner-only Blob previews must not enter a public image optimizer. */
import { useEffect, useRef, useState, type ReactNode } from "react";
import { useRouter } from "next/navigation";
import { browserClient } from "@/lib/supabase/client";
import {
  logoutTitle,
  logoutMessage,
  saveProfile,
  requireProfileOwner,
  profileName,
} from "@/lib/profile";
import { ProfileAvatar, useProfile } from "./profile-provider";
import { Icon } from "./icon";

function Confirm({
  title,
  children,
  onCancel,
  onConfirm,
  busy = false,
}: {
  title: string;
  children: ReactNode;
  onCancel: () => void;
  onConfirm: () => void;
  busy?: boolean;
}) {
  const dialog = useRef<HTMLDialogElement>(null),
    cancel = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const element = dialog.current;
    const rootOverflow = document.documentElement.style.overflow;
    const bodyOverflow = document.body.style.overflow;
    document.documentElement.style.overflow = "hidden";
    document.body.style.overflow = "hidden";
    element?.showModal();
    cancel.current?.focus();
    return () => {
      element?.close();
      document.documentElement.style.overflow = rootOverflow;
      document.body.style.overflow = bodyOverflow;
    };
  }, []);
  return (
    <dialog
      ref={dialog}
      className="account-dialog-overlay fixed inset-0 z-[600] flex items-center justify-center p-4"
      aria-labelledby="account-dialog-title"
      onCancel={(e) => {
        e.preventDefault();
        if (!busy) onCancel();
      }}
    >
      <div className="account-dialog w-full max-w-md">
        <h2 id="account-dialog-title">{title}</h2>
        <div>{children}</div>
        <div className="actions">
          <button
            ref={cancel}
            type="button"
            className="secondary"
            disabled={busy}
            onClick={onCancel}
          >
            Cancel
          </button>
          <button type="button" disabled={busy} onClick={onConfirm}>
            {busy
              ? "Please wait…"
              : title === logoutTitle
                ? "Log out"
                : "Discard changes"}
          </button>
        </div>
      </div>
    </dialog>
  );
}
function Password({
  label,
  name,
  min = 1,
}: {
  label: string;
  name: string;
  min?: number;
}) {
  const [show, setShow] = useState(false);
  return (
    <>
      <label htmlFor={name}>{label}</label>
      <div className="auth-password-field">
        <input
          id={name}
          name={name}
          type={show ? "text" : "password"}
          autoComplete={
            name === "current" ? "current-password" : "new-password"
          }
          minLength={min}
          maxLength={128}
          required
        />
        <button
          type="button"
          className="auth-password-toggle"
          aria-label={`${show ? "Hide" : "Show"} ${label.toLowerCase()}`}
          aria-pressed={show}
          onClick={() => setShow(!show)}
        >
          <Icon name={show ? "eye-off" : "eye"} />
        </button>
      </div>
    </>
  );
}
export function AccountPanel() {
  const { user, error, loading } = useProfile();
  return user ? (
    <AccountDetails key={user.id} />
  ) : (
    <section className="account-page">
      <h1>Your account</h1>
      <p role={loading ? "status" : "alert"}>
        {loading
          ? "Verifying your account…"
          : error || "Your session ended. Please sign in again."}
      </p>
      <button onClick={() => window.location.replace("/auth")}>Sign In</button>
    </section>
  );
}
function AccountDetails() {
  const { user, profile, avatar, error, loading, refresh } = useProfile(),
    router = useRouter();
  const [mode, setMode] = useState<"profile" | "password" | "email" | null>(
      null,
    ),
    [busy, setBusy] = useState(false),
    [message, setMessage] = useState(""),
    [failed, setFailed] = useState(false),
    [dirty, setDirty] = useState(false);
  const [full, setFull] = useState(""),
    [display, setDisplay] = useState(""),
    [image, setImage] = useState<File | null>(null),
    [remove, setRemove] = useState(false),
    [preview, setPreview] = useState<string | null>(null);
  const [confirm, setConfirm] = useState<"logout" | "discard" | null>(null),
    pendingLeave = useRef<(() => void) | null>(null),
    owner = useRef(user?.id);
  const [base, setBase] = useState<typeof profile>(null);
  const dirtyRef = useRef(false),
    busyRef = useRef(false),
    modeRef = useRef(mode);
  useEffect(() => {
    dirtyRef.current = dirty;
    busyRef.current = busy;
    modeRef.current = mode;
  }, [dirty, busy, mode]);
  useEffect(() => {
    owner.current = user?.id;
    return () => {
      owner.current = undefined;
    };
  }, [user?.id]);
  const previewUrl = useRef<string | null>(null);
  useEffect(
    () => () => {
      if (previewUrl.current) URL.revokeObjectURL(previewUrl.current);
    },
    [],
  );
  function selectImage(file: File | null) {
    if (previewUrl.current) URL.revokeObjectURL(previewUrl.current);
    const url = file ? URL.createObjectURL(file) : null;
    previewUrl.current = url;
    setImage(file);
    setPreview(url);
  }
  useEffect(() => {
    if (!mode) return;
    const unload = (e: BeforeUnloadEvent) => {
      if (dirtyRef.current || busyRef.current) {
        e.preventDefault();
        e.returnValue = "";
      }
    };
    const click = (e: MouseEvent) => {
      const a = (e.target as Element).closest(
        "a[href]",
      ) as HTMLAnchorElement | null;
      if (!a || a.target === "_blank" || e.ctrlKey || e.metaKey) return;
      if (dirtyRef.current || busyRef.current) {
        e.preventDefault();
        e.stopPropagation();
        if (busyRef.current) return;
        pendingLeave.current = () => router.push(a.href);
        setConfirm("discard");
      }
    };
    // A same-URL sentinel makes browser Back cancellable while editing.
    window.history.pushState(null, "", window.location.href);
    const back = () => {
      if (!modeRef.current) return;
      if (dirtyRef.current || busyRef.current) {
        window.history.pushState(null, "", window.location.href);
        if (!busyRef.current) {
          pendingLeave.current = () => {
            modeRef.current = null;
            window.history.go(-2);
          };
          setConfirm("discard");
        }
      } else {
        modeRef.current = null;
        setMode(null);
      }
    };
    window.addEventListener("beforeunload", unload);
    document.addEventListener("click", click, true);
    window.addEventListener("popstate", back);
    return () => {
      window.removeEventListener("beforeunload", unload);
      document.removeEventListener("click", click, true);
      window.removeEventListener("popstate", back);
    };
  }, [mode, router]);
  function close() {
    setMode(null);
    selectImage(null);
    setRemove(false);
    setDirty(false);
    setMessage("");
  }
  function leave() {
    if (dirty) {
      pendingLeave.current = close;
      setConfirm("discard");
    } else close();
  }
  function edit(next: typeof mode) {
    setBase(profile);
    setFull(profile?.full_name ?? "");
    setDisplay(profile?.display_name ?? "");
    selectImage(null);
    setRemove(false);
    setDirty(false);
    setMessage("");
    setFailed(false);
    setMode(next);
  }
  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (busy || !user) return;
    const id = user.id,
      form = new FormData(e.currentTarget);
    setBusy(true);
    setMessage("");
    setFailed(false);
    try {
      const client = browserClient();
      await requireProfileOwner(client, id);
      let text = "Profile changes saved.";
      if (mode === "profile") {
        if (!base) throw Error("Refresh your profile before saving.");
        const result = await saveProfile(
          client,
          base!,
          full,
          display,
          image,
          remove,
        );
        if (result.cleanupPending)
          text =
            "Profile saved. An old private image could not be removed. Contact the CampusGuide team for cleanup.";
      } else {
        const current = String(form.get("current") ?? "");
        const newPassword = String(form.get("new-password") ?? "");
        if (
          mode === "password" &&
          (newPassword.length < 8 ||
            newPassword !== form.get("confirm-password"))
        )
          throw Error("Use at least 8 characters and matching new passwords.");
        const login = await client.auth.signInWithPassword({
          email: user.email!,
          password: current,
        });
        if (login.error)
          throw Error("Your current password could not be verified.");
        if (login.data.user?.id !== id)
          throw Error("Your account changed. Sign in again.");
        await requireProfileOwner(client, id);
        if (owner.current !== id)
          throw Error("Your account changed. Please sign in again.");
        const result =
          mode === "password"
            ? await client.auth.updateUser({
                password: newPassword,
                current_password: current,
                ...(form.get("nonce")
                  ? { nonce: String(form.get("nonce")) }
                  : {}),
              })
            : await client.auth.updateUser(
                { email: String(form.get("new-email") ?? "").trim() },
                { emailRedirectTo: `${window.location.origin}/auth/callback` },
              );
        if (result.error) throw result.error;
        text =
          mode === "password"
            ? "Password changed securely."
            : "Check the confirmation emails at your current and new addresses. Your email changes only after the required verification.";
      }
      if (owner.current !== id) return;
      close();
      setMessage(text);
      await refresh();
      router.refresh();
    } catch (e) {
      if (owner.current === id) {
        setFailed(true);
        setMessage(
          e instanceof Error
            ? e.message
            : "Your change could not be saved. Please try again.",
        );
      }
    } finally {
      if (owner.current === id) setBusy(false);
    }
  }
  async function logout() {
    if (busy || !user) return;
    const id = user.id;
    setBusy(true);
    setMessage("");
    setFailed(false);
    try {
      await requireProfileOwner(browserClient(), id);
      const r = await browserClient().auth.signOut({ scope: "local" });
      if (r.error) throw r.error;
      window.location.replace("/auth");
    } catch {
      if (!(await browserClient().auth.getSession()).data.session) {
        window.location.replace("/auth?error=logout");
        return;
      }
      setFailed(true);
      setMessage("Unable to log out. Check your connection and try again.");
      setBusy(false);
      setConfirm(null);
    }
  }
  if (!user) return null;
  return (
    <section className="account-page" key={user.id}>
      <div className="account-heading">
        <div>
          <p className="eyebrow">Your CampusGuide</p>
          <h1>Your account</h1>
        </div>
        <button
          className="secondary"
          disabled={busy || loading || !!mode}
          onClick={() => void refresh()}
        >
          Refresh account
        </button>
      </div>
      <div className="account-profile-header">
        <ProfileAvatar />
        <div>
          <h2>{profileName(profile, user.email)}</h2>
          <p>{user.email}</p>
          <span className="fine-print">
            Email verified · Private student account
          </span>
        </div>
        <button
          disabled={busy || loading || !profile || !!mode}
          onClick={() => edit("profile")}
        >
          Edit Profile
        </button>
      </div>
      {loading && <p role="status">Loading your private profile…</p>}
      {error && (
        <p className="notice" role="status">
          {error}
        </p>
      )}
      {message && (
        <p
          className={`notice ${failed ? "error" : ""}`}
          role={failed ? "alert" : "status"}
        >
          {message}
        </p>
      )}
      {mode ? (
        <form
          className="account-section account-editor"
          onSubmit={submit}
          onChange={() => setDirty(true)}
        >
          <h2>
            {mode === "profile"
              ? "Edit Profile"
              : mode === "password"
                ? "Change password"
                : "Update email address"}
          </h2>
          <fieldset disabled={busy}>
            {mode === "profile" ? (
              <>
                <div className="account-edit-avatar">
                  {preview || (!remove && avatar) ? (
                    <img
                      src={preview ?? avatar!}
                      alt="Selected profile picture"
                    />
                  ) : (
                    <ProfileAvatar hideImage={remove} />
                  )}
                  <div>
                    <label htmlFor="avatar-file">Change profile picture</label>
                    <input
                      id="avatar-file"
                      type="file"
                      accept="image/jpeg,image/png,image/webp"
                      onChange={(e) => {
                        selectImage(e.target.files?.[0] ?? null);
                        setRemove(false);
                      }}
                    />
                    <p className="fine-print">
                      JPEG, PNG or WebP · Up to 2 MB and 4096 × 4096 pixels
                    </p>
                    {(image || profile?.avatar_path) && (
                      <button
                        type="button"
                        className="text-button"
                        onClick={() => {
                          selectImage(null);
                          setRemove(true);
                          setDirty(true);
                        }}
                      >
                        Remove profile picture
                      </button>
                    )}
                  </div>
                </div>
                <label htmlFor="full-name">Full name</label>
                <input
                  id="full-name"
                  value={full}
                  maxLength={100}
                  required
                  onChange={(e) => setFull(e.target.value)}
                />
                <label htmlFor="display-name">Preferred display name</label>
                <input
                  id="display-name"
                  value={display}
                  maxLength={100}
                  onChange={(e) => setDisplay(e.target.value)}
                />
              </>
            ) : (
              <>
                <Password name="current" label="Current password" />
                {mode === "password" ? (
                  <>
                    <Password
                      name="new-password"
                      label="New password"
                      min={8}
                    />
                    <Password
                      name="confirm-password"
                      label="Confirm new password"
                      min={8}
                    />
                    <label htmlFor="nonce">
                      Verification code (if requested)
                    </label>
                    <input
                      id="nonce"
                      name="nonce"
                      autoComplete="one-time-code"
                      maxLength={128}
                    />
                    <button
                      className="text-button"
                      type="button"
                      onClick={async () => {
                        setBusy(true);
                        try {
                          const r = await browserClient().auth.reauthenticate();
                          if (r.error) throw r.error;
                          setFailed(false);
                          setMessage(
                            "Check your email for the password verification code.",
                          );
                        } catch {
                          setFailed(true);
                          setMessage(
                            "The code could not be sent. Please retry.",
                          );
                        } finally {
                          setBusy(false);
                        }
                      }}
                    >
                      Request verification code
                    </button>
                  </>
                ) : (
                  <>
                    <label htmlFor="new-email">New email address</label>
                    <input
                      id="new-email"
                      name="new-email"
                      type="email"
                      maxLength={254}
                      required
                      autoComplete="email"
                    />
                    <p className="fine-print">
                      Keep your current address until the Supabase verification
                      flow is complete.
                    </p>
                  </>
                )}
              </>
            )}
            <div className="actions">
              <button type="submit">{busy ? "Saving…" : "Save Changes"}</button>
              <button className="secondary" type="button" onClick={leave}>
                Cancel
              </button>
            </div>
          </fieldset>
        </form>
      ) : (
        <>
          <section className="account-section">
            <h2>Personal Information</h2>
            <dl>
              <div>
                <dt>Full name</dt>
                <dd>{profile?.full_name || "Not added"}</dd>
              </div>
              <div>
                <dt>Preferred display name</dt>
                <dd>{profile?.display_name || "Not added"}</dd>
              </div>
              <div>
                <dt>Email address</dt>
                <dd>{user.email}</dd>
              </div>
            </dl>
          </section>
          <section className="account-section">
            <h2>Account Security</h2>
            <p>
              Your profile and pictures are private. Refresh this page to see
              changes made on another device.
            </p>
            <div className="actions">
              <button className="secondary" onClick={() => edit("password")}>
                Change password
              </button>
              <button className="secondary" onClick={() => edit("email")}>
                Update email address
              </button>
            </div>
            {user.pendingEmail && (
              <p className="fine-print">
                Email verification is pending. Your current address remains
                active.
              </p>
            )}
          </section>
          <button
            className="secondary account-logout"
            disabled={busy}
            onClick={() => setConfirm("logout")}
          >
            <Icon name="user" />
            Log out
          </button>
        </>
      )}
      {confirm && (
        <Confirm
          title={
            confirm === "logout" ? logoutTitle : "Discard unsaved changes?"
          }
          busy={busy}
          onCancel={() => {
            setConfirm(null);
            pendingLeave.current = null;
          }}
          onConfirm={
            confirm === "logout"
              ? () => void logout()
              : () => {
                  const next = pendingLeave.current;
                  pendingLeave.current = null;
                  setConfirm(null);
                  setDirty(false);
                  next?.();
                }
          }
        >
          {confirm === "logout"
            ? logoutMessage
            : "Your unsaved account changes will be discarded."}
        </Confirm>
      )}
    </section>
  );
}
