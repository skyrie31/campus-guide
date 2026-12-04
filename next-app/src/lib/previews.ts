import manifest from "@/data/flutter-previews.json";
export function flutterPreview(screen: string) {
  const file = (manifest.files as Record<string, { sha256: string }>)[screen];
  if (!file) throw new Error("Unknown Flutter preview");
  return `/previews/flutter-${screen}.png?v=${file.sha256.slice(0, 12)}`;
}
