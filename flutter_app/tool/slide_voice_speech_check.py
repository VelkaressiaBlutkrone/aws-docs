"""Optional local Korean speech recognition. Reports similarities, never approves a take."""
import argparse
import difflib
import re
import subprocess
import time

import numpy as np
from faster_whisper import WhisperModel
from slide_voice_review import AUDIO, REVIEW, load, write, sha


def normalized(s):
    return re.sub('[^가-힣0-9a-z]', '', s.lower())


def compare(lines, transcript):
    # Align the entire transcript first. Whisper may group multiple slides
    # into one segment, so segment timestamps are not used as slide cues.
    target = [normalized(s) for s in lines]
    seq, seen = ''.join(target), normalized(transcript)
    match = difflib.SequenceMatcher(None, seq, seen, autojunk=False)
    equal = [0] * len(seq)
    for a, _, length in match.get_matching_blocks():
        equal[a:a+length] = [1] * length
    scores = []
    start = 0
    for line in target:
        end = start + len(line)
        scores.append(round(sum(equal[start:end]) / len(line), 3))
        start = end
    return scores, round(match.ratio(), 3)


def main():
    args = argparse.ArgumentParser()
    args.add_argument('--watch', action='store_true')
    args.add_argument('--version', choices=['first', 'retake', 'final'], default='first')
    args.add_argument('--task', action='append')
    args.add_argument('--threads', type=int, default=6)
    ns = args.parse_args()
    model = WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=ns.threads,
                         local_files_only=True)
    plans = load(AUDIO / 'masters' / 'plan.json')
    output = REVIEW / {'first': 'recognition', 'retake': 'retakes',
                       'final': 'recognized-final'}[ns.version]
    output.mkdir(exist_ok=True)
    limit = time.monotonic() + 10800
    while True:
        for task in ns.task or plans:
            rows = plans[task]
            folder = AUDIO / 'masters' / (task + ('-v2' if ns.version == 'retake' else ''))
            target = output / (task + '.json')
            if not folder.exists():
                continue
            files = list(folder.glob('*.wav'))
            if len(files) != 1 or not files[0].with_suffix('.dat').is_file():
                continue
            if ns.version == 'final':
                files = [AUDIO/task/f'{task}.wav']
                if not files[0].is_file():
                    continue
            if target.exists() and load(target)['source'] == sha(files[0]):
                continue
            if ns.version == 'final':
                digest = sha(files[0])
                reused = False
                for kind in ('retakes', 'recognition'):
                    matching = REVIEW / kind / target.name
                    if matching.exists() and load(matching)['source'] == digest:
                        write(target, load(matching))
                        reused = True
                        break
                if reused:
                    continue
            then = time.monotonic()
            pcm = subprocess.run(
                ['ffmpeg', '-v', 'error', '-i', str(files[0]), '-ac', '1',
                 '-ar', '16000', '-f', 'f32le', 'pipe:1'],
                stdout=subprocess.PIPE, check=True).stdout
            parts, _ = model.transcribe(np.frombuffer(pcm, dtype='<f4'), language='ko',
                                        condition_on_previous_text=False, beam_size=1,
                                        vad_filter=False, temperature=0)
            tokens = [(round(s.start,2),round(s.end,2),s.text.strip()) for s in parts]
            transcript = ' '.join(s[2] for s in tokens)
            scores, ratio = compare([r['text'] for r in rows], transcript)
            write(target, {'source':sha(files[0]), 'ratio':ratio, 'matches':scores,
                           'segments':tokens})
            print(task, ratio, min(scores), round(time.monotonic()-then,1), flush=True)
        if (not ns.watch or time.monotonic()>limit or (REVIEW / 'end-asr').exists()
                or all((output / (t + '.json')).exists() for t in plans)):
            break
        time.sleep(4)


if __name__ == '__main__':
    main()
