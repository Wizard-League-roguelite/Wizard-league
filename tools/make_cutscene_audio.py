#!/usr/bin/env python3
"""Synthesises the cutscene soundtrack: one mixed clip (music + sound effects) per scene.

    pip install numpy scipy        (and ffmpeg with libmp3lame)
    python3 tools/make_cutscene_audio.py [clip ...]

Writes audio/cut_<clip>.mp3 and the copy the Godot build uses. Every effect sits at the same
second as the action in js/rendering/*cutscene*.js, so a timing change there needs one here.
The spoken lines come from tools/narration/, recorded by make_narration.py; the music dips under them.
"""
import os, shutil, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
from make_narration import LINES, path as line_path

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
TAIL = 0.8            # seconds past the scene, faded out while the next clip starts
rng = np.random.default_rng(7)

NAMES = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
def hz(n):
    """'Bb3' -> frequency"""
    semi = NAMES[n[0]] + n.count('#') - n[1:].count('b')
    return 440 * 2 ** ((semi + 12 * (int(n[-1]) + 1) - 69) / 12)
def T(d): return np.arange(int(d * SR)) / SR
def filt(x, lo=None, hi=None, order=2):
    if lo: x = sosfilt(butter(order, lo, 'hp', fs=SR, output='sos'), x)
    if hi: x = sosfilt(butter(order, min(hi, SR * .45), 'lp', fs=SR, output='sos'), x)
    return x
def noise(d): return rng.standard_normal(int(d * SR))
def env(d, a, r):
    t = T(d)
    return np.clip(t / max(a, 1e-3), 0, 1) ** 1.3 * np.clip((d - t) / max(r, 1e-3), 0, 1) ** 1.3
def curve(d, pts):
    return np.interp(T(d), [p[0] for p in pts], [p[1] for p in pts])

# ── Instruments ───────────────────────────────────────────────────────────────
def additive(f, d, shape, vib=0.0, detune=0.0, nmax=40):
    t = T(d)
    ph = 2 * np.pi * f * 2 ** (detune / 1200) * t + vib * np.sin(2 * np.pi * (4.7 + rng.random()) * t + rng.random() * 6) * np.clip(t / .6, 0, 1)
    out = np.zeros_like(t)
    for n in range(1, nmax + 1):
        if n * f > 9000: break
        a = shape(n, n * f)
        if a > 1e-4: out += a * np.sin(n * ph + rng.random() * 6.28)
    return out
def strings(f, d, bright=1400, a=.5, r=.9):
    e = env(d, a, r)
    s = lambda n, h: 1 / n / (1 + (h / bright) ** 2)
    return np.stack([sum(additive(f, d, s, f * .0006, dt) for dt in c) * e * .22 for c in ((-9, 2, 7), (-5, -1, 10))])
def choir(f, d, a=.8, r=1.2):
    form = lambda h: sum(g * np.exp(-((h - c) / w) ** 2) for c, w, g in ((620, 170, 1), (1080, 160, .55), (2650, 300, .16))) + .05
    s = lambda n, h: form(h) / n ** .45
    e = env(d, a, r)
    air = filt(noise(d), 900, 3200) * .012
    return np.stack([(sum(additive(f, d, s, f * .0011, dt) for dt in c) * .3 + air) * e for c in ((-11, 4), (-4, 12))])
def brass(f, d, a=.07, r=.35, bright=1500):
    t = T(d); e = env(d, a, r) * (.72 + .28 * np.exp(-t * 2.5))
    dark = additive(f, d, lambda n, h: 1 / n / (1 + (h / 500) ** 3), f * .0004)
    full = additive(f, d, lambda n, h: 1 / n ** .7 / (1 + (h / bright) ** 4), f * .0004, 4)
    return (dark * .5 + full * .5 * e ** 2) * e * .5
def bell(f, d=3.0, bright=1.0):
    t = T(d)
    return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * k) for m, a, k in
               ((.5, .25, 1.0), (1, 1, 1.4), (2.0, .5 * bright, 2.2), (2.76, .35 * bright, 3.4), (5.4, .18 * bright, 6), (8.93, .08 * bright, 9))) * np.clip(t / .002, 0, 1) * .4
def celesta(f, d=2.2):
    t = T(d)
    return (np.sin(2 * np.pi * f * t) * np.exp(-t * 2.4) + .28 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 7) + .12 * np.sin(2 * np.pi * f * 2.01 * t) * np.exp(-t * 4)) * np.clip(t / .002, 0, 1) * .5
def harp(f, d=2.0):
    t = T(d)
    return sum(np.sin(2 * np.pi * f * n * t * (1 + .0002 * n * n)) / n ** 1.2 * np.exp(-t * (1.8 + n * 1.1)) for n in range(1, 12)) * np.clip(t / .003, 0, 1) * .4
def plucked(f, d=.22, bright=1800):
    return strings(f, d, bright, .012, .13)

# ── Sound effects ─────────────────────────────────────────────────────────────
def boom(d=2.6, f0=110, f1=34, click=.5):
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * 14)
    return np.tanh(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 2.1) * 1.7) * .8 + filt(noise(d), 60, 900) * np.exp(-t * 16) * click
def drum(d=.8, f=74): return boom(d, f * 1.7, f, .25) * np.exp(-T(d) * 3.5)
def sweep(d, pts, width=.5):
    """Noise through a moving band: pts = [(second, centre Hz, loudness)]"""
    n, hop = 2048, 512
    x = np.concatenate([noise(d), np.zeros(n)]); win = np.hanning(n); fr = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1); out = np.zeros(len(x))
    for i in range(0, len(x) - n, hop):
        s = i / SR
        c = np.exp(np.interp(s, [p[0] for p in pts], np.log([p[1] for p in pts]))); g = np.interp(s, [p[0] for p in pts], [p[2] for p in pts])
        out[i:i + n] += np.fft.irfft(np.fft.rfft(x[i:i + n] * win) * np.exp(-(np.log(fr / c) / width) ** 2)) * win * g
    return out[:int(d * SR)] * 2.2
def wind(d, lo=180, hi=700, depth=.7):
    t = T(d); out = []
    for side in range(2):
        a = filt(noise(d), lo, hi) * (1 - depth / 2 + depth / 2 * np.sin(2 * np.pi * .13 * t + side * 1.1 + rng.random() * 3))
        b = filt(noise(d), hi, hi * 2.2) * np.clip(np.sin(2 * np.pi * .21 * t + side), 0, 1) ** 2 * .5
        out.append((a + b) * .5)
    return np.stack(out)
def crackle(d, rate=14):
    out = np.zeros(int(d * SR))
    for s in rng.random(int(d * rate)) * (d - .05):
        n = int(SR * (.004 + rng.random() * .012)); i = int(s * SR)
        out[i:i + n] += rng.standard_normal(n) * np.exp(-np.linspace(0, 6, n)) * rng.random() ** 2
    return filt(out, 700, 7000) + filt(noise(d), 90, 420) * .09
def step(kind):
    d = .22; t = T(d)
    if kind == 'leaves': return (filt(noise(d), 1100, 5200) * np.exp(-t * 26) * (.4 + .6 * rng.random(len(t))) * .5 + filt(noise(d), 60, 260) * np.exp(-t * 34) * .8) * .6
    if kind == 'grass': return (filt(noise(d), 700, 2600) * np.exp(-t * 30) * .4 + filt(noise(d), 60, 240) * np.exp(-t * 32) * .8) * .6
    return filt(noise(d), 300, 2100) * np.exp(-t * 60) * .8 + np.sin(2 * np.pi * (118 + 20 * rng.random()) * t) * np.exp(-t * 48) * .5
