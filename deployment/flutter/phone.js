/* Same-origin storage and PKCE remain owned by Flutter, never by this shell. */
(() => {
  const frame = document.getElementById("campusguide");
  const resize = () =>
    document.documentElement.style.setProperty(
      "--phone-scale",
      Math.min(1, (innerWidth - 48) / 414, (innerHeight - 48) / 868),
    );
  resize();
  addEventListener("resize", resize);
  // Forward the callback once. Do not log, persist, or parse authentication data.
  frame.src = "/app/" + location.search + location.hash;
  if (location.search || location.hash) history.replaceState(null, "", "/");
})();
