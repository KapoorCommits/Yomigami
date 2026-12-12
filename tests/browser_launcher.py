import pathlib,tempfile,subprocess,shutil,os
src=pathlib.Path(__file__).resolve().parents[1]/'launcher/launch.sh'
for status in [0,17]:
 with tempfile.TemporaryDirectory() as d:
  p=pathlib.Path(d);(p/'runtime').mkdir();(p/'browser').mkdir();(p/'data').mkdir()
  s=src.read_text().replace('LOCK=/var/tmp/yomigami.lock','LOCK="$ROOT/test-lock"');(p/'launch.sh').write_text(s)
  address='https://example.com/?q=$(touch /tmp/yomigami-should-not-exist)&test=literal'
  (p/'runtime/yomigami-runtime.sh').write_text('''#!/bin/sh
if [ ! -f "$YOMIGAMI_HOME/first" ]; then
 touch "$YOMIGAMI_HOME/first"
 printf '%s\\n' 'https://example.com/?q=$(touch /tmp/yomigami-should-not-exist)&test=literal' > "$YOMIGAMI_HOME/browser-request"
else
 touch "$YOMIGAMI_HOME/returned"
fi
''');(p/'runtime/yomigami-runtime.sh').chmod(0o755)
  (p/'browser/run.sh').write_text('#!/bin/sh\nprintf "%s" "$1" > "$YOMIGAMI_HOME/received"\nexit '+str(status)+'\n')
  subprocess.run(['sh',str(p/'launch.sh')],check=True,timeout=10)
  assert (p/'data/returned').exists()
  assert (p/'data/received').read_text()==address
  assert not (p/'data/browser-request').exists()
  assert not (p/'test-lock').exists()
  assert not pathlib.Path('/tmp/yomigami-should-not-exist').exists()
  print('PASS return-to-library, request consumption, literal argv, lock cleanup; browser exit',status)