def thud():
    d = .7; t = T(d)
    return np.sin(2 * np.pi * np.cumsum(46 + 70 * np.exp(-t * 26)) / SR) * np.exp(-t * 9) + filt(noise(d), 90, 700) * np.exp(-t * 20) * .7
def wood(f=420, d=.3):
    t = T(d)
    return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * k) for m, a, k in ((1, 1, 24), (2.4, .6, 34), (4.1, .3, 50))) * .5 + filt(noise(d), 1000, 5000) * np.exp(-t * 120) * .3
def tick(hi=True):
    d = .12; t = T(d); f = 2300 if hi else 1650
    return np.sin(2 * np.pi * f * t) * np.exp(-t * 75) * .5 + filt(noise(d), 1800, 7000) * np.exp(-t * 190) * .5
def zap(d=.5):
    t = T(d); gate = np.repeat(rng.random(int(d * 90) + 1) > .45, SR // 90 + 1)[:len(t)]
    return filt(np.sign(np.sin(2 * np.pi * (96 + 40 * rng.random()) * t)) * .4 + noise(d) * .6, 1200, 8000) * gate * np.exp(-t * 5)
def growl(d):
    t = T(d); f = curve(d, [(0, 44), (d * .5, 56), (d, 40)])
    saw = 2 * ((np.cumsum(f) / SR) % 1) - 1
    return filt(np.tanh(saw * 2 * (1 + .5 * np.sin(2 * np.pi * 23 * t))) + filt(noise(d), 80, 500) * .5, 45, 620) * env(d, d * .35, d * .4)
def heartbeat():
    out = np.zeros(int(.7 * SR))
    for s, g in ((0, 1), (.24, .7)):
        b = drum(.4, 48) * g; i = int(s * SR); out[i:i + len(b)] += b[:len(out) - i]
    return out
def murmur(d):
    t = T(d); out = np.zeros((2, len(t)))
    for _ in range(16):
        c = 280 + rng.random() * 900
        v = filt(noise(d), c * .8, c * 1.25) * np.clip(np.sin(2 * np.pi * (2 + rng.random() * 3) * t + rng.random() * 6) + .2, 0, 1) * np.clip(np.sin(2 * np.pi * (.15 + rng.random() * .3) * t + rng.random() * 6) + .5, 0, 1)
        p = rng.random(); out += np.stack([v * (1 - p), v * p])
    return out * .16
def crickets(d):
    t = T(d); out = np.zeros((2, len(t)))
    for f, r, p, o in ((4100, 1.15, .2, 0), (4550, .87, .8, .4), (3820, .66, .55, .9)):
        c = np.sin(2 * np.pi * f * t) * (np.sin(2 * np.pi * 17 * t) > .1) * (((t + o) * r % 1) < .34)
        out += np.stack([c * (1 - p), c * p]) * .1
    return filt(out, 2500, 8000)
def creak(d=.8):
    t = T(d); f = curve(d, [(0, 90), (d * .6, 210), (d, 130)]) * (1 + .06 * np.sin(2 * np.pi * 9 * t))
    return filt((np.sin(2 * np.pi * np.cumsum(f) / SR) > .93) * 1.0, 250, 2600) * env(d, .05, .2)
def whistle(d, f0, f1):
    t = T(d); f = f0 * (f1 / f0) ** (t / d)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(d, d * .5, .06) * .3
def riser(d, f0, f1):
    t = T(d); out = np.zeros_like(t)
    for m in (1, 1.5, 2, 3.01): out += np.sin(2 * np.pi * np.cumsum(f0 * m * (f1 / f0) ** ((t / d) ** 1.6)) / SR) / m
    return out * (t / d) ** 2 * .35

# ── Mixer ─────────────────────────────────────────────────────────────────────
class Clip:
    def __init__(self, d, room=2.4):
        self.d, self.n, self.room = d, int((d + TAIL) * SR), room
        self.dry, self.wet = np.zeros((2, self.n)), np.zeros((2, self.n))
    def add(self, s, x, g=1.0, pan=0.0, rev=.3):
        if x.ndim == 1: x = np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)]) * 1.2
        i = int(s * SR); m = min(x.shape[1], self.n - i)
        if m <= 0: return self
        self.dry[:, i:i + m] += x[:, :m] * g; self.wet[:, i:i + m] += x[:, :m] * g * rev
        return self
    def chord(self, s, d, notes, g=.3, inst=strings, rev=.5, **k):
        for n in notes.split(): self.add(s, inst(hz(n), d, **k), g, 0, rev)
        return self
    def tune(self, seq, g=.5, inst=celesta, pan=.1, rev=.6, **k):
        for s, n in seq: self.add(s, inst(hz(n), **k), g, pan, rev)
        return self
    def steps(self, a, b, rate, kind, g=.3, rev=.12):
        for i, s in enumerate(np.arange(a, b, 1 / rate)): self.add(s, step(kind), g * (.8 + .4 * rng.random()), -.12 if i % 2 else .12, rev)
        return self
    def render(self, rms):
        r = self.room; t = T(r * 1.3)
        ir = np.stack([filt(rng.standard_normal(len(t)), 160, 5200) * np.exp(-t * 6.9 / r) * np.clip(t / .012, 0, 1) for _ in range(2)])
        ir /= np.sqrt((ir ** 2).sum(axis=1, keepdims=True))
        x = self.dry + np.stack([fftconvolve(self.wet[c], ir[c])[:self.n] for c in range(2)])
        x = filt(x, 28)
        # Loudness from the louder parts of the clip, then a soft limiter
        w = SR // 5; p = np.sqrt(np.mean(x[:, :self.n // w * w].reshape(2, -1, w) ** 2, axis=(0, 2)))
        x = np.tanh(x * rms / np.percentile(p, 85) * 1.35) * .92
        t = np.arange(self.n) / SR
        return x * np.clip(t / .02, 0, 1) * np.clip((self.d + TAIL - t) / TAIL, 0, 1)

# ── Narration ─────────────────────────────────────────────────────────────────
VOICE = .17           # loudness of speech, the same in every scene
def speak(x, clip):
    """Puts the spoken lines of a clip on top of its finished mix"""
    n = x.shape[1]; duck = np.ones(n); voice = np.zeros((2, n + SR * 3))
    for i, (at, who, _) in enumerate(LINES.get(clip, [])):
        raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', line_path(clip, i), '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True, check=True).stdout
        v = filt(np.frombuffer(raw, '<f4').astype(float), 55 if who == 'n' else 70)
        v = v + filt(v, 70, 190) * (.35 if who == 'n' else .15)      # a little more chest
        w = SR // 20; p = np.sqrt(np.mean(v[:len(v) // w * w].reshape(-1, w) ** 2, axis=1))
        v = np.tanh(v * VOICE / np.sqrt(np.mean(p[p > p.max() * .2] ** 2)) * 1.1) * .95
        room, wet = {'n': (.7, .10), 'g': (2.6, .26)}.get(who, (1.1, .16))   # the narrator is close, the Game Master fills the hall
        t = T(room); s = int(at * SR)
        for c in range(2):
            ir = filt(rng.standard_normal(len(t)), 200, 4200) * np.exp(-t * 6.9 / room); ir /= np.sqrt((ir ** 2).sum())
            y = np.concatenate([v, np.zeros(len(t))]); y[:len(v) + len(t) - 1] += fftconvolve(v, ir) * wet
            m = min(len(y), voice.shape[1] - s); voice[c, s:s + m] += y[:m]
        e = (s + len(v)) / SR; tt = np.arange(n) / SR
        duck = np.minimum(duck, np.interp(tt, [at - .35, at, e, e + .7], [1, .36, .36, 1]))
    out = x * duck + voice[:, :n] * np.clip((n - np.arange(n)) / (SR * .3), 0, 1)
    return np.where(np.abs(out) > .8, np.sign(out) * (.8 + .18 * np.tanh((np.abs(out) - .8) / .18)), out)

