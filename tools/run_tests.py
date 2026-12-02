"""Game test runner: import, unit and integration suites (tests/unit, tests/integration) and an F5 smoke run.

Usage (PowerShell or bash, cwd = repository root of the candidate commit):
  python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <new empty dir>

Every step keeps stdout/stderr/json in --output. A suite only passes if exit 0, no engine errors in the log
and the JUnit test count equals the number of `func test_` declared in its folder (catches suites that
failed to load). Suites use fixed 60 Hz frames to match their manual step(1/60) simulation: move_and_slide
uses the process-frame delta when tests call it outside a physics callback. Does not grant VALIDATED or
APPROVED. The historical H1/H03/H04 regression was retired by
D-040 (still available in Git history at main 2cf0829).
"""
import argparse
from datetime import datetime, timezone, timedelta
import json
from pathlib import Path
import platform
import re
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SUITES = [('unit', 'tests/unit'), ('integration', 'tests/integration')]
ERROR = re.compile(r'(?m)(?:SCRIPT ERROR:|SHADER ERROR:|^ERROR:|Parse Error|Failed to load)')


def execute(out, label, argv, timeout=180):
    start = datetime.now(timezone(timedelta(hours=1))).isoformat()
    try:
        proc = subprocess.run(argv, cwd=ROOT, capture_output=True, timeout=timeout)
        code, stdout, stderr = proc.returncode, proc.stdout, proc.stderr
    except subprocess.TimeoutExpired as exc:
        code, stdout, stderr = 124, exc.stdout or b'', exc.stderr or b''
    except OSError as exc:
        code, stdout, stderr = 127, b'', str(exc).encode()
    (out / f'{label}.stdout.log').write_bytes(stdout)
    (out / f'{label}.stderr.log').write_bytes(stderr)
    log = (stdout + stderr).decode('utf-8', errors='replace')
    record = dict(label=label, date=start, cwd=str(ROOT), argv=argv,
                  powershell='& ' + ' '.join("'" + str(v).replace("'", "''") + "'" for v in argv),
                  exit_code=code, os=platform.platform(), engine_errors=ERROR.findall(log),
                  status='PASS' if code == 0 and not ERROR.search(log) else 'FAIL')
    (out / f'{label}.json').write_text(json.dumps(record, indent=2), encoding='utf-8')
    print(f'{label}: {record["status"]} exit={code}', flush=True)
    return record, log


def xml_results(folder):
    paths = list(folder.rglob('results.xml'))
    if len(paths) != 1:
        return None
    root = ET.parse(paths[0]).getroot()
    cases = list(root.iter('testcase'))
    return dict(tests=len(cases), failures=sum(c.find('failure') is not None for c in cases),
                errors=sum(c.find('error') is not None for c in cases),
                skipped=sum(c.find('skipped') is not None for c in cases),
                names=[c.attrib.get('name') for c in cases])


def declared_tests(folder):
    return sum(len(re.findall(r'(?m)^func test_\w+\(', p.read_text(encoding='utf-8')))
               for p in (ROOT / folder).glob('*_test.gd'))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--godot', required=True)
    parser.add_argument('--output', required=True)
    args = parser.parse_args()
    out = Path(args.output).resolve()
    out.mkdir(parents=True, exist_ok=False)
    (out / '.gdignore').touch()
    godot = str(Path(args.godot).resolve())
    results = []

    version, _ = execute(out, 'version', [godot, '--version'])
    results.append(version)
    imported, _ = execute(out, 'import', [godot, '--headless', '--path', str(ROOT), '--editor', '--import', '--quit'], 300)
    results.append(imported)
    if imported['status'] == 'PASS':
        for label, folder in SUITES:
            reports = out / (label + '_reports')
            record, _ = execute(out, label, [godot, '--headless', '--path', str(ROOT), '--fixed-fps', '60', '-s',
                                             'res://addons/gdUnit4/bin/GdUnitCmdTool.gd', '-a', 'res://' + folder,
                                             '--ignoreHeadlessMode', '-rd', str(reports)], 600)
            counts = xml_results(reports)
            expected = declared_tests(folder)
            record['junit'] = counts
            record['declared_tests'] = expected
            if not counts or counts['tests'] != expected or counts['failures'] or counts['errors'] or counts['skipped']:
                record['status'] = 'FAIL'
            (out / f'{label}.json').write_text(json.dumps(record, indent=2), encoding='utf-8')
            results.append(record)
        smoke, _ = execute(out, 'game_smoke', [godot, '--headless', '--path', str(ROOT), '--fixed-fps', '60',
                                                    '--quit-after', '600'], 180)
        smoke['meaning'] = 'Default game scene loads and runs 600 frames headless without script/engine errors; not a gameplay check'
        (out / 'game_smoke.json').write_text(json.dumps(smoke, indent=2), encoding='utf-8')
        results.append(smoke)
    status = 'PASS' if all(r['status'] == 'PASS' for r in results) else 'FAIL'
    summary = {'status': status, 'results': results,
               'limitations': ['Headless: no visual, feel or mouse-capture verification', 'Manual cases M-* are separate',
                               'PASS here is technical evidence for VALIDATED, never APPROVED']}
    (out / 'summary.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print(status, out / 'summary.json')
    return 0 if status == 'PASS' else 1


if __name__ == '__main__':
    raise SystemExit(main())
