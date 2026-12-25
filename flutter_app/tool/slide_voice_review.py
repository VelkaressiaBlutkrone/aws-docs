"""Check local Sound takes, measure pauses, export MP3 and stage a loopback build.

From flutter_app, use the script export test first. A take never promotes itself.
Source recordings and the exact submitted cue plan stay in ignored audio/masters.
"""
import argparse
import csv
import hashlib
import json
import re
import shutil
import subprocess
import wave
from pathlib import Path

APP = Path(__file__).resolve().parents[1]
BUILD = APP / 'build'
REVIEW = BUILD / 'p3-review'
AUDIO = APP.parent / 'docs/audits/2026-12-24-slide-p2/audio'
PILOT = 'mla-t1-1'
# 청취 후 선택한 교정 테이크. 0은 전체 교체, 그 외에는 양쪽에
# 무음이 겹치는 시점까지 앞부분만 교체한다. 원본은 그대로 둔다.
REPAIRS = {
    'mla-t3-2': 18100,
    'clf-t2-3': 0,
    # (첫 단계, 마지막 단계). 원본과 교정본 사이에 공통으로 쉰 구간에서만 자른다.
    'dva-t1-2': (3, 6),
    'dva-t2-1': (3, 9),
    'dva-t2-2': (1, 3),
    'mla-t4-2': (6, 12),
    'saa-t3-7': (4, 12),
    'saa-t3-8': (4, 5),
    # 두 문단만 다시 읽은 테이크에서 첫 문단을 사용한다.
    'soa-t5-2': (3, 3, 3),
}


def load(file):
    return json.loads(file.read_text(encoding='utf-8'))


def write(file, value):
    raw = (json.dumps(value, indent=2, ensure_ascii=False) + '\n').encode('utf-8')
    if not file.exists() or file.read_bytes() != raw:
        temp = file.with_suffix('.tmp')
        temp.write_bytes(raw)
        temp.replace(file)