# ── The opening ───────────────────────────────────────────────────────────────
def opening1():      # the Mirewood
    c = Clip(13.5, 2.8)
    c.add(0, wind(14.3), .32, 0, .1).add(0, crickets(14.3), .3)
    c.chord(0, 7.4, 'D2 A2 F3 E4', .2, a=2).chord(6.6, 7.6, 'Bb1 F2 D3 C4', .2, a=1.4)
    c.tune([(2.2, 'A4'), (3.1, 'D5'), (4.0, 'F5'), (4.9, 'E5'), (6.7, 'C5'), (7.6, 'D5'), (9.4, 'A4'), (10.3, 'D5'), (11.2, 'F5'), (12.1, 'G5')], .42)
    c.steps(1.6, 13.9, 2.6, 'leaves', .34)
    for s in (5.4, 5.85): c.add(s, whistle(.4, 400, 365), .28, -.7, 1)      # owl
    return c.render(.13)
def opening2():      # the doorway wakes
    c = Clip(10.5, 3.4)
    c.add(0, wind(11.3), .22).steps(.3, 3.2, 2.6, 'grass', .34)
    c.chord(0, 5.2, 'D2 A2 D3 Eb4', .18, a=1.4).chord(4.4, 6.9, 'Bb1 F2 D3 A3 E4', .24, a=2)
    c.chord(4.2, 7, 'D4 A4', .1, choir, .9)
    t = T(11.3); hum = (np.sin(2 * np.pi * 73.4 * t) + .5 * np.sin(2 * np.pi * 110.3 * t) + .3 * np.sin(2 * np.pi * 147.5 * t)) * (.75 + .25 * np.sin(2 * np.pi * 5 * t))
    c.add(0, hum * curve(11.3, [(0, 0), (1.6, 0), (7.5, 1), (11.3, .8)]), .2)
    for i, n in enumerate('D4 E4 F4 A4 Bb4 D5 E5 F5 A5 Bb5 D6 E6'.split()): c.add(2.7 + i * .36, bell(hz(n), 2.6, .7), .2, (i / 11 - .5) * 1.4, .9)
    c.add(5.6, sweep(5, [(0, 500, 0), (2, 1400, .5), (5, 2400, .25)]), .16, 0, .5).steps(8.2, 10.2, 2.6, 'grass', .34).add(8.6, sweep(2.7, [(0, 400, 0), (1.9, 3200, 1), (2.7, 1200, 0)]), .3)
    return c.render(.13)
def opening3():      # the reflection
    c = Clip(7, 3.4)
    c.chord(0, 4, 'D3 A3 F4', .16, choir, .9).chord(0, 4, 'D2 A2', .2, a=.8)
    c.tune([(.7, 'F5'), (1.5, 'E5'), (2.3, 'D5')], .34)
    c.add(3.3, boom(3.4, 80, 32), .6, 0, .5).chord(3.3, 4.2, 'D2 Eb2 A2 Ab3', .26, a=.35).chord(3.4, 4, 'Eb4 D4', .09, choir, .9)
    for s in (3.9, 4.75, 5.5, 6.15): c.add(s, heartbeat(), .6)
    c.add(4.6, sweep(2.6, [(0, 300, .05), (2, 4000, .8), (2.1, 5000, 0), (2.6, 5000, 0)]), .3).add(4.4, riser(2.3, 110, 440), .2)
    return c.render(.13)
def opening4():      # the fall
    c = Clip(4.2, 2.6)
    c.add(0, boom(2, 150, 40), .7).add(0, sweep(5, [(0, 3000, 1), (.5, 900, .8), (2, 600, .7), (3.6, 3000, 1), (4.2, 6000, .2), (5, 6000, 0)], .8), .4)
    for k in range(7):
        s = k * .52; c.add(s, whistle(1.3, 1300 - k * 70, 240), .22, np.sin(k * 2) * .8, .7)
    c.chord(0, 4.4, 'D2 Ab2 D3', .2, a=.1).chord(.2, 4, 'D4 F4 Ab4', .1, choir, .9)
    for i in range(12): c.add(.3 + i * .29, bell(hz(['D6', 'F6', 'A5', 'C6'][i % 4]) * .97 ** i, 1.2), .1, np.sin(i * 1.7) * .9, .8)
    c.add(2.4, riser(1.8, 150, 900), .26)
    return c.render(.16)
def opening5():      # waking in The Veil
    c = Clip(13, 4)
    c.add(.4, whistle(1.9, 1500, 260), .3, 0, .5).add(.4, sweep(1.95, [(0, 2500, 0), (1.85, 500, 1), (1.95, 400, 0)]), .34)
    c.add(2.3, boom(3, 120, 34, .9), 1).add(2.3, thud(), .7).add(2.4, sweep(1.6, [(0, 700, .5), (1.6, 250, 0)]), .22)
    c.add(3.1, wood(520, .3), .5, -.4, .5).add(3.1, thud(), .3, -.4)                    # the staff lands
    c.add(2.2, wind(11.6, 240, 900), .2)
    c.add(4.0, step('grass'), .4).add(4.6, step('grass'), .4).add(5.1, step('grass'), .3)
    c.chord(4.6, 4.4, 'D2 A2 F3 C4 E4', .22, a=1.5).chord(8.4, 5.4, 'Bb1 F2 D3 F4 C5', .24, a=1)
    c.chord(5.4, 8, 'A4 D5', .1, choir, .9)
    c.tune([(5.6, 'A4'), (6.4, 'D5'), (7.2, 'F5'), (8.0, 'E5'), (9.6, 'C5'), (10.4, 'D5'), (11.6, 'A4')], .4, bell, bright=.5, d=3)
    for b in (4.2, 7.0, 9.8): c.add(b, bell(hz('D2') * 1.5, 5), .4, -.3, 1)      # the castle bell
    for i in range(9): c.add(5.2 + i * .9, tick(i % 2 == 0), .16 + .02 * i, .35 if i % 2 else -.35, .9)
    return c.render(.14)
def opening6():      # the staff
    c = Clip(11, 3.6)
    c.add(0, wind(11.8, 240, 900), .16).chord(0, 3.2, 'G2 D3 Bb3', .2, a=.8).chord(2.8, 2.1, 'A2 E3 G3 C#4', .22, a=1.2, r=.2)
    t = T(4); c.add(.7, (np.sin(2 * np.pi * 220 * t) + .5 * np.sin(2 * np.pi * 330.7 * t) + .4 * np.sin(2 * np.pi * 441 * t)) * curve(4, [(0, 0), (3.8, 1), (4, 0)]) * (.7 + .3 * np.sin(2 * np.pi * 6 * t)), .16, -.3, .7)
    c.add(2.8, sweep(1.85, [(0, 400, 0), (1.75, 3500, 1), (1.85, 3500, 0)]), .24).add(2.8, riser(1.8, 146, 587), .22)
    c.add(4.6, boom(2.6, 130, 40), .75)
    c.chord(4.6, 7.2, 'D2 A2 D3 F#3 A3 D4', .2, a=.05, r=2, bright=2400).chord(4.6, 7.2, 'D4 F#4 A4', .13, choir, .9, a=.2)
    for i, n in enumerate('D4 F#4 A4 D5 F#5 A5 D6 F#6 A6'.split()): c.add(4.6 + i * .07, harp(hz(n), 2.6), .4, i / 8 - .5, .7)
    c.add(4.65, bell(hz('D6'), 4), .3, 0, .9)
    c.tune([(6.4, 'A4'), (7.1, 'D5'), (7.8, 'F#5'), (8.5, 'E5'), (9.3, 'A5'), (10.1, 'D6')], .3)
    c.add(8.8, sweep(3, [(0, 500, 0), (2, 1600, .7), (3, 2400, .3)]), .16)
    return c.render(.15)
