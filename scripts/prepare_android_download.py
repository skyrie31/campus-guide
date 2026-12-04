"""Verify a real local APK; write metadata only to ignored tmp/release.
No build, signing, credential handling, network request or publication occurs.
"""
import hashlib
import datetime
import json
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
apk = ROOT / 'build/app/outputs/flutter-apk/app-release.apk'
properties = (ROOT / 'android/local.properties').read_text(encoding='utf-8')
sdk_line = re.search(r'^sdk.dir=(.+)$', properties, re.M)
sdk = Path(os.environ.get('ANDROID_HOME') or sdk_line[1].replace('\\\\', '\\').replace('\\:', ':'))
tools = sorted((sdk / 'build-tools').iterdir(), key=lambda p: [int(x) for x in re.findall(r'\d+', p.name)])[-1]
badging = subprocess.run([str(tools / 'aapt.exe'), 'dump', 'badging', str(apk)], capture_output=True, text=True, check=True).stdout
version = re.search(r"versionName='([^']+)'", badging)[1]
code = re.search(r"versionCode='(\d+)'", badging)[1]
minimum = int(re.search(r"sdkVersion:'(\d+)'", badging)[1])
expected = re.search(r'^version:\s*(\S+)', (ROOT / 'pubspec.yaml').read_text(), re.M)[1]
assert f'{version}+{code}' == expected, 'APK does not match pubspec version'
java = Path(os.environ.get('JAVA_HOME', 'C:/Program Files/Android/Android Studio/jbr')) / 'bin/java.exe'
signature = subprocess.run([str(java), '-jar', str(tools / 'lib/apksigner.jar'), 'verify', '--print-certs', str(apk)], capture_output=True, text=True, check=True).stdout
assert 'Android Debug' in signature, 'Update the signing review before distributing a different signer'
build_date = datetime.datetime.fromtimestamp(apk.stat().st_mtime, datetime.timezone(datetime.timedelta(hours=8))).date().isoformat()
manifest = {'version': expected, 'bytes': apk.stat().st_size, 'sha256': hashlib.sha256(apk.read_bytes()).hexdigest(), 'builtOn': build_date, 'minSdk': minimum, 'signing': 'debug-signed local evaluation candidate', 'signatureVerified': True, 'published': False}
out = ROOT / 'tmp/release/android.json'
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(manifest, indent=2)+'\n', encoding='utf-8')
print(json.dumps(manifest))
