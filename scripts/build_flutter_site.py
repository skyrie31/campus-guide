"""Build a validated independent Flutter site. Never deploy or publish.

Output: build/flutter-site/.vercel/output (Vercel Build Output API v3).
Flutter SDK runs locally, never implicitly on Vercel. All output stays ignored.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

from flutter_release import ROOT, configuration, hosted_check, source_hashes

SITE = ROOT / 'build/flutter-site'


def site_sources():
    hashes = source_hashes()
    for folder in ['web', 'deployment/flutter']:
        for path in sorted((ROOT / folder).rglob('*')):
            if path.is_file():
                hashes[path.relative_to(ROOT).as_posix()] = hashlib.sha256(path.read_bytes()).hexdigest()
    return hashes


def verify_site():
    receipt = json.loads((ROOT / 'tmp/deployment/flutter-site.json').read_text(encoding='utf-8'))
    if receipt.get('result') != 'PASS' or receipt.get('sourceHashes') != site_sources():
        raise ValueError('Static deployment source is stale; rebuild before deployment.')
    output = SITE / '.vercel/output'
    current = {path.relative_to(output).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
               for path in output.rglob('*') if path.is_file()}
    if current != receipt.get('outputHashes'):
        raise ValueError('Static deployment bytes differ from the verified package.')
    return receipt


def package_web(compiled, site=SITE):
    output = site / '.vercel/output'
    if output.exists():
        # Only discard generated output under the explicitly resolved site.
        if not output.resolve().is_relative_to((ROOT / 'build').resolve()):
            raise ValueError('Refusing to replace output outside build/.')
        shutil.rmtree(output)
    static = output / 'static'
    app = static / 'app'
    shutil.copytree(compiled, app, ignore=shutil.ignore_patterns('*.map'))
    index = app / 'index.html'
    html = index.read_text(encoding='utf-8')
    if '<base href="/app/">' not in html:
        raise ValueError('Flutter must be compiled with --base-href=/app/.')
    bootstrap = '<script src="flutter_bootstrap.js" async></script>'
    if bootstrap not in html:
        raise ValueError('Unexpected Flutter bootstrap entry; review before packaging.')
    index.write_text(html.replace(bootstrap, '<script src="/enter-frame.js"></script>', 1), encoding='utf-8')
    template = ROOT / 'deployment/flutter'
    for name in ['index.html', 'phone.css', 'phone.js', 'enter-frame.js']:
        shutil.copyfile(template / name, static / name)
    shutil.copyfile(template / 'vercel-output.json', output / 'config.json')
    # Prevent the installed web app from bypassing its responsive presentation.
    manifest_path = app / 'manifest.json'
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    manifest['start_url'] = '/'
    manifest['scope'] = '/'
    manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config-file', type=Path)
    parser.add_argument('--verify-only', action='store_true')
    args = parser.parse_args()
    try:
        if args.verify_only:
            verify_site()
            print('PASS: current source and all independent Flutter deployment bytes match the verified package.')
            return 0
        values = configuration(args.config_file)
        snapshot = ROOT / 'tmp/deployment/flutter-public-defines.json'
        snapshot.parent.mkdir(parents=True, exist_ok=True)
        receipt_path = snapshot.parent / 'flutter-site.json'
        receipt_path.write_text('{"result":"NOT VERIFIED","published":false}\n', encoding='utf-8')
        snapshot.write_text(json.dumps(values), encoding='utf-8')
        before = site_sources()
        subprocess.run([shutil.which('dart') or 'dart', 'scripts/validate_flutter_configuration.dart', str(snapshot), '--production'], cwd=ROOT, check=True)
        checks = hosted_check(values)
        subprocess.run([shutil.which('flutter') or 'flutter', 'build', 'web', '--release', '--base-href=/app/', f'--dart-define-from-file={snapshot}'], cwd=ROOT, check=True)
        compiled = ROOT / 'build/web'
        javascript = (compiled / 'main.dart.js').read_bytes()
        if not all(value.encode() in javascript for value in values.values()):
            raise ValueError('Compiled web app lacks the reviewed public configuration.')
        output = package_web(compiled)
        if site_sources() != before:
            raise ValueError('Flutter site sources changed during compilation; rebuild before deployment.')
        files = list((output / 'static').rglob('*'))
        if any(path.is_file() and (path.name.startswith('.env') or path.suffix in {'.jks', '.keystore', '.pem', '.key', '.map'}) for path in files):
            raise ValueError('Private configuration or source maps found in static output.')
        receipt = {'result': 'PASS', 'configurationVerified': True, 'hostedChecks': checks,
                   'mainDartSha256': hashlib.sha256(javascript).hexdigest(),
                   'published': False, 'callbackPath': '/app/?campusguide_auth=callback',
                   'sourceHashes': before,
                   'outputHashes': {path.relative_to(output).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
                                    for path in output.rglob('*') if path.is_file()}}
        receipt_path.write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8')
        print('PASS: validated independent Flutter site prepared at build/flutter-site/.vercel/output; not deployed.')
        return 0
    except Exception as error:
        print(f'FAIL: Flutter site preparation stopped ({type(error).__name__}). Nothing deployed.')
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
