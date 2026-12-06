"""Build and verify a local release APK; never publish. Requires Python + Flutter.

Default: bundled public configuration and private Android release signing.
--config-file: optional ignored public define file, strictly matching production.
--allow-debug-signing: explicit local evaluation only; never production release.
"""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

from flutter_release import APK, MANIFEST, ROOT, configuration, hosted_check, source_hashes, verify_apk


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config-file', type=Path)
    parser.add_argument('--allow-debug-signing', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    # Failed attempts cannot advertise an older APK. Preserve the old file.
    MANIFEST.write_text('{"schemaVersion":2,"available":false}\n', encoding='utf-8')
    try:
        values = configuration(args.config_file)
        snapshot = MANIFEST.parent / 'flutter-public-defines.json'
        snapshot.write_text(json.dumps(values), encoding='utf-8')
        dart, flutter = shutil.which('dart'), shutil.which('flutter')
        if not dart or not flutter:
            raise ValueError('Flutter and Dart must be available on PATH.')
        subprocess.run([dart, 'scripts/validate_flutter_configuration.dart', str(snapshot), '--production'], check=True)
        if not (ROOT / 'android/key.properties').exists() and not args.allow_debug_signing:
            raise ValueError('Private release signing is missing. Configure ignored android/key.properties, or explicitly select --allow-debug-signing for local evaluation.')
        hosted_check(values)
        before = source_hashes()
        environment = os.environ.copy()
        environment.pop('ORG_GRADLE_PROJECT_campusGuideAllowDebugSigning', None)
        environment.pop('DEBUG', None)
        build = [flutter, 'build', 'apk', '--release', f'--dart-define-from-file={snapshot}']
        if args.allow_debug_signing:
            build.append('--android-project-arg=campusGuideAllowDebugSigning=true')
        subprocess.run(build, env=environment, check=True)
        verification = verify_apk(values, args.allow_debug_signing)
        if before != source_hashes():
            raise ValueError('Flutter source changed during the build. Rebuild before enabling a download.')
        connectivity = hosted_check(values)
        manifest = {'schemaVersion': 2, 'available': True, 'buildMode': 'release', **verification,
                    'bytes': APK.stat().st_size, 'sha256': hashlib.sha256(APK.read_bytes()).hexdigest(),
                    'builtOn': datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=8))).date().isoformat(),
                    'configurationSha256': hashlib.sha256((values['SUPABASE_URL'] + '\n' + values['SUPABASE_PUBLISHABLE_KEY']).encode()).hexdigest(),
                    'hostedConnectivityVerified': True, 'hostedChecks': connectivity,
                    'sourceHashes': before, 'nativeInstallationVerified': False,
                    'authAcceptanceVerified': False, 'published': False}
        temporary = MANIFEST.with_suffix('.pending.json')
        temporary.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
        temporary.replace(MANIFEST)
        print(json.dumps({key: value for key, value in manifest.items() if key != 'sourceHashes'}))
        return 0
    except ValueError as error:
        print(f'FAIL: {error}', file=sys.stderr)
    except Exception as error:
        print(f'FAIL: release verification stopped ({type(error).__name__}). No download enabled.', file=sys.stderr)
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
