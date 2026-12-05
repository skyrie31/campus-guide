import type { SupabaseClient } from "@supabase/supabase-js";
export const avatarBucket = "campus-profile-avatars";
export const maxAvatarBytes = 2097152;
export const logoutTitle = "Log out of CampusGuide?";
export const logoutMessage =
  "Are you sure you want to log out? Your saved locations, procedures, and personal notes will remain in your account.";
export type Profile = {
  user_id: string;
  full_name: string;
  display_name: string;
  avatar_path: string | null;
  created_at?: string;
  updated_at?: string;
};
export const emptyProfile = (id: string): Profile => ({
  user_id: id,
  full_name: "",
  display_name: "",
  avatar_path: null,
});
export const profileName = (p: Profile | null, email?: string) =>
  p?.display_name || p?.full_name || email?.split("@")[0] || "Your account";
export const initials = (name: string) =>
  name
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((x) => Array.from(x)[0] ?? "")
    .join("")
    .toUpperCase();
export function validateNames(full: string, display: string) {
  if (
    !full.trim() ||
    Array.from(full.trim()).length > 100 ||
    Array.from(display.trim()).length > 100 ||
    /[\u0000-\u001f\u007f]/.test(full + display)
  )
    throw Error(
      "Enter a full name and use no more than 100 characters per name.",
    );
}
export function avatarType(bytes: Uint8Array): { mime: string; ext: string } {
  if (!bytes.length || bytes.length > maxAvatarBytes)
    throw Error("Choose an image no larger than 2 MB.");
  if ([137, 80, 78, 71, 13, 10, 26, 10].every((v, i) => bytes[i] === v))
    return { mime: "image/png", ext: "png" };
  if (bytes[0] === 255 && bytes[1] === 216 && bytes[2] === 255)
    return { mime: "image/jpeg", ext: "jpg" };
  if (
    new TextDecoder().decode(bytes.slice(0, 4)) === "RIFF" &&
    new TextDecoder().decode(bytes.slice(8, 12)) === "WEBP"
  )
    return { mime: "image/webp", ext: "webp" };
  throw Error(
    "Choose a valid JPEG, PNG or WebP image. SVG and animated GIF are not supported.",
  );
}
export function ownAvatar(id: string, path: string) {
  if (
    !path.startsWith(id + "/") ||
    !/^[0-9a-f-]{36}\/[0-9a-f-]{36}\.(jpg|png|webp)$/.test(path)
  )
    throw Error("Invalid private avatar path.");
}
export async function requireProfileOwner(client: SupabaseClient, id: string) {
  const { data, error } = await client.auth.getUser();
  if (error || data.user?.id !== id || !data.user.email_confirmed_at)
    throw Error("Your account changed. Sign in again before saving.");
}
export async function readProfile(client: SupabaseClient, id: string) {
  const { data, error } = await client
    .from("profiles")
    .select("*")
    .eq("user_id", id)
    .maybeSingle();
  if (error)
    throw Error(
      ["PGRST205", "42P01"].includes(error.code)
        ? "Private profiles are awaiting approved backend setup. Account security and logout remain available."
        : "Your private profile could not be loaded. Refresh to retry.",
    );
  return (data as Profile | null) ?? emptyProfile(id);
}
export async function saveProfile(
  client: SupabaseClient,
  previous: Profile,
  full: string,
  display: string,
  image: File | null,
  remove: boolean,
) {
  validateNames(full, display);
  const id = previous.user_id;
  await requireProfileOwner(client, id);
  let uploaded: string | null = null;
  let committed = false;
  let path = remove ? null : previous.avatar_path;
  try {
    if (image) {
      const type = avatarType(new Uint8Array(await image.arrayBuffer()));
      if (image.type !== type.mime)
        throw Error("The image contents do not match its file type.");
      const bitmap = await createImageBitmap(image);
      const valid =
        bitmap.width > 0 &&
        bitmap.height > 0 &&
        bitmap.width <= 4096 &&
        bitmap.height <= 4096;
      bitmap.close();
      if (!valid) throw Error("Choose an image at most 4096 × 4096 pixels.");
      await requireProfileOwner(client, id);
      uploaded = `${id}/${crypto.randomUUID()}.${type.ext}`;
      const { error } = await client.storage
        .from(avatarBucket)
        .upload(uploaded, image, { upsert: false, contentType: type.mime });
      if (error)
        throw Error(
          "The private image could not be uploaded. Check backend setup and try again.",
        );
      path = uploaded;
    }
    await requireProfileOwner(client, id);
    const value = {
      full_name: full.trim(),
      display_name: display.trim(),
      avatar_path: path,
    };
    const request = previous.updated_at
      ? client
          .from("profiles")
          .update(value)
          .eq("user_id", id)
          .eq("updated_at", previous.updated_at)
      : client.from("profiles").insert({ user_id: id, ...value });
    const { data, error } = await request.select().single();
    if (error)
      throw Error(
        "Profile save failed or changed on another device. Refresh before trying again.",
      );
    committed = true;
    let cleanupPending = false;
    if (previous.avatar_path && previous.avatar_path !== path) {
      ownAvatar(id, previous.avatar_path);
      try {
        await requireProfileOwner(client, id);
        const r = await client.storage
          .from(avatarBucket)
          .remove([previous.avatar_path]);
        cleanupPending = !!r.error;
      } catch {
        cleanupPending = true;
      }
    }
    return { profile: data as Profile, cleanupPending };
  } finally {
    if (uploaded && !committed) {
      try {
        await requireProfileOwner(client, id);
        await client.storage.from(avatarBucket).remove([uploaded]);
      } catch {
        /* Owner-bound orphan only; never delete as another account. */
      }
    }
  }
}
