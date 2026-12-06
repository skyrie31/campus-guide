"""Run locally in your own terminal. Password input is hidden; never publish keys.

Creates a NEW release keystore and ignored key.properties. Never overwrites an
existing signing identity. Back up both securely before distributing an APK.
"""
import getpass
import os
from pathlib import Path
import shutil
import subprocess

from flutter_release import ROOT


def main():
    keystore = ROOT / '.secrets/signing/campusguide-release.jks'
    properties = ROOT / 'android/key.properties'
    if keystore.exists() or properties.exists():
        print('STOP: signing material already exists. Preserve it; do not generate a replacement.')
        return 1
    for path in [keystore, properties]:
        ignored = subprocess.run(['git', 'check-ignore', '--quiet', str(path)], cwd=ROOT)
        tracked = subprocess.run(['git', 'ls-files', '--error-unmatch', str(path)], cwd=ROOT, capture_output=True)
        if ignored.returncode != 0 or tracked.returncode == 0:
            print('STOP: signing paths must be ignored and untracked first.')
            return 1
    java = Path(os.environ.get('JAVA_HOME', 'C:/Program Files/Android/Android Studio/jbr'))
    keytool = shutil.which('keytool') or str(java / 'bin' / ('keytool.exe' if os.name == 'nt' else 'keytool'))
    print('Create the CampusGuide release identity. Keep its password in a password manager.')
    print('Do not enter the password in chat, a command argument or a tracked file.')
    password = getpass.getpass('New signing password (at least 12 characters; hidden): ')
    repeated = getpass.getpass('Repeat signing password (hidden): ')
    # Safe Java-properties literal: avoid escape/comment/encoding ambiguity.
    if len(password) < 12 or password != repeated or any(ord(c) < 33 or ord(c) > 126 or c in '\\:=#!' for c in password):
        print('STOP: passwords must match, use 12+ printable ASCII characters, and exclude spaces, backslash, colon, equals, # and !.')
        return 1
    environment = os.environ.copy()
    environment['CAMPUSGUIDE_SIGNING_PASSWORD'] = password
    keystore.parent.mkdir(parents=True, exist_ok=True)
    result = subprocess.run([
        keytool, '-genkeypair', '-noprompt', '-storetype', 'JKS', '-keystore', str(keystore),
        '-alias', 'campusguide-release', '-keyalg', 'RSA', '-keysize', '3072',
        '-validity', '10000', '-dname', 'CN=CampusGuide Android Release',
        '-storepass:env', 'CAMPUSGUIDE_SIGNING_PASSWORD',
        '-keypass:env', 'CAMPUSGUIDE_SIGNING_PASSWORD',
    ], env=environment, capture_output=True)
    environment.pop('CAMPUSGUIDE_SIGNING_PASSWORD', None)
    if result.returncode != 0:
        print('FAIL: keytool could not create the release identity. No tool output was logged.')
        return 1
    # Exclusive creation: another process must not cause credentials to overwrite
    # an existing file after the preflight. Keep any partial key for recovery.
    with properties.open('x', encoding='ascii') as stream:
        stream.write('storeFile=../.secrets/signing/campusguide-release.jks\n')
        stream.write('keyAlias=campusguide-release\n')
        stream.write('storePassword=' + password + '\nkeyPassword=' + password + '\n')
    print('PASS: ignored release signing created. Back up .secrets/signing/ and android/key.properties securely.')
    print('Then run: python scripts/build_flutter_release.py')
    return 0


if __name__ == '__main__':
    try:
        raise SystemExit(main())
    except (EOFError, KeyboardInterrupt):
        print('\nCancelled. No signing passwords were logged.')
        raise SystemExit(1)
