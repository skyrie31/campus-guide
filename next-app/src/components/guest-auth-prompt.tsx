"use client";
import Link from "next/link";
import { useEffect, useId, useRef } from "react";

export function GuestAuthPrompt({ onContinue }: { onContinue?: () => void }) {
  return (
    <>
      <p>
        Sign in or create an account to save favorites and personal notes. Your
        records stay private and are shared with your CampusGuide mobile
        account.
      </p>
      <p>You can explore all campus information as a guest.</p>
      <div className="actions">
        <Link className="button" href="/auth">
          Sign In
        </Link>
        <Link className="button secondary" href="/auth?mode=signup">
          Create an Account
        </Link>
        {onContinue ? (
          <button className="secondary" onClick={onContinue}>
            Continue as Guest
          </button>
        ) : (
          <Link className="button secondary" href="/">
            Continue as Guest
          </Link>
        )}
      </div>
    </>
  );
}

export function GuestAuthDialog({ onClose }: { onClose: () => void }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const headingId = useId();
  useEffect(() => {
    const element = dialog.current;
    element?.showModal();
    return () => element?.close();
  }, []);
  return (
    <dialog
      ref={dialog}
      className="guest-dialog card"
      aria-labelledby={headingId}
      onCancel={onClose}
    >
      <h2 id={headingId}>Make CampusGuide yours</h2>
      <GuestAuthPrompt onContinue={onClose} />
    </dialog>
  );
}
