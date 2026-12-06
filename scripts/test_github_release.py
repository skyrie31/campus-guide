"""Production acceptance gates; no network or publication."""
import unittest
from prepare_github_release import accepted_manifest


class ReleaseAcceptanceTests(unittest.TestCase):
    def test_each_observed_acceptance_is_mandatory(self):
        manifest = dict(schemaVersion=2, buildMode='release')
        keys = ['available', 'configurationVerified', 'hostedConnectivityVerified',
                'signatureVerified', 'productionSigned', 'nativeInstallationVerified',
                'authAcceptanceVerified']
        manifest.update(dict.fromkeys(keys, True))
        accepted_manifest(manifest)
        for key in keys:
            with self.subTest(key=key), self.assertRaises(ValueError):
                accepted_manifest({**manifest, key: False})


if __name__ == '__main__':
    unittest.main()
