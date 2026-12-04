"""Regression checks for the credential gate; synthetic values stay in memory."""
import json
import unittest
from check_source_secrets import findings


class CredentialGateTests(unittest.TestCase):
    def test_supported_token_and_private_key_formats(self):
        samples = {
            "supabase-secret": "sb_" + "secret_" + "x" * 25,
            "github-token": "gh" + "p_" + "a" * 30,
            "jwt": "eyJ" + "a" * 30 + "." + "b" * 30 + "." + "c" * 30,
            "aws-access-id": "AK" + "IA" + "A" * 16,
            "private-key": "-----BEGIN " + "PRIVATE KEY-----",
            "credential-url": "https://" + "account:" + "value@example.invalid/path",
            "literal-secret": 'password = "' + "synthetic-value" + '"',
        }
        for label, sample in samples.items():
            with self.subTest(label=label):
                self.assertIn(label, findings("source.txt", sample.encode()))

    def test_config_and_signing_names_are_rejected(self):
        for name in [".env", "next-app/.env.local", "release.jks", "android/key.properties", ".npmrc", "private/students.csv", "student-records/export.json", "signed-documents/form.pdf", "lib/services/docs/FINAL_TERM_PROJECTPROPOSAL.pdf", "submission.signed.pdf"]:
            with self.subTest(path=name):
                self.assertTrue(findings(name, b""))

    def test_empty_examples_are_allowed_but_populated_examples_are_rejected(self):
        self.assertEqual(findings("next-app/.env.example", b"NEXT_PUBLIC_SUPABASE_URL=\nNEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=\n"), [])
        self.assertEqual(findings(".env.flutter.example", json.dumps({"SUPABASE_URL": "", "SUPABASE_PUBLISHABLE_KEY": ""}).encode()), [])
        self.assertIn("populated-environment-example", findings(".env.example", b"SETTING=filled"))
        self.assertIn("populated-environment-example", findings(".env.flutter.example", b'{"SETTING":"filled"}'))

    def test_public_urls_and_runtime_password_variables_are_allowed(self):
        self.assertEqual(findings("auth.ts", b"const password = String(form.get('password')); https://dnsc.edu.ph/"), [])


if __name__ == "__main__":
    unittest.main()
