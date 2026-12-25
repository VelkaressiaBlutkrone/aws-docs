"""Verify all final artifacts against the same files and export a review ledger."""
from collections import Counter
import csv
from io import StringIO
from zipfile import ZipFile

from slide_voice_review import AUDIO, REVIEW, PILOT, REPAIRS, WORDS, PHRASES, load, sha

VIEWPORTS = [(1366, 820), (390, 844), (320, 568)]


def require(ok, context):
    if not ok:
        raise ValueError(context)


def main():
    jobs = load(REVIEW / 'lessons.json')
    catalog = load(AUDIO / 'catalog.json')
    require(len(catalog) == len(jobs) == 154, 'Incomplete catalog')
    counts, seconds, stages, flags, rates = (Counter() for _ in range(5))
    warnings, kinds = [], Counter()
    result = StringIO(newline='')
    writer = csv.writer(result, lineterminator='\n')
    writer.writerow(['exam', 'task', 'duration_ms', 'cues', 'end', 'wav_sha256',
                     'mp3_sha256', 'track_sha256', 'edited', 'signal_checks',
                     'asr_similarity', 'lowest_step', 'lowest_similarity',
                     '1366x820', '390x844', '320x568'])
    with ZipFile(AUDIO / 'lectures-mp3.zip') as package:
        names = package.namelist()
        require(len(names) == 307 and len(set(names)) == 307, 'Unexpected ZIP contents')
        require(package.read('index.html').count(b'<audio controls') == 153, 'ZIP players')
        for task, job in sorted(jobs.items()):
            if task == PILOT:
                continue
            exam = job['lesson'].split('/')[2]
            folder = AUDIO / task
            meta = load(folder / 'track.json')
            measured = load(folder / 'measurements.json')
            digest = sha(folder / 'track.json')
            require(catalog[job['lesson']] == digest and job['script'] == meta['script']
                    and meta['lesson'] == job['lesson']
                    and meta['status'] == 'needs_human_review', task)
            wav_hash = sha(folder / f'{task}.wav')
            require(wav_hash == measured['wav'], task + ' WAV')
            for name in ['track.json', f'{task}.mp3']:
                require(package.read(f'{task}/{name}') == (folder/name).read_bytes(),
                        task + ' ZIP mismatch')
            require(sha(folder / f'{task}.mp3') == meta['audio'], task + ' MP3')
            asr = load(REVIEW / 'recognized-final' / f'{task}.json')
            cues = meta['startsMs']
            require(len(cues) == len(job['lines']) == len(asr['matches'])
                    and len(cues) == len(measured['gapMs']) + 1
                    and asr['source'] == wav_hash and asr['segments']
                    and abs(measured['mp3DeltaMs']) <= 150
                    and cues[0] == 0 and cues[-1] < meta['durationMs']
                    and sorted(set(cues)) == cues, task + ' cues or transcription')
            checks = []
            for width, height in VIEWPORTS:
                shot = load(REVIEW / 'web' / f'{task}-{width}.json')
                require(shot['digest'] == digest and shot['id'] == task
                        and (shot['width'], shot['height']) == (width, height)
                        and shot['durationMs'] == meta['durationMs']
                        and shot['lines'] == len(cues) and shot['quiz'] == job['quiz'],
                        f'{task} {width} stale result')
                rates[shot['rate']] += 1
                checks.append(f"PASS {shot['rate']}x")
            low = min(asr['matches'])
            step = asr['matches'].index(low) + 1
            kind = 'quiz' if job['quiz'] else 'document'
            edited = 'word' if task in WORDS else 'take' if task in REPAIRS else ''
            if task in PHRASES:
                edited = (edited + ' phrase').strip()
            writer.writerow([exam, task, meta['durationMs'], len(cues), kind,
                             wav_hash, meta['audio'], digest, edited,
                             ' '.join(measured['checks']), asr['ratio'], step, low, *checks])
            counts[exam] += 1
            kinds[kind] += 1
            stages[exam] += len(cues)
            seconds[exam] += meta['durationMs']
            if measured['checks']:
                flags[task] = measured['checks']
            warnings.append((asr['ratio'], task, step))
    require(sum(counts.values()) == 153 and sum(stages.values()) == 1839, 'scope')
    (AUDIO.parent / 'voice-results.csv').write_bytes(result.getvalue().encode('utf-8'))
    print('total ms', sum(seconds.values()), 'steps', sum(stages.values()), kinds, rates)
    for exam in sorted(counts):
        print(exam, counts[exam], stages[exam], seconds[exam])
    print('signal checks', dict(flags))
    print('ASR triage (not a pronunciation grade)', sorted(warnings)[:15])


if __name__ == '__main__':
    main()
