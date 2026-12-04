"""Limited credential-pattern check. Report paths/labels, never matching values.

Default: original application/docs scope. --git-candidates: tracked + unignored
files. --staged: actual staged blobs, even if working files were changed later.
--files-from: reviewed newline-delimited paths before repository initialization.
"""
import argparse
import json
from pathlib import Path
import re
import subprocess

PATTERNS = {
    "private-key": re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    "supabase-secret": re.compile(r"sb_secret_[A-Za-z0-9_-]{15,}"),
    "jwt": re.compile(r"eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{15,}"),
    "github-token": re.compile(r"(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{30,})"),
    "aws-access-id": re.compile(r"\b(?:AKIA|ASIA)[A-Z0-9]{16}\b"),
    "credential-url": re.compile(r"(?:https?|postgres(?:ql)?)://[^\s/:@]+:[^\s@/]+@", re.I),
    "literal-secret": re.compile(
        r'''\b(?:supabase_service_role_key|service_role_key|client_secret|secret_key|access_token|refresh_token|password)\s*[=:]\s*["']([^"'\r\n]{8,})["']''', re.I
    ),
}
EXAMPLES = {".env.example", ".env.flutter.example"}
KEY_SUFFIXES = {".pem", ".key", ".p12", ".pfx", ".jks", ".keystore"}
LOCAL_NAMES = {".npmrc", ".pypirc", ".netrc", ".git-credentials", "key.properties", "local.properties"}
PRIVATE_PARTS = {"private", "student-records", "signed-documents", ".aws", ".azure", ".gcloud", ".secrets", "secrets"}


def git_bytes(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True).stdout


def findings(path, data):
    """Inspect bytes from the working tree or index; return labels only."""
    path = Path(path)
    labels = []
    name = path.name.lower()
    if (name == ".env" or name.startswith(".env.")) and name not in EXAMPLES:
        labels.append("local-environment-file")
    if name in LOCAL_NAMES or path.suffix.lower() in KEY_SUFFIXES:
        labels.append("local-credential-or-signing-file")
    if any(part.lower() in PRIVATE_PARTS for part in path.parts):
        labels.append("private-record-or-credential-directory")
    if name == "final_term_projectproposal.pdf" or name.endswith((".signed.pdf", ".signed.docx", ".p7s")):
        labels.append("signed-academic-document")
    text = data.decode("utf-8", errors="replace")
    for label, pattern in PATTERNS.items():
        if pattern.search(text):
            labels.append(label)
    if name in EXAMPLES:
        try:
            if name == ".env.flutter.example":
                values = json.loads(text)
                if not isinstance(values, dict) or any(value != "" for value in values.values()):
                    labels.append("populated-environment-example")
            else:
                for line in text.splitlines():
                    line = line.strip()
                    if line and not line.startswith("#") and ("=" not in line or line.split("=", 1)[1].strip() not in {"", "''", '""'}):
                        labels.append("populated-environment-example")
                        break
        except (ValueError, TypeError):
            labels.append("invalid-environment-example")
    return labels


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--git-candidates", action="store_true")
    group.add_argument("--staged", action="store_true")
    group.add_argument("--files-from", type=Path)
    options = parser.parse_args()
    root = Path.cwd().resolve()
    try:
        if options.staged:
            paths = git_bytes("diff", "--cached", "--name-only", "--diff-filter=ACMR", "-z").decode().split("\0")
        elif options.git_candidates:
            paths = git_bytes("ls-files", "--cached", "--others", "--exclude-standard", "-z").decode().split("\0")
        elif options.files_from:
            paths = options.files_from.read_text(encoding="utf-8-sig").splitlines()
        else:
            extensions = {".dart", ".ts", ".tsx", ".json", ".sql", ".md", ".txt"}
            paths = [str(path) for directory in ["lib", "next-app/src", "supabase", "docs"]
                     for path in Path(directory).rglob("*") if path.is_file() and path.suffix in extensions]
        hits, count = [], 0
        for value in sorted(set(filter(None, paths))):
            path = Path(value)
            if path.is_absolute() or ".." in path.parts or ".git" in path.parts:
                raise ValueError("Candidate path is outside the allowed project scope")
            absolute = root / path
            if not absolute.resolve().is_relative_to(root) or absolute.is_symlink():
                raise ValueError("Candidate is a symlink or leaves the workspace")
            data = git_bytes("show", ":" + path.as_posix()) if options.staged else absolute.read_bytes()
            count += 1
            labels = findings(path, data)
            if labels:
                hits.append({"path": path.as_posix(), "checks": labels})
        print(f"Scanned {count} {'staged blobs' if options.staged else 'files'}.")
        print("Potential credential matches (paths and labels only):", json.dumps(hits))
        return 1 if hits else 0
    except (OSError, ValueError, subprocess.CalledProcessError):
        print("Scan could not complete. Check repository access, candidate paths and readable files; no file contents were printed.")
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