def opening7():      # title
    c = Clip(5.5, 3.4)
    c.add(0, sweep(.56, [(0, 400, 0), (.52, 3000, 1), (.56, 3000, 0)]), .3)
    c.add(.55, boom(3.2, 130, 36, .8), 1).add(.55, bell(hz('D3'), 4.5), .5, 0, .8)
    for s, d, low, top in ((.55, 1.15, 'D2 D3 A3', 'D4 F4 A4'), (1.7, 1.0, 'Bb1 Bb2 F3', 'D4 F4 Bb4'), (2.7, .8, 'C2 C3 G3', 'E4 G4 C5'), (3.5, 2.6, 'D2 D3 A3', 'D4 A4 D5')):
        c.chord(s, d + .15, low + ' ' + top, .22, brass, .5).chord(s, d + .3, low + ' ' + top, .13, a=.06, bright=2600)
        c.add(s, drum(.9, 62), .7, 0, .4)
    c.chord(3.5, 2.7, 'A4 D5', .16, choir, .8, a=.1)
    for i, n in enumerate('D5 F5 G5 A5 C6 D6 F6 A6'.split()): c.add(1.25 + i * .16, bell(hz(n), 2.2, .6), .2, i / 3.5 - 1, .8)
    return c.render(.19)
def opening8():      # the road ahead
    c = Clip(10.5, 3)
    c.add(0, wind(11.3, 240, 900), .16).steps(2.4, 9, 2.6, 'stone', .26, .3)
    for b, ch in enumerate(('D3 A3 D4 F4', 'Bb2 F3 Bb3 D4', 'G2 D3 G3 Bb3', 'F2 C3 F3 A3', 'A2 E3 A3 C4')):
        ns = ch.split()
        for i in range(8): c.add(.3 + b * 1.7 + i * .2125, plucked(hz(ns[(0, 1, 2, 3, 2, 1, 2, 1)[i]])), .34, .3 - .1 * i, .4)
        c.chord(.3 + b * 1.7, 2.1, ' '.join(ns[:3]), .1, a=.3)
    c.tune([(.4, 'A4'), (1.2, 'D5'), (2.0, 'F5'), (2.9, 'E5'), (3.7, 'D5'), (4.6, 'Bb4'), (5.4, 'D5'), (6.4, 'F5'), (7.2, 'E5')], .34, bell, d=2.6, bright=.5)
    c.add(8.8, boom(2.4, 80, 33), .45).chord(8.6, 2.7, 'D2 Eb3 A3', .2, a=1)
    return c.render(.14)

