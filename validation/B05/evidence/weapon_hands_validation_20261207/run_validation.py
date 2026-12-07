"""D-049: canonical test commands with an isolated smoke save, then real-window probes."""
from pathlib import Path
import hashlib
import json
import os
import subprocess
import sys
from uuid import uuid4

ROOT = Path(os.environ.get('ALABARDA_CANDIDATE_ROOT', 'C:/dev/ALABARDA_ARMS_C049'))
OUT = Path(sys.argv[1])
GODOT = 'C:/Users/aleja/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe'
sys.path.insert(0, str(ROOT / 'tools'))
from run_tests import execute, xml_results, declared_tests


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.exists() else None


OUT.mkdir(parents=True, exist_ok=False)
os.chdir(ROOT)
saves = Path(os.environ['APPDATA']) / 'Godot/app_userdata/ALABARDA -- Cyberpunk/saves'
real_save = saves / 'progress.json'
audit = {'commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip(),
         'cwd': str(ROOT), 'git_status_before': subprocess.check_output(['git','status','--short'],text=True),
         'real_save_sha256_before': sha(real_save)}
results = []
for label, args in [('version', ['--version']), ('import', ['--headless','--path',str(ROOT),'--editor','--import','--quit'])]:
    record, _ = execute(OUT, label, [GODOT] + args, 300)
    results.append(record)
if results[-1]['status'] == 'PASS':
    for label, folder in [('unit','tests/unit'), ('integration','tests/integration')]:
        reports = OUT / (label + '_reports')
        record, _ = execute(OUT, label, [GODOT,'--headless','--path',str(ROOT),'--fixed-fps','60','-s',
            'res://addons/gdUnit4/bin/GdUnitCmdTool.gd','-a','res://' + folder,'--ignoreHeadlessMode','-rd',str(reports)], 600)
        counts = xml_results(reports)
        expected = declared_tests(folder)
        record.update(junit=counts, declared_tests=expected)
        if not counts or counts['tests'] != expected or counts['failures'] or counts['errors'] or counts['skipped']:
            record['status'] = 'FAIL'
        (OUT / (label + '.json')).write_text(json.dumps(record,indent=2)+'\n')
        results.append(record)
    slot = '_codex_d049_smoke_' + uuid4().hex
    record, _ = execute(OUT, 'game_smoke', [GODOT,'--headless','--path',str(ROOT),'--fixed-fps','60',
        '--quit-after','600','--','--save-slot=' + slot], 180)
    record['save_slot'] = slot
    results.append(record)
    # Delete only this run's unique smoke fixture, never the real progress or another save.
    for suffix in ['.json','.json.tmp','.json.bak']:
        fixture = saves / (slot + suffix)
        if fixture.exists() and fixture.resolve().parent == saves.resolve():
            fixture.unlink()
    for label, script in [('revolver_graphics','revolver_probe'), ('hands_graphics','weapon_hands_probe')]:
        record, _ = execute(OUT, label, [GODOT,'--path',str(ROOT),'--resolution','1280x720','--fixed-fps','60',
            '-s','res://tools/art/' + script + '.gd','--','--output=' + str(OUT / label)], 120)
        results.append(record)
    record, _ = execute(OUT, 'static', ['C:/dev/tools/alabarda-pipeline-v21-venv/Scripts/python.exe','-X','utf8',
        'tools/pipeline/check_godot_static.py','--json',str(OUT / 'static_report.json')], 180)
    results.append(record)
audit['git_status_after'] = subprocess.check_output(['git','status','--short'],text=True)
audit['real_save_sha256_after'] = sha(real_save)
audit['real_save_unchanged'] = audit['real_save_sha256_before'] == audit['real_save_sha256_after']
(OUT / 'candidate_audit.json').write_text(json.dumps(audit,indent=2)+'\n')
status = 'PASS' if audit['real_save_unchanged'] and all(r['status']=='PASS' for r in results) else 'FAIL'
(OUT / 'summary.json').write_text(json.dumps({'status':status,'results':results,'audit':audit},indent=2)+'\n')
print('D049',status,OUT,flush=True)
raise SystemExit(0 if status == 'PASS' else 1)
