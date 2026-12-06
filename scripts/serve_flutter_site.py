"""Local static deployment acceptance; never log callback URLs or Referers."""
import argparse
from functools import partial
from http.server import ThreadingHTTPServer

from build_flutter_site import SITE
from serve_flutter_preview import PreviewHandler


class SiteHandler(PreviewHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        self.send_header('Referrer-Policy', 'no-referrer')
        self.send_header('X-Frame-Options', 'SAMEORIGIN')
        self.send_header('X-Content-Type-Options', 'nosniff')
        super().end_headers()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--port', type=int, default=4301)
    args = parser.parse_args()
    root = SITE / '.vercel/output/static'
    if not (root / 'app/main.dart.js').is_file():
        parser.error('Run python scripts/build_flutter_site.py first.')
    server = ThreadingHTTPServer(('127.0.0.1', args.port), partial(SiteHandler, directory=str(root)))
    print(f'Independent Flutter site: http://127.0.0.1:{args.port}/ (request logging disabled)', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