# ── The throne room ───────────────────────────────────────────────────────────
def throne1():       # the gates
    c = Clip(8.6, 3)
    c.add(0, wind(12.3), .2).add(0, murmur(12.3), .34).steps(1, 11, 2.6, 'stone', .22, .3)
    for k in range(6): c.steps(k * .13, 11.4, 2.45 + k * .07, 'stone', .07, .5)
    beat = .66
    for i in range(17):
        c.add(.3 + i * beat, drum(.8, 66 if i % 4 else 52), .55 if i % 4 == 0 else .3, 0, .5)
        root = ('D2', 'D2', 'Bb1', 'C2')[i // 4 % 4]
        for j in range(2): c.add(.3 + (i + j / 2) * beat, plucked(hz(root) * (2 if j else 1), .26), .5, 0, .4)
    for s, ch in ((.3, 'D3 F3 A3'), (2.94, 'D3 G3 Bb3'), (5.58, 'D3 F3 Bb3'), (8.22, 'C3 E3 G3')): c.chord(s, 3, ch, .15, a=.4)
    for s, d, n in ((2.94, .6, 'A3'), (3.6, .6, 'D4'), (4.26, 1.2, 'F4'), (5.58, 1.2, 'E4'), (8.22, .6, 'C4'), (8.88, 2, 'D4')): c.add(s, brass(hz(n), d), .24, .2, .7)
    return c.render(.15)
def throne2():       # the great hall
    c = Clip(10.2, 5)
    c.add(0, murmur(11.8) * curve(11.8, [(0, 1), (4, .5), (7, .1), (11.8, 0)]), .3, 0, .8).add(0, crackle(11.8), .3, -.5).add(0, crackle(11.8), .3, .5)
    c.steps(.6, 9.5, 2.4, 'stone', .34, 1)
    c.chord(0, 6, 'D2 A2', .22, a=2).chord(5.4, 6.4, 'C2 G2 Eb3', .22, a=1.5)
    for s, d, ch in ((1, 3.6, 'D3 F3 A3'), (4.2, 3.4, 'D3 F3 Bb3'), (7.2, 4.4, 'C3 Eb3 G3')): c.chord(s, d, ch, .15, choir, 1)
    for s in (0.2, 5.4): c.add(s, bell(hz('D2'), 5.5), .4, 0, .9)
    return c.render(.13)
def throne3():       # the Game Master
    c = Clip(13.5, 4.4)
    c.add(0, crackle(14.3, 20), .3, -.5).add(0, crackle(14.3, 20), .3, .5)
    c.chord(0, 4, 'D2 A2', .24, a=1).add(1.2, sweep(2.4, [(0, 200, 0), (1.6, 900, 1), (2.4, 300, 0)], .8), .26).add(3.2, boom(2.6, 80, 36, .3), .4)
    for s, d, ch in ((3.2, 2.2, 'D2 D3 F3 A3'), (5.1, 2.1, 'Bb1 Bb2 D3 F3'), (7.0, 2.0, 'G1 G2 Bb2 D3'), (8.8, 5.2, 'A1 A2 E3 A3')): c.chord(s, d + .4, ch, .24, a=.3)
    for s, d, n in ((5.1, .5, 'D4'), (5.5, .5, 'F4'), (5.9, 1.2, 'A4'), (8.8, .4, 'E4'), (9.2, .4, 'A4'), (9.6, 2.4, 'C#5')): c.add(s, brass(hz(n), d), .26, 0, .7).add(s, brass(hz(n) / 2, d), .2, 0, .7)
    c.add(9.6, drum(1.2, 58), .6, 0, .6).add(9.8, murmur(3.6) * curve(3.6, [(0, 0), (.5, 1), (2.2, .8), (3.6, 0)]), .5, 0, .7)
    for i in range(12): c.add(8.6 + i * .42, tick(i % 2 == 0), .2, .5 if i % 2 else -.5, .8)
    c.add(11.6, bell(hz('D2') * 1.5, 4), .3, 0, .9)
    return c.render(.15)
def throne4():       # the eight leaders, one every 1.286 s
    c = Clip(10.6, 2.8)
    at = lambda i: .2 + (i - .1) / 7.7 * 9.9
    roots = 'D E F G A Bb C D'.split()
    for i in range(8):
        s, r = max(0, at(i)), roots[i]; g = 1.286; pan = (-.4, .4)[i % 2]
        c.add(s, boom(1.4, 110, 44, .4), .5, 0, .5)
        low = hz(r + ('2' if i < 6 else '3')); c.add(s, strings(low / 2, 2, a=.1), .3, 0, .4)
        for j in range(8): c.add(s + j * g / 8, plucked(low * (1, 1.5, 2, 1.5)[j % 4], .2), .26, .2, .3)
        c.add(s, brass(low * 2, .9), .24, 0, .6).add(s, brass(low * 3, .9), .14, 0, .6)
    e = [at(i) + .06 for i in range(8)]
    c.add(e[0], sweep(1.4, [(0, 500, 1), (.4, 1100, .8), (1.4, 400, 0)], .9), .5, 0, .3).add(e[0], crackle(1.5, 40), .8)                          # fire
    for k, n in enumerate('D6 A6 F6 D7 A6 E7'.split()): c.add(e[1] + k * .13, bell(hz(n), 1.4, 1.6), .16, k / 3 - .8, .7)                       # ice
    c.add(e[1], filt(noise(.5), 3000, 9000) * np.exp(-T(.5) * 14), .25)
    for k in (0, .35, .8): c.add(e[2] + k, zap(.42), .6, .5 - k, .3)                                                                             # lightning
    c.add(e[2], boom(1.2, 160, 50, 1), .4)
    c.add(e[3], filt(noise(1.4), 40, 260) * env(1.4, .1, .9), 1.1).add(e[3], thud(), .7).add(e[3] + .5, thud(), .4, .4).add(e[3] + .8, thud(), .3, -.4)  # earth
    c.add(e[4], sweep(1.5, [(0, 400, .2), (.5, 1200, 1), (1, 500, .5), (1.5, 900, 0)], .5), .45)                                                  # water
    for k in range(9): c.add(e[4] + .1 + k * .13, whistle(.09, 500 + rng.random() * 500, 1100 + rng.random() * 500), .4, rng.random() - .5, .4)
    for k in range(12): c.add(e[5] + k * .1, filt(noise(.1), 2400, 7000) * np.exp(-T(.1) * 40), .3, np.sin(k), .3)                                 # nature
    for k, f in enumerate((2600, 3100, 2800, 3400)): c.add(e[5] + .2 + k * .2, whistle(.13, f, f * 1.25), .3, .5, .6)
    t = T(1.5); c.add(e[6], np.sin(2 * np.pi * 190 * t + 5 * np.sin(2 * np.pi * 61 * t) * (1 + np.sin(2 * np.pi * 3 * t))) * env(1.5, .05, .6), .3, 0, .5).add(e[6] + .2, zap(.5), .3)  # plasma
    c.add(e[7], sweep(1.9, [(0, 500, 0), (.6, 1700, 1), (1.2, 800, .8), (1.9, 1500, 0)], .35), .6, 0, .5)                                          # air
    return c.render(.17)
def throne5():       # the pause: the music stops when he sees the staff
    c = Clip(9.5, 4.2)
    c.add(0, crackle(2.6, 20), .3).add(0, murmur(2.5) * curve(2.5, [(0, .8), (1, .5), (2.4, 0), (2.5, 0)]), .3, 0, .6)
    c.chord(0, 2.42, 'D2 D3 A3 F#3', .24, a=.3, r=.04).add(.9, brass(hz('A3'), 1.5, .5, .04), .26).add(.9, brass(hz('D4'), 1.5, .5, .04), .22)
    c.add(2.4, sweep(1.3, [(0, 2200, 1), (1.3, 220, 0)], .7), .34).add(2.4, boom(2.6, 70, 32, .1), .5, 0, .7).add(2.4, bell(hz('D6'), 4), .3, -.2, 1)
    t = T(7.9); c.add(2.4, (np.sin(2 * np.pi * 220 * t) + .5 * np.sin(2 * np.pi * 330.7 * t) + .4 * np.sin(2 * np.pi * 441 * t)) * curve(7.9, [(0, .2), (1, 1), (6, .7), (7.9, 0)]) * (.7 + .3 * np.sin(2 * np.pi * .48 * 6 * t)), .13, -.2, .8)
    for s in (3.4, 4.6, 5.8, 7.0, 8.2): c.add(s, heartbeat(), .5)
    c.chord(5.2, 5, 'D2 Eb3 A3', .13, a=1.2).chord(5.3, 4.8, 'D4 Eb4', .06, choir, 1, a=1.5)
    return c.render(.13)
def throne6():       # the League begins
    c = Clip(10.5, 3)
    c.add(0, wind(11.3), .2)
    for s in (.1, 1.5, 2.9): c.add(s, bell(hz('D3'), 4), .5, 0, .8).add(s, bell(hz('D2') * 1.5, 4.5), .4, 0, .8)
    c.add(.55, creak(.5), .4, 0, .6).add(.65, boom(2.2, 130, 42, 1.1), .9, 0, .7).add(.7, wood(190, .5), .6, 0, .7)
    cheer = murmur(6) * curve(6, [(0, 0), (.5, 1), (3, .7), (6, 0)]); c.add(.7, cheer, .9, 0, .5)
    for k in range(14): c.steps(.8 + k * .09, 4.4 + k * .1, 6.4 + (k % 5) * .25, 'stone', .13, .4)
    for i in range(14):
        s = .7 + i * .33; g = 1 if i < 11 else 1 - (i - 10) / 4
        c.add(s, drum(.7, 64 if i % 4 else 50), (.55 if i % 4 == 0 else .3) * g, 0, .5)
        root = ('D2', 'Bb1', 'C2', 'D2')[i // 4]
        for j in range(2): c.add(s + j * .165, plucked(hz(root) * (2 if j else 1), .16), .5 * g, 0, .4)
    for s, d, n in ((1.36, .3, 'A3'), (1.69, .3, 'D4'), (2.02, .9, 'F4'), (3.0, .3, 'E4'), (3.34, .3, 'F4'), (3.67, 1.4, 'G4')): c.add(s, brass(hz(n), d), .26, .1, .6)
    c.add(4.6, crickets(6.7) * curve(6.7, [(0, 0), (2, 1), (6.7, 1)]), .2)
    c.add(6.2, boom(3, 70, 32, .1), .5, 0, .8).chord(6, 5, 'D2 A2 Eb3', .17, a=1.2).chord(6.4, 4.6, 'D4 Eb4', .07, choir, 1, a=1.4)
    c.tune([(6.6, 'A4'), (7.4, 'D5'), (8.2, 'Eb5')], .3, bell, d=3, bright=.5)
    return c.render(.16)

# ── The Game Master before his fight, and the Mistgate ─────────────────────────────────────────
def dark1():
    c = Clip(4, 3.6)
    for i in range(3): c.add(.2 + i * .22, sweep(.35, [(0, 1600, 1), (.35, 300, 0)]), .5, .8 - i * .3, .4)
    c.add(.5, riser(.72, 60, 240), .4).add(1.2, boom(2.6, 160, 29, 1.2), 1.2, 0, .6)
    c.chord(1.2, 3.6, 'D1 D2 A2 Eb3', .3, brass, .6, bright=1100).chord(1.2, 3.6, 'D2 D3 Eb3', .2, a=.05).add(1.2, bell(hz('D2'), 3.6), .5, 0, .8)
    return c.render(.2)
def dark2():
    c = Clip(3.4, 3.6)
    c.add(0, growl(4.1), .8, 0, .5).chord(0, 4.1, 'D2 Ab2 D3 Eb3', .24, a=1.4).chord(.2, 3.9, 'D3 Eb3 Ab3 D4', .16, choir, .9, a=1.4)
    c.add(0, sweep(4.1, [(0, 200, .1), (2, 900, .9), (4.1, 500, .4)], .8), .34)
    for i in range(5): c.add(.3 + i * .6, drum(.8, 46), .4 + .12 * i, 0, .5)
    return c.render(.2)
def dark3():         # under the hood
    c = Clip(8, 3.8)
    c.add(.05, boom(2.6, 100, 30, .4), .8, 0, .7).chord(0, 8.8, 'D2 A2 Eb3', .2, a=.3).chord(.4, 8.3, 'D4 Eb4 A4', .1, choir, 1, a=1)
    t = T(8.3); c.add(.5, (np.sin(2 * np.pi * 220 * t) + .5 * np.sin(2 * np.pi * 330.7 * t) + .4 * np.sin(2 * np.pi * 441 * t)) * curve(8.3, [(0, 0), (1.4, 1), (7.4, .9), (8.3, 0)]) * (.8 + .2 * np.sin(4 * t)), .14, 0, .8)
    for s in (.95, 1.95, 2.9, 3.85, 4.75, 5.6, 6.4, 7.1): c.add(s, heartbeat(), .8)
    c.add(6, riser(1.95, 80, 330), .34)
    return c.render(.18)
def veil():
    c = Clip(8.5, 3.8)
    c.chord(0, 3.4, 'D2 A2 E3', .2, a=1.4, r=.15).add(.6, riser(2.75, 73, 440), .3).add(.8, sweep(2.6, [(0, 300, 0), (2.5, 4000, 1), (2.6, 4000, 0)]), .28)
    for i in range(12): c.add(1.1 + i * .185, bell(hz('D4 F4 A4 C5 D5 E5 F5 A5 C6 D6 E6 F6'.split()[i]), 2, .7), .2, i / 5.5 - 1, .8)
    c.add(3.4, boom(3, 140, 36, .8), 1)
    c.chord(3.4, 3, 'D2 A2 D3 F#3 A3 D4', .18, a=.04, bright=2600).chord(5.9, 3.4, 'G2 D3 G3 B3 D4', .18, a=.5)
    c.chord(3.4, 5.8, 'D4 F#4 A4', .12, choir, .9, a=.2)
    c.chord(3.4, 1.6, 'D3 A3 D4', .24, brass, .6).chord(5, 3.4, 'D3 G3 B3', .2, brass, .6)
    c.tune([(3.8, 'A4'), (4.4, 'D5'), (5.0, 'F#5'), (5.9, 'B5'), (6.8, 'A5')], .32, bell, d=3, bright=.6)
    return c.render(.17)

# ── The ending: planting the staff ────────────────────────────────────────────
def ending1():       # the offer
    c = Clip(13.4, 5)
    c.add(0, wind(14.2, 120, 500), .2).add(0, crackle(14.2, 8), .16, -.5).add(0, crackle(14.2, 8), .16, .5)
    c.chord(0, 6.4, 'D2 A2 F3', .2, a=2).chord(5.8, 8.2, 'Bb1 F2 D3', .2, a=1.6).chord(.6, 5.6, 'D4 A4', .07, choir, 1, a=2)
    c.tune([(1.4, 'A4'), (2.6, 'D5'), (3.8, 'F5'), (6.2, 'E5'), (7.4, 'C5'), (8.6, 'A4')], .28, bell, d=3.4, bright=.4)
    c.steps(11.3, 13.4, 2.6, 'stone', .4, .9)
    return c.render(.11)
def ending2():       # the planting, 4.6 s in
    c = Clip(8.6, 4)
    c.add(0, wind(9.4, 240, 900), .2).steps(0, 2.6, 2.6, 'grass', .36)
    c.chord(0, 4.7, 'G2 D3 Bb3', .2, a=1, r=.2).chord(2.4, 2.25, 'A2 E3 A3 C#4', .16, a=1.8, r=.1)
    for i in range(9): c.add(.1 + i * .5, tick(i % 2 == 0), .2, .4 if i % 2 else -.4, .9)       # the dial, until the staff goes in
    c.add(3.1, riser(1.4, 110, 330), .2).add(4.6, thud(), 1.2).add(4.6, wood(150, .5), .8).add(4.6, boom(3.2, 130, 32, .9), 1, 0, .6)
    c.add(4.7, sweep(2.6, [(0, 2600, .8), (2.6, 300, 0)], .7), .22)
    c.chord(4.6, 3, 'D2 A2 D3', .22, a=.05, r=2).chord(4.6, 4, 'D4 A4', .12, choir, 1, a=.2, r=2.5)
    for i in range(6): c.add(5.2 + i * .34, bell(hz('D6 A5 F5 D5 A4 D4'.split()[i]), 2.4, .5), .13, i / 3 - .8, .9)
    c.add(6.8, creak(.9), .2, .2, .8).add(7.6, creak(1), .24, -.2, .8)
    return c.render(.13)
def ending3():       # the tree grows, the dial breaks at 4 s, morning from 6.4 s
    c = Clip(14.4, 4)
    c.add(.8, filt(noise(9), 40, 230) * env(9, 1.5, 4), .5)
    for k in range(14): c.add(.9 + k * .62, creak(.5 + .3 * rng.random()), .2, np.sin(k * 2) * .7, .5)
    c.chord(.6, 3.7, 'D2 A2 D3 F3', .2, a=1.2).chord(4, 2.8, 'Bb1 F2 D3 F3 Bb3', .22, a=.4).chord(6.4, 2.8, 'G1 G2 D3 G3 B3', .22, a=.6).chord(8.8, 6.4, 'D2 A2 D3 F#3 A3 D4', .24, a=.7, bright=2300)
    c.chord(6.4, 2.7, 'D4 G4 B4', .12, choir, .9).chord(8.8, 6.4, 'D4 F#4 A4 D5', .14, choir, .9)
    c.add(4, boom(2.6, 110, 36, .5), .6, 0, .7)
    for k in range(18): c.add(4 + k * .13 * (1 + rng.random() * .3), bell(hz('D6 F6 A6 C7 E7 A5'.split()[k % 6]) * (.98 + .04 * rng.random()), 1.5, 1.7), .15, rng.random() * 1.8 - .9, .9)
    for i in range(24): c.add(1.4 + i * .36, harp(hz('D3 F3 A3 D4 F4 A4 C5 D5 G3 B3 D4 G4 B4 D5 G5 B5 D4 F#4 A4 D5 F#5 A5 D6 F#6'.split()[i]), 2.4), .3, np.sin(i) * .6, .6)
    for k in range(40): c.add(6 + rng.random() * 6, filt(noise(.12), 2200, 6500) * np.exp(-T(.12) * 36), .16, rng.random() * 1.6 - .8, .3)
    for k in range(12): c.add(8.6 + k * .46, whistle(.12, 2600 + 900 * rng.random(), 3600 + 600 * rng.random()), .22, rng.random() * 1.6 - .8, .6)   # birds
    for i in range(6): c.add(9.4 + i * .35, bell(hz('A5 B5 D6 E6 F#6 A6'.split()[i]), 2.4, .6), .2, i / 3 - .8, .8)
    return c.render(.15)
def ending4():       # everyone takes a staff
    c = Clip(14.6, 3)
    c.add(0, wind(15.4, 260, 900), .1).add(0, murmur(15.4), .14).steps(0, 14.6, 4.1, 'grass', .16)
    for k in range(16): c.add(rng.random() * 13, whistle(.12, 2600 + 900 * rng.random(), 3600 + 600 * rng.random()), .15, rng.random() * 1.6 - .8, .6)
    for b, ch in enumerate(('D3 A3 D4 F#4', 'G2 D3 G3 B3', 'A2 E3 A3 C#4', 'B2 F#3 B3 D4', 'G2 D3 G3 B3', 'A2 E3 A3 C#4', 'B2 F#3 B3 D4', 'G2 D3 G3 B3')):
        ns = ch.split()
        for i in range(8): c.add(b * 1.7 + i * .2125, plucked(hz(ns[(0, 1, 2, 3, 2, 1, 2, 1)[i]])), .32, .3 - .1 * i, .4)
        c.chord(b * 1.7, 2.1 if b < 7 else 3, ' '.join(ns[:3]), .1, a=.3)
    c.tune([(1, 'A4'), (1.85, 'D5'), (2.7, 'F#5'), (3.6, 'G5'), (4.5, 'F#5'), (5.3, 'E5'), (6.6, 'D5'), (7.4, 'F#5'), (8.3, 'B5'), (9.2, 'A5'), (10.4, 'E5'), (11.2, 'F#5')], .3, celesta)
    for i, at in enumerate((3, 4.1, 5.2, 7.4, 10.6)):       # one chime for each staff
        c.add(at + .6, wood(480 + i * 60, .25), .35, 0, .3)
        for j, n in enumerate((('D5', 'A5', 'D6'), ('G5', 'B5', 'D6'), ('A5', 'C#6', 'E6'), ('B5', 'D6', 'F#6'), ('D6', 'G6', 'B6'))[i]): c.add(at + .6 + j * .07, bell(hz(n), 2.4, .8), .24, i / 2 - 1, .8)
    return c.render(.14)
def ending5():       # the last one, taken at 8.2 s
    c = Clip(15.8, 4)
    c.add(0, wind(16.6, 260, 900), .12).steps(5, 6.8, 2.6, 'grass', .34)
    c.chord(0, 3.2, 'G2 D3 B3', .18, a=.4).chord(2.8, 2.8, 'E2 B2 G3', .18, a=.8).chord(5.2, 3.1, 'A2 E3 G3 C#4', .2, a=1.2, r=.2).tune([(.6, 'B4'), (1.4, 'D5'), (2.2, 'G5'), (3.2, 'F#5'), (4, 'E5')], .26, bell, d=3, bright=.5).add(7.2, riser(1, 146, 440), .16)
    c.add(8.2, boom(2.6, 130, 40), .6)
    c.chord(8.2, 3, 'D2 A2 D3 F#3 A3 D4', .22, a=.05, bright=2600).chord(10.8, 2.6, 'G2 D3 G3 B3 D4', .2, a=.6).chord(13, 3.6, 'D2 A2 D3 F#3 A3 D4', .22, a=.7, r=2.4, bright=2400)
    c.chord(8.2, 3, 'D4 F#4 A4', .13, choir, .9, a=.2).chord(10.8, 2.6, 'D4 G4 B4', .12, choir, .9).chord(13, 3.6, 'D4 F#4 A4 D5', .14, choir, .9)
    c.chord(8.2, 1.6, 'D3 A3 D4', .2, brass, .6)
    for i, n in enumerate('D4 F#4 A4 D5 F#5 A5 D6 F#6 A6'.split()): c.add(8.2 + i * .07, harp(hz(n), 2.6), .4, i / 8 - .5, .7)
    c.tune([(9.2, 'A4'), (9.9, 'D5'), (10.8, 'B5'), (11.7, 'A5'), (13, 'D6'), (13.9, 'A5'), (14.7, 'D6')], .3, bell, d=3, bright=.5)
    for k in range(8): c.add(8 + rng.random() * 7, whistle(.12, 2600 + 900 * rng.random(), 3600 + 600 * rng.random()), .15, rng.random() * 1.6 - .8, .6)
    return c.render(.15)

# ── After each leader: 1 = first win, 2 = the next, 3 = once the loop is broken ──
def chalk(d=.4):
    t = T(d); return (filt(noise(d), 1600, 6500) * .7 + .25 * np.sin(2 * np.pi * 2150 * t + 3 * np.sin(2 * np.pi * 31 * t))) * env(d, .03, .06) * (.6 + .4 * rng.random(len(t)))
def rise(c, kind):       # the leader gets up
    return c.add(.1, thud(), .5).add(.4, step(kind), .4, .3).add(.75, step(kind), .4, .4)
def birds(c, a, b, n):
    for _ in range(n): c.add(a + rng.random() * (b - a), whistle(.12, 2600 + 900 * rng.random(), 3600 + 600 * rng.random()), .15, rng.random() * 1.6 - .8, .6)
    return c
def fire1():             # cut to the wall at 3.7 s
    c = rise(Clip(12.8, 4), 'stone').add(0, crackle(13.6, 12), .3, -.6).add(0, crackle(13.6, 12), .3, .6)
    c.chord(0, 3.9, 'D2 A2 F3', .18, a=.8).chord(3.7, 5.6, 'Bb1 F2 D3', .2, a=.8).chord(9.1, 4.4, 'G1 D2 Bb2 C#3', .2, a=1)
    for i in range(20): c.add(3.8 + i * .26, tick(i % 2 == 0), .1, .4 if i % 2 else -.4, .9)
    c.tune([(4, 'D5'), (5, 'F5'), (6, 'A4'), (7.2, 'D5'), (9.3, 'C#5'), (10.4, 'A4')], .24, bell, d=3, bright=.4)
    return c.render(.12)
def fire2():             # cut at 4.75 s, the mark is drawn at 8.7 s
    c = rise(Clip(10, 4), 'stone').add(0, crackle(10.8, 12), .3, -.6).add(0, crackle(10.8, 12), .3, .6)
    c.chord(0, 2.6, 'D2 A2 F3', .18, a=.8, r=.2).chord(2.6, 2.3, 'D2 G#2', .18, a=.8).chord(4.75, 6, 'Bb1 F2 C#3', .2, a=.8)
    c.tune([(1.8, 'A4'), (2.2, 'G#4'), (4.8, 'D5'), (6, 'C#5'), (7.2, 'A4'), (9.1, 'G#4')], .26, bell, d=3, bright=.4).add(8.7, chalk(.42), .9, -.1, .3)
    return c.render(.12)
def fire3():             # cut at 3.7 s, the mark is drawn at 6.4 s
    c = rise(Clip(12.4, 3), 'stone').add(0, crackle(13.2, 12), .26, -.6).add(0, crackle(13.2, 12), .26, .6)
    c.chord(0, 3.9, 'D2 A2 F#3', .18, a=.6).chord(3.7, 3.4, 'G2 D3 B3', .18, a=.6).chord(7, 6, 'D2 A2 D3 F#3 A3', .22, a=.4, bright=2300)
    c.add(6.4, chalk(.7), .9, 0, .3).chord(7.1, 1.3, 'D3 F#3 A3', .16, brass, .6).chord(8.4, 2.4, 'G3 B3 D4', .16, brass, .6)
    c.tune([(4, 'D5'), (4.6, 'F#5'), (5.2, 'A5'), (7.2, 'D5'), (7.6, 'F#5'), (8, 'A5'), (8.5, 'B5'), (9.4, 'A5'), (10.6, 'D6')], .3, celesta)
    return c.render(.13)
def lightning1():        # cut to the bell at 5.8 s
    c = rise(Clip(10.4, 5), 'stone').add(0, wind(11.2, 200, 900), .24).add(2.75, zap(.4), .14, .5, .8).add(5.45, zap(.3), .1, -.6, .8)
    c.chord(0, 5.9, 'E2 B2 G3', .18, a=1).chord(5.8, 5.4, 'C2 G2 E3', .2, a=.7).chord(5.8, 5.4, 'E4 B4', .08, choir, 1)
    for i, at in enumerate((6.3, 7.4, 8.4, 9.5)): c.add(at, bell(hz('E4'), 4, .9), .34 - .03 * i, .2 if i % 2 else -.2, 1)
    c.tune([(1.2, 'B4'), (2.4, 'E5'), (3.6, 'G5'), (4.6, 'F#5')], .22, celesta)
    return c.render(.12)
def lightning2():        # cut at 6.1 s, the bolt lands at 6.9 s
    c = rise(Clip(9.6, 4), 'stone').add(0, wind(10.4, 200, 900), .24)
    c.chord(0, 6.2, 'E2 B2 G3', .18, a=1, r=.2).chord(6.9, 3.4, 'C2 G2 D#3', .2, a=.1).add(5.7, riser(1.2, 130, 420), .16)
    for i in range(12): c.add(.6 + i * .5, tick(i % 2 == 0), .12, .4 if i % 2 else -.4, .9)
    c.add(6.5, step('stone'), .6).add(6.72, step('stone'), .6, -.3).add(6.9, zap(.8), .8, .2, .6).add(6.9, boom(2.6, 140, 38, 1), 1, .1, .6).add(7, crackle(1.8, 22), .3, .2)
    c.tune([(1.2, 'B4'), (2.4, 'E5'), (3.6, 'G5'), (4.8, 'F#5'), (8.2, 'D#5')], .22, celesta)
    return c.render(.12)
def lightning3():        # cut at 3.5 s
    c = birds(rise(Clip(8, 3), 'stone').add(0, wind(8.8, 260, 900), .12), .5, 7.5, 14)
    c.chord(0, 3.7, 'G2 D3 B3', .18, a=.5).chord(3.5, 5.2, 'C2 G2 E3 G3 B3', .2, a=.6, bright=2200)
    c.tune([(.8, 'D5'), (1.6, 'G5'), (2.6, 'B5'), (3.6, 'E5'), (4.4, 'G5'), (5.2, 'B5'), (6.4, 'D6')], .28, celesta).add(6.9, creak(.5), .14, .2)
    return c.render(.12)
def nature1():           # cut to the pot at 4.45 s
    c = rise(Clip(10, 4), 'grass').add(0, crickets(10.8), .2).add(0, wind(10.8, 220, 700), .12)
    c.chord(0, 4.6, 'A2 E3 C4', .16, a=.9).chord(4.45, 3, 'F2 C3 A3', .17, a=.8).chord(7.2, 3.6, 'D2 A2 F3', .18, a=.8)
    for i, n in enumerate('A3 E4 A4 C5 B4 A4 E4 C4 F3 C4 F4 A4 G4 F4 D3 A3 D4 F4 E4 D4'.split()): c.add(.8 + i * .44, harp(hz(n), 2.4), .3, np.sin(i) * .5, .6)
    return c.render(.11)
def nature2():           # cut at 4.15 s, the seedling leans until 6.8 s
    c = rise(Clip(8.8, 4), 'grass').add(0, crickets(9.6), .2).add(0, wind(9.6, 220, 700), .12)
    c.chord(0, 4.3, 'A2 E3 C4', .16, a=.9).chord(4.15, 5.4, 'F2 C3 A3 E4', .17, a=.8).chord(4.6, 5, 'A4 E5', .08, choir, 1, a=1)
    for i, n in enumerate('A3 E4 A4 C5 B4 A4 E4 C4'.split()): c.add(.8 + i * .42, harp(hz(n), 2.4), .3, np.sin(i) * .5, .6)
    c.add(4.6, creak(1.6), .14, 0, .6).tune([(4.8, 'E5'), (5.4, 'A5'), (6, 'B5'), (6.8, 'E6')], .24, bell, d=3, bright=.5)
    return c.render(.11)
def nature3():           # cut at 2.9 s
    c = birds(rise(Clip(8.8, 3), 'grass').add(0, wind(9.6, 260, 900), .08), .3, 8.4, 18)
    c.chord(0, 3.1, 'D2 A2 F#3', .16, a=.5).chord(2.9, 2.9, 'G2 D3 B3', .18, a=.4).chord(5.6, 4, 'D2 A2 D3 F#3 A3', .2, a=.6, bright=2300)
    for i, n in enumerate('D4 F#4 A4 D5 F#5 G4 B4 D5 G5 B5 A5 D4 A4 D5 F#5 A5 D6'.split()): c.add(.8 + i * .4, harp(hz(n), 2.4), .32, np.sin(i) * .5, .6)
    c.add(2.95, bell(hz('D6'), 2.6, .7), .3, 0, .8).add(3.05, bell(hz('A6'), 2.6, .7), .2, .1, .8)
    return c.render(.12)
def air1():              # cut to the signpost at 7.6 s
    c = rise(Clip(11.4, 4), 'stone').add(0, wind(12.2, 240, 1200), .42)
    c.chord(0, 5, 'E2 B2 F#3', .16, a=1).chord(4.9, 2.9, 'C2 G2 E3', .17, a=.8, r=.3).chord(7.6, 4.4, 'A1 E2 C3', .16, a=.8)
    c.tune([(1, 'B4'), (1.8, 'E5'), (2.6, 'F#5'), (3.4, 'B5'), (4.6, 'E6'), (5.5, 'B5'), (6, 'F#5'), (6.5, 'E5'), (7, 'B4')], .26, celesta).add(7.65, creak(.7), .3, .1).add(8.4, plucked(hz('A3')), .4).add(9.6, creak(.6), .2, .2)
    return c.render(.12)
def air2():              # cut to the castle at 4.55 s, the shutters close at 6.7 s
    c = rise(Clip(9.4, 5), 'stone').add(0, wind(10.2, 240, 1200), .4).add(1, sweep(3, [(0, 700, 0), (1.5, 1800, .8), (3, 600, 0)], .25), .2, -.5, .8)
    c.chord(0, 4.7, 'E2 B2 G3', .16, a=1, r=.2).chord(4.55, 2.2, 'C2 G2 D#3', .2, a=.3, r=.05).chord(4.55, 2.2, 'G4 D#5', .1, choir, 1, a=.4, r=.1).chord(7.2, 3, 'C1 C2', .2, a=1)
    c.add(6.55, creak(.3), .3).add(6.92, wood(170, .4), 1, 0, 1).add(6.94, boom(1.8, 90, 40, .5), .7, 0, 1)
    return c.render(.12)
def air3():              # gone at 7.2 s
    c = birds(rise(Clip(11.4, 3), 'stone').add(0, wind(12.2, 300, 1300), .28), .5, 10.5, 10)
    c.chord(0, 4.9, 'D2 A2 F#3', .17, a=.6).chord(4.7, 2.6, 'G2 D3 B3', .17, a=.6).chord(7.1, 5, 'D2 A2 D3 F#3 A3', .22, a=.3, bright=2500).chord(7.1, 5, 'D4 F#4 A4', .1, choir, .9)
    c.add(6.1, sweep(1.8, [(0, 300, 0), (.9, 2600, 1), (1.8, 900, 0)], .4), .6, .3, .5)
    c.tune([(1, 'D5'), (1.7, 'F#5'), (2.4, 'A5'), (3.4, 'D6'), (5, 'B5'), (5.7, 'G5'), (7.2, 'A5'), (7.7, 'D6'), (8.2, 'F#6'), (9.4, 'E6'), (10.2, 'D6')], .28, celesta)
    return c.render(.13)

CLIPS = {'opening_1': opening1, 'opening_2': opening2, 'opening_3': opening3, 'opening_4': opening4,
         'opening_5': opening5, 'opening_6': opening6, 'opening_7': opening7, 'opening_8': opening8,
         'throne_1': throne1, 'throne_2': throne2, 'throne_3': throne3, 'throne_4': throne4, 'throne_5': throne5, 'throne_6': throne6,
         'dark_1': dark1, 'dark_2': dark2, 'dark_3': dark3, 'veil': veil,
         'ending_1': ending1, 'ending_2': ending2, 'ending_3': ending3, 'ending_4': ending4, 'ending_5': ending5,
         'fire_1': fire1, 'fire_2': fire2, 'fire_3': fire3, 'lightning_1': lightning1, 'lightning_2': lightning2, 'lightning_3': lightning3,
         'nature_1': nature1, 'nature_2': nature2, 'nature_3': nature3, 'air_1': air1, 'air_2': air2, 'air_3': air3}

if __name__ == '__main__':
    for name in sys.argv[1:] or CLIPS:
        x = speak(CLIPS[name](), name)
        out = os.path.join(ROOT, 'audio', f'cut_{name}.mp3')
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-b:a', '112k', out],
                       input=x.T.astype('<f4').tobytes(), check=True)
        shutil.copy(out, os.path.join(ROOT, 'godot', 'audio'))
        print(f'{name:10s} {x.shape[1] / SR:5.1f}s  peak {abs(x).max():.2f}  rms {np.sqrt((x ** 2).mean()):.3f}  {os.path.getsize(out) // 1024} KB', flush=True)
