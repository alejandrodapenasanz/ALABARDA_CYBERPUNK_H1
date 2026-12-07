"""D-051 · Looping GIFs of assets/attrezzo/screen_displays -> Godot sprite sheets.

Godot does not import GIF. Each GIF becomes one PNG grid plus per-frame durations in
resources/local_experiments/screen_displays/screen_displays.json. Frames are fitted into
MAX_SIDE px; very long loops keep every Nth frame (durations summed) so a sheet stays <= 4096 px.
Originals untouched. Usage: python tools/art/prepare_screen_displays.py [--root <project>]
"""
import argparse
import hashlib
import json
import math
from pathlib import Path

from PIL import Image, ImageSequence

MAX_SIDE = 256
LONG_LOOP_SIDE = 192   # loops with more than 64 frames: smaller frames keep VRAM reasonable
MAX_FRAMES = 128       # longer loops keep every Nth frame (durations summed)
MAX_SHEET = 4096


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', default=str(Path(__file__).resolve().parents[2]))
    root = Path(parser.parse_args().root)
    source = root / 'assets/attrezzo/screen_displays'
    out = root / 'resources/local_experiments/screen_displays'
    out.mkdir(parents=True, exist_ok=True)
    manifest = {'tool': 'tools/art/prepare_screen_displays.py', 'decision': 'D-051', 'sheets': {}}
    for gif in sorted(source.glob('*.gif')):
        image = Image.open(gif)
        frames = [(f.convert('RGB'), f.info.get('duration', 100) or 100) for f in ImageSequence.Iterator(image)]
        scale = (MAX_SIDE if len(frames) <= 64 else LONG_LOOP_SIDE) / max(image.size)
        size = (max(1, round(image.size[0] * scale)), max(1, round(image.size[1] * scale)))
        step = math.ceil(len(frames) / MAX_FRAMES)
        while True:
            count = math.ceil(len(frames) / step)
            columns = math.ceil(math.sqrt(count))
            rows = math.ceil(count / columns)
            if columns * size[0] <= MAX_SHEET and rows * size[1] <= MAX_SHEET:
                break
            step += 1
        kept, durations = [], []
        for i in range(0, len(frames), step):
            kept.append(frames[i][0])
            durations.append(sum(d for _, d in frames[i:i + step]) / 1000.0)
        sheet = Image.new('RGB', (columns * size[0], rows * size[1]))
        for i, frame in enumerate(kept):
            sheet.paste(frame.resize(size, Image.Resampling.LANCZOS), ((i % columns) * size[0], (i // columns) * size[1]))
        target = out / (gif.stem + '.png')
        sheet.save(target, optimize=True)
        manifest['sheets'][gif.stem] = {
            'sheet': target.name, 'columns': columns, 'rows': rows, 'frames': len(kept),
            'frame_size': list(size), 'durations_s': [round(d, 4) for d in durations],
            'loop_s': round(sum(durations), 4), 'frame_step': step,
            'source': str(gif.relative_to(root)).replace('\\', '/'),
            'source_sha256': hashlib.sha256(gif.read_bytes()).hexdigest(),
            'output_sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
        }
    (out / 'screen_displays.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    for name, info in manifest['sheets'].items():
        print(name, info['frames'], 'frames', info['columns'], 'x', info['rows'], info['frame_size'], 'loop', info['loop_s'])


if __name__ == '__main__':
    main()
