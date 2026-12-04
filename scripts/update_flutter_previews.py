"""Copy manually reviewed real Flutter captures; never generate a mockup."""
import datetime
import hashlib
import json
from pathlib import Path
import re
import shutil

root=Path(__file__).resolve().parents[1]
source=root/'tmp/web-expansion/flutter-final-ui'
receipt=json.loads((source/'result.json').read_text(encoding='utf-8'))
assert receipt['result']=='PASS' and receipt['hosted_requests']==0 and receipt['page_errors']==0
version=re.search(r'^version:\s*(\S+)',(root/'pubspec.yaml').read_text(),re.M)[1]
files={}
for name in ['home','campus','procedures','faq','favorites','notes']:
    file=source/f'{name}.png'
    assert file.read_bytes().startswith(b'\x89PNG\r\n\x1a\n')
    shutil.copyfile(file,root/f'next-app/public/previews/flutter-{name}.png')
    files[name]={'sha256':hashlib.sha256(file.read_bytes()).hexdigest()}
date=datetime.datetime.fromtimestamp((source/'result.json').stat().st_mtime,datetime.timezone(datetime.timedelta(hours=8))).date().isoformat()
metadata={'applicationVersion':version,'capturedOn':date,'source':'Actual Flutter web release at 390x844; isolated synthetic fixtures, not native Android runtime evidence','files':files}
(root/'next-app/src/data/flutter-previews.json').write_text(json.dumps(metadata,indent=2)+'\n',encoding='utf-8')
for file in ['directions.png','directions-fullscreen.png']:
    shutil.copyfile(source/file,root/'docs/verification/web-expansion'/f'flutter-{file[:-4]}-390.png')
shutil.copyfile(source/'result.json',root/'docs/verification/web-expansion/flutter-rendered.json')
print('Updated six genuine Flutter previews and provenance/checksums from the successful isolated review.')
