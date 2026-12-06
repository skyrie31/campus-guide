"""Serve the built Flutter preview on loopback without logging auth URLs."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class PreviewHandler(SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        # Confirmation codes can arrive in the query string. Never print the
        # request target, error text or Referer, including on error responses.
        pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--port', type=int, default=4300)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1] / 'build' / 'web'
    if not (root / 'index.html').is_file():
        parser.error('Build the Flutter web preview first.')
    server = ThreadingHTTPServer(
        ('127.0.0.1', args.port), partial(PreviewHandler, directory=str(root))
    )
    print(f'Flutter preview: http://127.0.0.1:{args.port}/ (request logging disabled)', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    main()
