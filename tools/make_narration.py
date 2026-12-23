#!/usr/bin/env python3
"""Records the cutscene narration, one file per line: tools/narration/<clip>_<n>.mp3

    pip install kokoro-onnx soundfile        (and ffmpeg)
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
    curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin
    python3 tools/make_narration.py <folder with those two files> [clip ...]
    python3 tools/make_cutscene_audio.py [clip ...]      mixes the lines into the scene clips

The voices are synthetic (Kokoro, Apache 2.0 licence). LINES holds what is said and when: the second
each line starts, who says it, and the words. The words match the captions in js/rendering/*cutscene*.js
and leader_moments.js.
"""
import os, subprocess, sys

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'narration')

# n = the narrator, g = the Game Master, and the four leaders by name
LINES = {
    'opening_1': [(1.2, 'n', 'Your staff had snapped that morning.'),
                  (5.3, 'n', 'You had tried glue. You had tried string.'),
                  (9.4, 'n', 'A wizard without a staff is just someone in a hat.')],
    'opening_2': [(1.0, 'n', 'You had walked this path a hundred times.'),
                  (5.6, 'n', 'There had never been a door.')],
    'opening_3': [(0.8, 'n', 'Your reflection was holding a staff.'),
                 (4.4, 'n', 'You were not.')],
    'opening_4': [(0.8, 'n', 'You reached for it.')],
    'opening_5': [(3.4, 'n', 'A bell was ringing for morning. The sky did not seem to agree.'),
                 (8.6, 'n', 'The door was gone. So was the forest.')],
    'opening_6': [(0.8, 'n', 'The staff had come through with you.'),
                  (5.4, 'n', 'It was warm, as if someone had only just let go.')],
    'opening_8': [(1.7, 'n', 'Everyone was walking to the castle.'),
                  (6.0, 'n', 'No one could tell you how long they had been walking.')],
    'throne_1': [(0.7, 'n', 'You asked someone the way home.'),
                (4.1, 'n', 'They laughed. Nobody had ever left.')],
    'throne_2': [(0.7, 'n', 'The carpet had been worn thin by a great many feet.'),
                (5.0, 'n', 'Some of the wizards had the same face. You decided not to stare.')],
    'throne_3': [(0.6, 'n', 'At the far end sat the Game Master. Nobody had ever seen under the hood.'),
                 (6.5, 'g', 'Welcome, all of you,'),
                 (9.4, 'g', 'to the first day of the League!')],
    'throne_4': [(0.7, 'g', 'Each leader holds a badge. Go and win yours.'),
                (5.6, 'g', 'Then come and beat me, and my throne is yours.')],
    'throne_5': [(0.4, 'g', 'Now, let us...'),
                 (5.5, 'g', 'Where did you get that?')],
    'throne_6': [(1.4, 'n', 'The bell rang before you could answer. Everyone ran.'),
                (6.6, 'n', 'He was still looking at you.')],
    'dark_1': [(1.5, 'n', 'He had never carried a staff.')],
    'dark_2': [(1.2, 'n', 'He was looking at yours.')],
    'dark_3': [(0.8, 'g', 'Every morning, I threw that staff away.'),
              (4.4, 'g', 'And one morning, someone caught it.')],
    'veil': [(3.9, 'n', 'The mist gate wakes.')],
    'ending_1': [(0.9, 'g', 'You won. The throne is yours now. That has always been the rule.'),
                (7.6, 'n', 'You thought about it for longer than you would like to admit.')],
    'ending_2': [(0.9, 'n', 'Instead, you walked outside, and planted the staff in the ground.')],
    'ending_3': [(1.0, 'n', 'It had been a tree once. It remembered how.'),
                (7.2, 'n', 'Morning came. The bell did not ring.'),
                (11.2, 'n', 'For the first time, it was tomorrow.')],
    'ending_4': [(1.0, 'n', 'They came from all over the Veil.'),
                (5.4, 'n', 'There was a staff for every one of them.'),
                (11.6, 'n', 'Even him.')],
    'ending_5': [(0.7, 'n', 'The door had come back. You could have gone home.'),
                (5.2, 'n', 'But there was one staff left, and it was not like the last one.'),
                (11.0, 'n', 'Nobody knew what would happen next. That was the best part.')],
    # After each leader: 1 = the first win, 2 = the next one, 3 = once the loop is broken
    'fire_1': [(0.9, 'ignis', 'Well. That has never happened before.'),
              (4.0, 'n', 'Behind Ignis was a wall of tally marks, one for every loss.'),
              (9.3, 'n', 'It was all the same handwriting.')],
    'fire_2': [(0.8, 'ignis', 'You, again.'),
              (2.7, 'ignis', 'Why did I say again?'),
              (5.1, 'n', 'Ignis reached for the chalk, and found it already in hand.')],
    'fire_3': [(0.8, 'ignis', 'You have beaten me before. I remember it!'),
              (4.0, 'n', 'Ignis had wiped the wall clean, and drew a single mark.'),
              (8.3, 'n', 'Nobody had ever been so proud of losing.')],
    'lightning_1': [(0.8, 'volta', 'You want to ask about the bell.'),
                   (2.9, 'n', 'You had been about to ask about the bell.'),
                   (6.1, 'volta', 'It rings for morning. I have never actually seen one.')],
    'lightning_2': [(0.8, 'volta', 'You always step to the left.'),
                   (3.0, 'n', 'As far as Volta knew, you had never met.'),
                   (6.5, 'n', 'You had stepped to the left.')],
    'lightning_3': [(0.8, 'volta', 'So that is morning. It is very bright.'),
                   (3.8, 'n', 'Volta had been early for every one since.')],
    'nature_1': [(0.8, 'florae', 'I planted this the day I came here. Any day now.'),
                (4.9, 'n', 'It was a very small seedling. It was a very old pot.')],
    'nature_2': [(0.8, 'florae', 'I dreamed that it grew. You were there, holding that.'),
                (4.6, 'n', 'The seedling was leaning towards your staff.')],
    'nature_3': [(0.8, 'florae', 'Look! A second leaf!'),
                (3.4, 'n', 'It was the best news anyone in the Veil had heard in years.')],
    'air_1': [(0.8, 'zephyr', 'I flew to the edge of the world once, to see what was past it.'),
             (5.2, 'zephyr', 'I landed right here.'),
             (8.0, 'n', 'You had been hoping for directions.')],
    'air_2': [(0.8, 'zephyr', 'The wind keeps saying your name. I never told it.'),
             (5.0, 'n', 'High in the castle, someone closed a window.')],
    'air_3': [(0.8, 'zephyr', 'I went past the edge yesterday. It keeps going!'),
             (5.0, 'n', 'You asked what was out there.'),
             (7.5, 'n', 'Zephyr had already left to look.')],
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
           'g': (v('am_michael') * .6 + v('am_fenrir') * .4, .82, 'en-us', .9),
           'ignis': (v('am_onyx'), .88, 'en-us', .97), 'volta': (v('af_bella'), 1.08, 'en-us', 1),
           'florae': (v('bf_emma'), .92, 'en-gb', 1), 'zephyr': (v('bm_fable'), .92, 'en-gb', 1.05)}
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
