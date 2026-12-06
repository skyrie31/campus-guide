import 'dart:js_interop';

@JS('window.history.replaceState')
external void _replaceState(JSAny? data, JSString title, JSString url);

// Remove auth parameters from history without logging them or reloading.
void clearAuthCallbackUrl(Uri uri) {
  _replaceState(
    null,
    ''.toJS,
    Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    ).toString().toJS,
  );
}