def sha(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()


def command(*args):
    return subprocess.run(args, check=True, capture_output=True, encoding='utf-8',
                          errors='replace')


def probe(file):
    result = command('ffprobe', '-v', 'error', '-show_entries', 'format=duration',
                     '-of', 'default=nk=1:nw=1', str(file))
    return round(float(result.stdout) * 1000)


def gaps(file, db, seconds):
    result = command('ffmpeg', '-hide_banner', '-nostats', '-i', str(file),
                     '-af', f'silencedetect=n={db}dB:d={seconds},volumedetect',
                     '-f', 'null', '-').stderr
    silences = []
    start = None
    for key, at in re.findall(r'silence_(start|end): ([0-9.]+)', result):
        ms = round(float(at) * 1000)
        if key == 'start':
            start = ms
        elif start is not None:
            silences.append((start, ms))
            start = None
    level = re.search(r'mean_volume: (-?[\d.]+) dB', result)
    peak = re.search(r'max_volume: (-?[\d.]+) dB', result)
    if not level or not peak:
        raise ValueError('No measured sound')
    return silences, float(level[1]), float(peak[1])


def measure(file, plan, duration):
    # Timestamp each slide just before the next onset, inside a measured gap.
    # Never substitute scheduled offsets when a boundary cannot be located.
    primary, level, peak = gaps(file, -38, 0.16)
    fallback = None
    flags = []
    if not -40 < level < -8:
        raise ValueError(f'Unexpected loudness {level}')
    if peak >= -0.1:
        flags.append('peak')
    starts, widths, offsets = [0], [], []
    for i, row in enumerate(plan[1:], 2):
        target = round(row['start'] * 1000)

        def nearby(items, limit):
            return [(a, b) for a, b in items if a > starts[-1] + 600
                    and abs(b - target) <= limit and b < duration - 500]

        choices = nearby(primary, 1050)
        # 이 녹음에서 세 번째 설명은 20.56초에 시작한다. 긴 쉼의
        # 앞부분에 있는 짧은 호흡을 다음 설명으로 오인하지 않는다.
        if file.stem == 'clf-t3-5' and i == 3:
            choices = [(a, b) for a, b in primary if 20450 <= b <= 20700]
        if not choices:
            if fallback is None:
                fallback = gaps(file, -32, 0.09)[0]
            choices = nearby(fallback, 1700)
            flags.append(f'gap-{i}')
        if not choices:
            raise ValueError(f'No measurable cue near step {i}')
        a, b = min(choices, key=lambda g: abs(g[1] - target - 130)
                   - 0.45 * min(800, g[1] - g[0]))
        if b - a < 260 or abs(b - target) > 750:
            flags.append(f'check-{i}')
        widths.append(b - a)
        offsets.append(b - target)
        starts.append(b - min(180, (b - a) // 2))
    for i, (a, b) in enumerate(zip(starts, starts[1:] + [duration]), 1):
        quiet = sum(max(0, min(y, b) - max(x, a)) for x, y in primary)
        if b-a-quiet < 400:
            raise ValueError(f'No speech detected at step {i}')
        if quiet > 0.75 * (b - a):
            flags.append(f'quiet-{i}')
    if any(y - x > 3100 for x, y in primary):
        flags.append('long-pause')
    if not primary or duration - primary[-1][1] > 100:
        flags.append('tail')
    return starts, {'rmsDb': level, 'peakDb': peak, 'gapMs': widths,
                    'onsetOffsetMs': offsets, 'checks': flags}


def merge_range(task, old_path, new_path, plan, first, last, clip_start=None):
    def boundary(index):
        target = round(plan[index]['start'] * 1000)
        intervals = [(max(a, x), min(b, y)) for a,b in old_gaps for x,y in new_gaps
                     if min(b,y)-max(a,x) >= 120 and abs(min(b,y)-target) < 850]
        if not intervals:
            raise ValueError(f'No common pause before step {index+1}')
        a,b = min(intervals, key=lambda pair: abs(pair[1]-target))
        return (a+b)*rate//2000

    old_gaps = gaps(old_path, -36, 0.14)[0]
    # 부분 녹음에는 첫 문장 앞에 0.5초의 여백을 요청했다.
    shift = round((plan[clip_start-1]['start'] - .5) * 1000) if clip_start else 0
    new_gaps = [(a + shift, b + shift) for a, b in gaps(new_path, -36, 0.14)[0]]
    dest = REVIEW / (task + '-reviewed.wav')
    with wave.open(str(old_path)) as old, wave.open(str(new_path)) as new:
        if new.getparams()[:3] != old.getparams()[:3] or (
                not clip_start and new.getnframes() != old.getnframes()):
            raise ValueError('Recording format or length changed')
        rate = old.getframerate()
        begin = 0 if first == 1 else boundary(first-1)
        end = old.getnframes() if last == len(plan) else boundary(last)
        offset = shift * rate // 1000
        if not 0 <= begin - offset < end - offset <= new.getnframes():
            raise ValueError('Replacement outside the recorded interval')
        with wave.open(str(dest), 'wb') as out:
            out.setparams(old.getparams())
            out.writeframes(old.readframes(begin))
            new.setpos(begin - offset)
            out.writeframes(new.readframes(end-begin))
            old.setpos(end)
            out.writeframes(old.readframes(old.getnframes()-end))
    return dest


# 동일한 강사로 녹음한 강의에서 정확히 일치하는 단어를 청취한 뒤 고른다.
# (교체 위치, 원본 강의, 발췌 시작, 발췌 종료) 단위는 ms.
WORDS = {
    'saa-t3-7': [
        (3110, 'scs-t5-1-v2', 4600, 5110),  # 연결
        (3620, 'clf-t3-8', 3780, 4350),  # 하려면
    ],
    'saa-t3-8': [
        (30650, 'saa-t3-8', 30650, 35200),  # 퍼블릭 VIF 질문은 원래 발화를 보존
    ],
    'clf-t2-3': [
        (12415, 'clf-t2-4', 12010, 12980),  # 적용되는
        (13385, 'soa-t3-3', 13430, 14505),  # 사용자와
        (14530, 'clf-t2-3-v2', 94530, 95740),  # 인증 수단을
    ],
    'dva-t1-2': [(4210, 'dea-t3-3', 13798, 14100)],  # 초과
    'dva-t2-2': [(79578, 'aif-t3-2', 12253, 12970)],  # 사용할
    'scs-t3-1': [
        (18660, 'scs-t3-1-v2', 4810, 5850),  # 검사할지
        (19960, 'scs-t3-1-v2', 5790, 8590),  # 조직의 규칙을 관리할지
    ],
    'scs-t5-1': [
        (76024, 'scs-t5-1-v2', 4580, 14270),  # 연결 기준부터 승인 목록까지
    ],
    'scs-t5-3': [
        (61210, 'scs-t5-3-v2', 420, 3890),  # 전용 클라우드 HSM
        (68300, 'scs-t5-3-v2', 7570, 15220),  # 키 저장소 설명
    ],
    'scs-t4-1': [
        (66495, 'scs-t4-1-v2', 495, 3550),  # 격리된 앱
        (71945, 'scs-t4-1-v2', 5950, 6575),  # 로그인
    ],
    'dea-t3-2': [
        (56632, 'aif-t1-3', 81033, 81663),  # 정의를
        (57262, 'saa-t3-3', 32160, 32550),  # 공유
    ],
    'saa-t1-1': [
        (105355, 'scs-t1-3', 14245, 15510),  # 실행 역할을
        (106620, 'scs-t2-1', 28745, 29425),  # 연결해
    ],
}


def shared_phrases():
    # 8단계 첫 문장이 정확히 같은 강의끼리만 발화를 공유한다.
    with Path(__file__).with_name('slide_voice_phrases.csv').open(encoding='utf-8') as f:
        return {r['task']: (int(r['start_ms']), r['source'],
                           int(r['source_start_ms']), int(r['length_ms']))
                for r in csv.DictReader(f)}


PHRASES = shared_phrases()


def edit_words(task, original):
    from array import array
    import math
    import sys

    if sys.byteorder != 'little':
        raise ValueError('Expected little-endian PCM')
    dest = REVIEW / (task + '-edited.wav')
    with wave.open(str(original)) as src:
        fmt = src.getparams()
        if fmt.sampwidth != 2 or fmt.framerate % 1000:
            raise ValueError('Unsupported format')
        pcm = array('h', src.readframes(fmt.nframes))
    hz = fmt.framerate // 1000
    unit = hz * fmt.nchannels
    edits = list(WORDS.get(task, ()))
    if task in PHRASES:
        at, source, start, length = PHRASES[task]
        edits.append((at, source, start, start + length))
    for at, source, start, stop in edits:
        clip, = (AUDIO / 'masters' / source).glob('*.wav')
        with wave.open(str(clip)) as recording:
            if recording.getparams()[:3] != fmt[:3]:
                raise ValueError('Patch and original formats differ')
            recording.setpos(start * hz)
            samples = array('h', recording.readframes((stop-start) * hz))
        pos = at * unit
        if len(samples) != (stop-start)*unit or pos + len(samples) > len(pcm):
            raise ValueError('Word outside take')
        if task in PHRASES and at == PHRASES[task][0]:
            for part in (samples, pcm[pos:pos+len(samples)]):
                if max(map(abs, part[:30*unit] + part[-30*unit:])) > 500:
                    raise ValueError('Phrase must start and end in a pause')
        energy = sum(x*x for x in pcm[pos:pos+len(samples)])
        gain = min(2.0, 31500/max(map(abs, samples)), math.sqrt(energy/sum(x*x for x in samples)))
        # 단어 경계에서 5ms 동안 두 녹음의 비율을 바꿔 튀는 소리를 줄인다.
        for j, x in enumerate(samples):
            weight = min(1, j/(5*unit), (len(samples)-j)/(5*unit))
            pcm[pos+j] = round((1-weight)*pcm[pos+j] + weight*gain*x)
    with wave.open(str(dest), 'wb') as out:
        out.setparams(fmt)
        out.writeframes(pcm.tobytes())
    return dest


def reviewed_source(task, original, plan):
    if task not in REPAIRS:
        return original
    takes = list((AUDIO / 'masters' / (task + '-v2')).glob('*.wav'))
    if len(takes) != 1 or not takes[0].with_suffix('.dat').is_file():
        raise ValueError('Reviewed take missing')
    if not REPAIRS[task]:
        return takes[0]
    cut = REPAIRS[task]
    if isinstance(cut, tuple):
        return merge_range(task, original, takes[0], plan, *cut)
    for file in [takes[0], original]:
        if not any(a+100 < cut < b-100 for a, b in gaps(file, -32, 0.2)[0]):
            raise ValueError('Not a silent splice')
    dest = REVIEW / (task + '-reviewed.wav')
    with wave.open(str(takes[0])) as new, wave.open(str(original)) as old:
        if new.getparams()[:3] != old.getparams()[:3]:
            raise ValueError('Recording formats differ')
        frame = old.getframerate() * cut // 1000
        with wave.open(str(dest), 'wb') as out:
            out.setparams(old.getparams())
            out.writeframes(new.readframes(frame))
            old.setpos(frame)
            out.writeframes(old.readframes(old.getnframes() - frame))
    return dest


def process(task, lesson, plan, folder, replace):
    source = AUDIO / 'masters' / task
    takes = list(source.glob('*.wav'))
    if not takes:
        return False
    if len(takes) != 1:
        raise ValueError('Multiple originals')
    original = takes[0]
    if not original.with_suffix('.dat').is_file():
        return False
    if [r['text'] for r in plan] != lesson['lines']:
        raise ValueError('Submitted words and screen script differ')
    original = reviewed_source(task, original, plan)
    if task in PHRASES:
        _, donor, _, _ = PHRASES[task]
        plans = load(AUDIO / 'masters' / 'plan.json')
        if not all(plans[key][7]['text'].startswith('첫 번째 조건을 적용해 보죠.')
                   for key in [task, donor]):
            raise ValueError('Different shared phrase')
    if task in WORDS or task in PHRASES:
        original = edit_words(task, original)
    folder.mkdir(exist_ok=True)
    wav, mp3 = (folder / f'{task}.{ext}' for ext in ['wav', 'mp3'])
    digest = sha(original)
    changed = wav.exists() and sha(wav) != digest
    if changed:
        meta = load(folder / 'measurements.json')
        if (not replace or task not in REPAIRS.keys() | WORDS.keys() | PHRASES.keys()
                or sha(wav) != meta['wav']):
            raise ValueError('Local recording changed')
    if changed or not wav.exists():
        shutil.copyfile(original, wav)
    with wave.open(str(wav)) as stream:
        duration = round(1000 * stream.getnframes() / stream.getframerate())
    if abs(duration - (plan[-1]['end'] + 0.7) * 1000) > 120:
        raise ValueError('Length differs from request')
    starts, report = measure(wav, plan, duration)
    if changed or not mp3.exists():
        temp = folder / f'{task}.new.mp3'
        command('ffmpeg', '-y', '-v', 'error', '-i', str(wav),
                '-codec:a', 'libmp3lame', '-q:a', '2', str(temp))
        temp.replace(mp3)
    command('ffmpeg', '-v', 'error', '-xerror', '-i', str(mp3), '-f', 'null', '-')
    delta = probe(mp3) - duration
    if abs(delta) > 150:
        raise ValueError(f'Encoded length differs by {delta} ms')
    track = {'schema': 1, 'lesson': lesson['lesson'], 'status': 'needs_human_review',
             'script': lesson['script'], 'audio': sha(mp3), 'startsMs': starts,
             'durationMs': duration}
    metadata = folder / 'track.json'
    if metadata.exists() and load(metadata) != track and not replace:
        raise ValueError('Changed manifest requires review')
    write(folder / 'measurements.json',
          {'wav': digest, 'mp3DeltaMs': delta, **report})
    write(metadata, track)
    return True


def build_catalog(lessons, output):
    index, total = {}, 0
    for task, lesson in lessons.items():
        folder = AUDIO if task == PILOT else AUDIO / task
        meta = folder / 'track.json'
        if not meta.exists():
            continue
        track = load(meta)
        if (track['script'] != lesson['script'] or track['lesson'] != lesson['lesson']
                or track['status'] != 'needs_human_review'):
            raise ValueError(f'{task}: stale metadata')
        index[lesson['lesson']] = sha(meta)
        total += track['durationMs']
        if output:
            path = re.fullmatch(r'/cert/([A-Z]+-C\d\d)/study/([a-z0-9-]+)/slides/([a-z0-9-]+)\?v=(\d+)&at=\3',
                                lesson['lesson'])
            if not path or path[2] != task:
                raise ValueError(f'{task}: unexpected location')
            dest = output.joinpath(*path.groups())
            mp3 = folder / f'{task}.mp3'
            if sha(mp3) != track['audio']:
                raise ValueError(f'{task}: mp3 mismatch')
            dest.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(mp3, dest / (track['audio'] + '.mp3'))
            shutil.copyfile(meta, dest / 'track.json')
    catalog = AUDIO / 'catalog.json'
    write(catalog, index)
    if output:
        shutil.copyfile(catalog, output / 'catalog.json')
    print(f'catalog {len(index)}/{len(lessons)}, {total/1000:.2f}s')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--stage', action='store_true')
    parser.add_argument('--remeasure', action='store_true')
    parser.add_argument('--task', action='append')
    args = parser.parse_args()
    lessons = load(REVIEW / 'lessons.json')
    if args.stage:
        target = BUILD / 'slides-p3' / 'assets' / 'slide-voice'
        if not (BUILD / 'slides-p3' / 'main.dart.js').is_file():
            raise RuntimeError('Build review web first')
        build_catalog(lessons, target)
        return
    plans = load(AUDIO / 'masters' / 'plan.json')
    errors = {}
    for task in args.task or lessons:
        folder = AUDIO / task
        if task == PILOT or ((folder / 'track.json').exists() and not args.remeasure):
            continue
        try:
            if process(task, lessons[task], plans[task], folder, args.remeasure):
                print(task, 'ok', flush=True)
        except (ValueError, wave.Error, subprocess.CalledProcessError) as exc:
            errors[task] = str(exc) if isinstance(exc, ValueError) else type(exc).__name__
    write(REVIEW / 'errors.json', errors)
    build_catalog(lessons, None)
    if errors:
        raise SystemExit(str(errors))


if __name__ == '__main__':
    main()
