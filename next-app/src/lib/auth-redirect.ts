const loopbackHosts = new Set(["localhost", "127.0.0.1", "[::1]"]);

// Next's local server can normalize request.url to localhost. Keep a local
// confirmation callback on the browser's original host so its cookies survive.
// Arbitrary Host/forwarded-host values must never become redirect destinations.
export function authCallbackOrigin(request: Pick<Request, "url" | "headers">) {
  const canonical = new URL(request.url);
  if (!loopbackHosts.has(canonical.hostname)) return canonical.origin;
  const host = request.headers.get("host");
  if (host) {
    try {
      const incoming = new URL(`${canonical.protocol}//${host}`);
      if (
        loopbackHosts.has(incoming.hostname) &&
        incoming.port === canonical.port &&
        !incoming.username &&
        !incoming.password &&
        incoming.pathname === "/" &&
        !incoming.search &&
        !incoming.hash
      )
        return incoming.origin;
    } catch {
      /* Malformed Host: retain the canonical origin. */
    }
  }
  return canonical.origin;
}
