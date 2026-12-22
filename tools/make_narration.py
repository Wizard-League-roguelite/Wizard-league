#!/usr/bin/env python3
"""Records the cutscene narration, one file per line: tools/narration/<clip>_<n>.mp3

    pip install kokoro-onnx soundfile        (and ffmpeg)
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin
    python3 tools/make_narration.py <folder with those two files> [clip ...]
    python3 tools/make_cutscene_audio.py [clip ...]      mixes the lines into the scene clips

The voices are synthetic (Kokoro, Apache 2.0 licence). LINES holds what is said and when: the second
each line starts, who says it, and the words. The words match the captions in js/rendering/*cutscene*.js.
"""
import os, subprocess, sys

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'narration')

# n = the narrator, g = the Game Master
LINES = {
    'opening_1': [(1.2, 'n', 'Your staff had snapped that morning.'),
                  (5.3, 'n', 'You had tried glue. You had tried string.'),
                  (9.4, 'n', 'A wizard without a staff is just someone in a hat.')],
    'opening_2': [(1.0, 'n', 'You had walked this path a hundred times.'),
                  (5.6, 'n', 'There had never been a door.')],
    'opening_3': [(0.9, 'n', 'It was perfect.'),
                  (3.9, 'n', 'It looked like it had been waiting.')],
    'opening_4': [(0.8, 'n', 'You reached for it.')],
    'opening_5': [(3.6, 'n', 'Somewhere, a bell was ringing.'),
                  (8.0, 'n', 'The door was gone. So was the forest.')],
    'opening_6': [(0.8, 'n', 'The staff had come through with you.'),
                  (5.4, 'n', 'It was warm, as if someone had only just let go.')],
    'opening_8': [(1.7, 'n', 'Everyone was walking to the castle.'),
                  (6.0, 'n', 'No one could tell you how long they had been walking.')],
    'throne_1': [(1.0, 'n', 'They were all cheering. You asked what for.'),
                 (6.4, 'n', 'Nobody was quite sure.')],
    'throne_2': [(0.9, 'n', 'There were hundreds of them. Some of them had the same face.'),
                 (6.4, 'n', 'You decided not to stare.')],
    'throne_3': [(0.6, 'n', 'At the far end sat the Game Master. Nobody had ever seen under the hood.'),
                 (6.5, 'g', 'Welcome, all of you,'),
                 (9.4, 'g', 'to the first day of the League!')],
    'throne_4': [(0.9, 'g', 'Each leader holds a badge. Go and win yours.'),
                 (7.8, 'g', 'Then come and beat me, and all of this is yours.')],
    'throne_5': [(0.4, 'g', 'Now, let us...'),
                 (5.5, 'g', 'Where did you get that?')],
    'throne_6': [(1.6, 'n', 'The bell rang. Everyone ran.'),
                 (6.6, 'n', 'He was still looking at you.')],
    'dark_1': [(1.5, 'n', 'He never carries a staff.')],
    'dark_2': [(1.3, 'n', 'You know why, now.')],
    'dark_3': [(0.8, 'g', 'I threw that staff away, so I would never have to meet you.')],
    'veil': [(3.9, 'n', 'The mist gate wakes.')],
    'ending_1': [(1.0, 'n', 'The throne was empty. It was yours, if you wanted it.'),
                 (6.2, 'n', 'You thought about it for longer than you would like to admit.')],
    'ending_2': [(1.0, 'n', 'Then you walked outside, and planted your staff in the ground.'),
                 (7.6, 'n', 'The bell did not ring.')],
    'ending_3': [(1.0, 'n', 'It had been a tree once. It remembered how.'),
                 (7.6, 'n', 'And in the morning, for the first time, it was tomorrow.')],
    'ending_4': [(1.0, 'n', 'They came from all over the Veil.'),
                 (6.2, 'n', 'There was a staff for every one of them.')],
    'ending_5': [(1.0, 'n', 'There was one left for you. It was not like the last one.'),
                 (7.4, 'n', 'Nobody knew what would happen next. That was the best part.')],
}


def path(clip, i):
    return os.path.join(HERE, f'{clip}_{i + 1}.mp3')


def main(models, only):
    import numpy as np
    from kokoro_onnx import Kokoro
    k = Kokoro(os.path.join(models, 'kokoro-v1.0.onnx'), os.path.join(models, 'voices-v1.0.bin'))
    v = k.get_voice_style
    # voice, speed, language, pitch factor
    who = {'n': (v('bm_lewis') * .7 + v('bm_george') * .3, .88, 'en-gb', .93),
           'g': (v('am_michael') * .6 + v('am_fenrir') * .4, .82, 'en-us', .9)}
    os.makedirs(HERE, exist_ok=True)
    for clip in only or LINES:
        for i, (at, w, text) in enumerate(LINES[clip]):
            voice, speed, lang, pitch = who[w]
            a, sr = k.create(text, voice=voice, speed=speed, lang=lang)
            loud = np.flatnonzero(np.abs(a) > .012)
            a = a[max(0, loud[0] - sr // 50): loud[-1] + sr // 8]
            subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'f32le', '-ar', str(sr), '-ac', '1', '-i', '-',
                            '-af', f'rubberband=pitch={pitch}:pitchq=quality', '-b:a', '96k', path(clip, i)],
                           input=a.astype('<f4').tobytes(), check=True)
            print(f'{clip}_{i + 1}  {at:5.1f} to {at + len(a) / sr:5.1f} s  {text}', flush=True)


if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2:])
