"""Shared local release checks. Never log credentials or publish an artifact."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
APK = ROOT / 'build/app/outputs/flutter-apk/app-release.apk'
MANIFEST = ROOT / 'tmp/release/android.json'


def public_defaults():
    source = (ROOT / 'lib/services/public_client_configuration.dart').read_text()
    return {
        'SUPABASE_URL': re.search(r"static const url =\s*'([^']+)'", source)[1],
        'SUPABASE_PUBLISHABLE_KEY': re.search(r"static const publishableKey =\s*'([^']+)'", source)[1],
    }


def configuration(path=None):
    values = json.loads(Path(path).read_text(encoding='utf-8-sig')) if path else public_defaults()
    if not isinstance(values, dict) or set(values) != {'SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY'}:
        raise ValueError('Expected only the two public client configuration fields.')
    if not all(isinstance(value, str) for value in values.values()):
        raise ValueError('Public client configuration fields must be strings.')
    if not re.fullmatch(r'https://[a-z0-9]+\.supabase\.co', values['SUPABASE_URL']):
        raise ValueError('Release requires the hosted CampusGuide HTTPS project URL.')
    if not re.fullmatch(r'sb_publishable_[A-Za-z0-9_-]{20,}', values['SUPABASE_PUBLISHABLE_KEY']):
        raise ValueError('Release accepts only the public publishable key; secrets are forbidden.')
    if values != public_defaults():
        raise ValueError('Release overrides must match the approved bundled CampusGuide project.')
    return values


def source_hashes():
    paths = [ROOT / value for value in ['pubspec.yaml', 'pubspec.lock',
             'android/app/build.gradle.kts', 'android/build.gradle.kts',
             'android/settings.gradle.kts', 'next-app/src/data/catalog.json']]
    for folder in ['lib', 'assets', 'shared', 'android/app/src', 'android/gradle']:
        paths.extend(path for path in (ROOT / folder).rglob('*') if path.is_file())
    paths = [path for path in paths if 'docs' not in path.relative_to(ROOT).parts]
    return {path.relative_to(ROOT).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
            for path in sorted(set(paths))}


def hosted_check(values):
    headers = {'apikey': values['SUPABASE_PUBLISHABLE_KEY']}
    def get(path):
        request = urllib.request.Request(values['SUPABASE_URL'] + path, headers=headers)
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.load(response)
    settings = get('/auth/v1/settings')
    if settings.get('disable_signup') or not settings.get('external', {}).get('email'):
        raise ValueError('Hosted email registration is unavailable; configuration was not changed.')
    if settings.get('mailer_autoconfirm') is not False:
        raise ValueError('Hosted email confirmation must remain enabled.')
    rows = get('/rest/v1/campus_content?select=id,kind,title,category,body,details,location_id&order=id.asc')
    original = json.loads((ROOT / 'next-app/src/data/catalog.json').read_text(encoding='utf-8'))
    original = [{**row, 'location_id': row.get('location_id')} for row in original]
    if sorted(rows, key=lambda row: row['id']) != sorted(original, key=lambda row: row['id']):
        raise ValueError('Hosted original catalog differs from the reviewed 25-record source.')
    return {'authSettingsVerified': True, 'emailConfirmationRequired': True, 'catalogRecords': len(rows)}


def android_tools():
    properties = (ROOT / 'android/local.properties').read_text(encoding='utf-8')
    sdk_line = re.search(r'^sdk.dir=(.+)$', properties, re.M)
    sdk = Path(os.environ.get('ANDROID_HOME') or sdk_line[1].replace('\\\\', '\\').replace('\\:', ':'))
    return sorted((sdk / 'build-tools').iterdir(),
                  key=lambda path: [int(x) for x in re.findall(r'\d+', path.name)])[-1]


def verify_apk(values, allow_debug=False):
    tools = android_tools()
    suffix = '.exe' if os.name == 'nt' else ''
    badging = subprocess.run([str(tools / ('aapt' + suffix)), 'dump', 'badging', str(APK)],
                             capture_output=True, text=True, check=True).stdout
    version = re.search(r"versionName='([^']+)'", badging)[1]
    code = re.search(r"versionCode='(\d+)'", badging)[1]
    expected = re.search(r'^version:\s*(\S+)', (ROOT / 'pubspec.yaml').read_text(), re.M)[1]
    if f'{version}+{code}' != expected:
        raise ValueError('APK version does not match pubspec.yaml.')
    if "uses-permission: name='android.permission.INTERNET'" not in badging:
        raise ValueError('Release APK is missing INTERNET permission.')
    java = Path(os.environ.get('JAVA_HOME', 'C:/Program Files/Android/Android Studio/jbr')) / ('bin/java' + suffix)
    signature = subprocess.run([str(java), '-jar', str(tools / 'lib/apksigner.jar'),
                                'verify', '--verbose', '--print-certs', str(APK)],
                               capture_output=True, text=True, check=True).stdout
    debug_signed = 'Android Debug' in signature
    if debug_signed and not allow_debug:
        raise ValueError('Debug signature is forbidden for production distribution.')
    with zipfile.ZipFile(APK) as archive:
        libraries = [name for name in archive.namelist() if name.endswith('/libapp.so')]
        if not libraries:
            raise ValueError('No compiled Flutter application found in the APK.')
        for name in libraries:
            data = archive.read(name)
            if not all(value.encode() in data for value in values.values()):
                raise ValueError('Compiled APK does not contain the approved public client configuration.')
        if any('.env' in name or name.endswith(('.jks', '.keystore', 'key.properties'))
               for name in archive.namelist()):
            raise ValueError('A local environment or signing file was bundled into the APK.')
    return {'version': expected, 'minSdk': int(re.search(r"sdkVersion:'(\d+)'", badging)[1]),
            'signing': 'Debug-signed local evaluation build' if debug_signed else 'Release-signed build',
            'productionSigned': not debug_signed, 'signatureVerified': True,
            'configurationVerified': True, 'verifiedAbis': [name.split('/')[1] for name in libraries]}
