"""Recheck an already verified local build; never bless an old APK."""
import hashlib
import json
from flutter_release import APK, MANIFEST, configuration, hosted_check, source_hashes, verify_apk


def main():
    try:
        manifest = json.loads(MANIFEST.read_text(encoding='utf-8'))
        if manifest.get('schemaVersion') != 2 or manifest.get('available') is not True:
            raise ValueError('Build with scripts/build_flutter_release.py first.')
        if manifest.get('sourceHashes') != source_hashes():
            raise ValueError('Flutter source changed; rebuild the APK.')
        if hashlib.sha256(APK.read_bytes()).hexdigest() != manifest.get('sha256'):
            raise ValueError('APK changed; rebuild and verify it.')
        values = configuration()
        result = verify_apk(values, allow_debug=not manifest.get('productionSigned'))
        hosted_check(values)
        print(json.dumps({'result': 'PASS', **result, 'sha256': manifest['sha256']}))
        return 0
    except ValueError as error:
        print(f'FAIL: {error}')
    except Exception as error:
        print(f'FAIL: verification stopped ({type(error).__name__}); no values logged.')
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
