"""Static deployment packaging regressions. No Flutter build or hosted writes."""
import json
from pathlib import Path
import tempfile
import unittest

from build_flutter_site import package_web
from flutter_release import ROOT


class FlutterSiteTests(unittest.TestCase):
    def test_packaging_preserves_app_and_wraps_only_web(self):
        with tempfile.TemporaryDirectory(dir=ROOT / 'build') as directory:
            root = Path(directory)
            compiled = root / 'compiled'
            compiled.mkdir()
            (compiled / 'index.html').write_text('<head><base href="/app/"></head><body><script src="flutter_bootstrap.js" async></script></body>', encoding='utf-8')
            (compiled / 'manifest.json').write_text('{"start_url":"."}', encoding='utf-8')
            (compiled / 'main.dart.js').write_bytes(b'real compiled bytes unchanged')
            (compiled / 'flutter.js.map').write_text('do not publish maps')
            output = package_web(compiled, root / 'site')
            app = output / 'static/app'
            self.assertEqual((app / 'main.dart.js').read_bytes(), b'real compiled bytes unchanged')
            self.assertFalse((app / 'flutter.js.map').exists())
            self.assertIn('/enter-frame.js', (app / 'index.html').read_text())
            self.assertNotIn('src="flutter_bootstrap.js"', (app / 'index.html').read_text())
            self.assertIn('iframe', (output / 'static/index.html').read_text())
            self.assertEqual(json.loads((app / 'manifest.json').read_text())['start_url'], '/')
            routes = json.loads((output / 'config.json').read_text())['routes']
            self.assertEqual(routes[0]['headers']['Cache-Control'], 'no-store')
            self.assertEqual(routes[1], {'handle': 'filesystem'})


if __name__ == '__main__':
    unittest.main()
