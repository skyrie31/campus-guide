"""Prepare accepted Android release assets; optionally verify an approved upload.

Never creates a GitHub release, pushes source, or changes hosted settings.
--verify-published downloads the exact public asset and writes reviewed website
metadata only after byte-for-byte SHA/size verification. Local acceptance flags
must reflect observed native and Auth tests, never an intention to test later.
"""
import argparse
import hashlib
import json
import shutil
import subprocess
import urllib.request

from flutter_release import APK, MANIFEST, ROOT, configuration, source_hashes, verify_apk


def accepted_manifest(manifest):
    required = ['available', 'configurationVerified', 'hostedConnectivityVerified',
                'signatureVerified', 'productionSigned', 'nativeInstallationVerified',
                'authAcceptanceVerified']
    if manifest.get('schemaVersion') != 2 or manifest.get('buildMode') != 'release' or any(manifest.get(key) is not True for key in required):
        raise ValueError('Production signing plus actual native/Auth acceptance are required. Do not promote an evaluation APK.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verify-published', action='store_true')
    args = parser.parse_args()
    try:
        manifest = json.loads(MANIFEST.read_text(encoding='utf-8'))
        accepted_manifest(manifest)
        if manifest['sourceHashes'] != source_hashes():
            raise ValueError('APK source hashes are stale. Rebuild and repeat acceptance.')
        size = APK.stat().st_size
        digest = hashlib.sha256(APK.read_bytes()).hexdigest()
        if size != manifest['bytes'] or digest != manifest['sha256']:
            raise ValueError('APK no longer matches its verified build receipt.')
        verification = verify_apk(configuration(), allow_debug=False)
        version = verification['version']
        label = version.replace('+', '-')
        filename = f'CampusGuide-{label}.apk'
        tag = f'v{label}'
        output = ROOT / 'tmp/release/github'
        output.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(APK, output / filename)
        (output / f'{filename}.sha256').write_text(f'{digest}  {filename}\n', encoding='ascii')
        notes = f'''CampusGuide Android {version}

Release-signed APK; minimum Android API {verification['minSdk']}.
File: {filename}
Size: {size} bytes
SHA-256: {digest}

Install on Android: download the APK, open it, allow installation from this
trusted source if prompted, then restore the source permission afterward.
Sign in using your confirmed CampusGuide account. No environment setup needed.
The APK is Android-only. iPhone users can use the independent web applications.

Native installation and authentication acceptance are recorded in the local
release receipt. See the current module compliance report for content and
cross-platform acceptance limitations; compilation does not verify all modules.
'''
        (output / 'release-notes.txt').write_text(notes, encoding='utf-8')
        if args.verify_published:
            commit = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
            api = 'https://api.github.com/repos/skyrie31/campus-guide'
            def get_json(path):
                request = urllib.request.Request(api + path, headers={'Accept': 'application/vnd.github+json', 'User-Agent': 'CampusGuide-release-verifier'})
                with urllib.request.urlopen(request, timeout=30) as response:
                    return json.load(response)
            release = get_json('/releases/tags/' + tag)
            if release.get('draft') or release.get('prerelease'):
                raise ValueError('Public download requires a published final release.')
            reference = get_json('/git/ref/tags/' + tag)['object']
            if reference['type'] == 'tag':
                reference = get_json('/git/tags/' + reference['sha'])['object']
            if reference['type'] != 'commit' or reference['sha'] != commit:
                raise ValueError('The release tag does not reference the reviewed current commit.')
            url = f'https://github.com/skyrie31/campus-guide/releases/download/{tag}/{filename}'
            matches = [asset for asset in release['assets'] if asset['name'] == filename]
            if len(matches) != 1 or matches[0]['size'] != size or matches[0]['browser_download_url'] != url:
                raise ValueError('Published release asset metadata does not match the accepted APK.')
            remote_hash = hashlib.sha256()
            remote_size = 0
            with urllib.request.urlopen(url, timeout=60) as response:
                while chunk := response.read(1024 * 1024):
                    remote_hash.update(chunk)
                    remote_size += len(chunk)
            if remote_size != size or remote_hash.hexdigest() != digest:
                raise ValueError('Downloaded public APK does not match the accepted APK.')
            metadata = {'schemaVersion': 1, 'release': {
                'version': version, 'bytes': size, 'sha256': digest, 'minSdk': verification['minSdk'],
                'builtOn': manifest['builtOn'], 'sourceCommit': commit, 'url': url,
                'published': True, 'productionSigned': True,
                'nativeInstallationVerified': True, 'authAcceptanceVerified': True,
            }}
            (ROOT / 'next-app/src/data/android-release.json').write_text(json.dumps(metadata, indent=2) + '\n', encoding='utf-8')
            print('PASS: public APK download matches the accepted release; website metadata prepared locally. Review/commit/deploy separately.')
        else:
            print(f'PASS: {version}, {size} bytes; versioned APK, checksum and release notes prepared in tmp/release/github/.')
            print('Not published. Request approval for the exact GitHub release before upload.')
        return 0
    except ValueError as error:
        print(f'STOP: {error}')
    except Exception as error:
        print(f'STOP: release preparation failed ({type(error).__name__}); no sensitive values logged.')
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
