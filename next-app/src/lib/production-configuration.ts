export function validateProductionConfiguration(
  environment: Record<string, string | undefined>,
  approved: { url: string; key: string },
) {
  const url = environment.NEXT_PUBLIC_SUPABASE_URL;
  const key = environment.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
  if (
    url !== approved.url ||
    key !== approved.key ||
    !/^https:\/\/[a-z0-9]+\.supabase\.co$/.test(url ?? "") ||
    !/^sb_publishable_[A-Za-z0-9_-]{20,}$/.test(key ?? "")
  ) {
    throw new Error(
      "Production requires the reviewed CampusGuide public Supabase URL and publishable key. Check the two NEXT_PUBLIC_SUPABASE variables. No configuration values were logged.",
    );
  }
}
