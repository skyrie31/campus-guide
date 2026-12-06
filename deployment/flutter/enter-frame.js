// Direct email callbacks enter the same-origin presentation before Flutter
// starts. The iframe receives the original URI and stored PKCE verifier.
if (window.self === window.top) {
  location.replace("/" + location.search + location.hash);
} else {
  const bootstrap = document.createElement("script");
  bootstrap.src = "/app/flutter_bootstrap.js";
  bootstrap.async = true;
  document.body.appendChild(bootstrap);
}
