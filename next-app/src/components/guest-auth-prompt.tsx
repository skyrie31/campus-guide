"use client";
import Link from "next/link";
import { useEffect, useId, useRef } from "react";

export function GuestAuthPrompt() {
  return (
    <>
      <p>
        Sign in or create an account to save favorites and personal notes. Your
        records stay private and are shared with your CampusGuide mobile
        account.
      </p>
      <div className="actions">
        <Link className="button" href="/auth">
          Sign In
        </Link>
        <Link className="button secondary" href="/auth?mode=signup">
          Create an Account
        </Link>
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
      <GuestAuthPrompt />
      <button className="text-button" onClick={onClose}>
        Close
      </button>
    </dialog>
  );
}
