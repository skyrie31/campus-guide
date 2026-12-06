"""Local release regressions; no hosted requests or APK build."""
import json
from pathlib import Path
import tempfile
import unittest
from flutter_release import configuration, public_defaults


class ReleaseConfigurationTests(unittest.TestCase):
    def test_no_local_file_uses_approved_public_defaults(self):
        self.assertEqual(configuration(), public_defaults())

    def test_missing_malformed_secret_and_wrong_project_abort(self):
        defaults = public_defaults()
        invalid = [
            {}, {**defaults, 'SUPABASE_URL': ''},
            {**defaults, 'SUPABASE_URL': 'https://otherproject.supabase.co'},
            {**defaults, 'SUPABASE_PUBLISHABLE_KEY': 'sb_' + 'secret_' + 'x' * 30},
            {**defaults, 'SUPABASE_PUBLISHABLE_KEY': defaults['SUPABASE_PUBLISHABLE_KEY'] + '\n'},
            {**defaults, 'unexpected': 'forbidden'},
        ]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'public.json'
            for values in invalid:
                with self.subTest(fields=list(values)):
                    path.write_text(json.dumps(values), encoding='utf-8')
                    with self.assertRaises(ValueError):
                        configuration(path)


if __name__ == '__main__':
    unittest.main()
