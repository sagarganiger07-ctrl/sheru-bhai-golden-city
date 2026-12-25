"""Makes the game sounds in audio/ from real recordings, all free to use (CC0, see audio/CREDITS.md).
Usage: python make_sounds.py PACK KENNEY_RACING OUT
PACK is public/sounds of the npm package game-sound-effects, KENNEY_RACING is KenneyNL/Starter-Kit-Racing."""
import sys, numpy as np, soundfile as sf
from scipy.signal import butter, sosfiltfilt, resample_poly, fftconvolve
from math import gcd
P, K, OUT = sys.argv[1] + "/", sys.argv[2] + "/audio/", sys.argv[3] + "/"
R = 44100; rng = np.random.default_rng(7)
def load(n, a=0., b=None):
    x, r = sf.read(K + n if n.endswith(".ogg") else P + n + ".mp3"); x = x if x.ndim == 1 else x.mean(1)
    if r != R: g = gcd(r, R); x = resample_poly(x, R // g, r // g)
    return x[int(a * R):None if b is None else int(b * R)].copy()
def low(x, f, o=2): return sosfiltfilt(butter(o, f, fs=R, output="sos"), x)
def high(x, f, o=2): return sosfiltfilt(butter(o, f, "high", fs=R, output="sos"), x)
def pitch(x, k): n = int(len(x) / k); return np.interp(np.arange(n) * k, np.arange(len(x)), x)
def fade(x, i=.002, o=.05):
    i, o = max(1, int(i * R)), min(len(x) // 2, int(o * R)); x[:i] *= np.linspace(0, 1, i); x[-o:] *= np.linspace(1, 0, o) ** 2; return x
def mix(*L):
    n = max(int(t * R) + len(x) for x, t, g in L); y = np.zeros(n)
    for x, t, g in L: i = int(t * R); y[i:i + len(x)] += x * g / (abs(x).max() + 1e-9)
    return y
def air(x, wet=.12, t=.5, f=2500): # the echo of an open street
    n = int(t * R); h = low(rng.standard_normal(n), f) * np.exp(-np.arange(n) / R * 6.9 / t); h[:int(.012 * R)] = 0; w = fftconvolve(x, h)
    y = np.zeros(len(w)); y[:len(x)] = x; return y + w * wet * abs(x).max() / abs(w).max()
def loud(x): # level of the loudest tenth of a second, as heard: low rumble counts less
    y = high(x, 180, 1); n = int(.1 * R); e = np.convolve(y ** 2, np.ones(min(n, len(y))) / n, "same"); return 10 * np.log10(e.max() + 1e-12)
def save(n, x, db, top=.89, r=R):
    x = x - x.mean(); x = x * 10 ** ((db - loud(x)) / 20); m = abs(x).max()
    if m > top: x = np.tanh(x / top * .9) * top if m < top * 2 else np.tanh(x / m * 1.8) / np.tanh(1.8) * top
    if r != R: x = resample_poly(low(x, r * .45, 4), 1, R // r)
    sf.write(OUT + n + ".wav", x, r, subtype="PCM_16")
def loop(x, s): # the end melts into the start, so the join cannot be heard
    c = int(s * R); t = np.linspace(0, np.pi / 2, c); y = x[:-c].copy(); y[:c] = y[:c] * np.sin(t) + x[-c:] * np.cos(t); return y
def even(x, s=.4): # takes out slow swells
    n = int(s * R); e = np.sqrt(fftconvolve(np.pad(x ** 2, n, "reflect"), np.ones(n) / n, "same")[n:-n].clip(1e-9)); return x / e

rp, im, og, sc = "rpg-audio/", "impact-sounds/", "opengameart/", "sci-fi-sounds/"
# footsteps: leather shoes on stone, grass, wooden floor, shallow water
for i, n in enumerate("00 01 02 05 08".split()): save(f"step_stone{i}", fade(low(load(rp + "footstep" + n, 0, .24), 4200)), -21)
for i in range(5): save(f"step_grass{i}", fade(low(mix((load(im + f"footstep_grass_00{i}", 0, .26), 0, 1), (load(og + f"leaves-{i+1}", .1, .3), .01, .12)), 3800), .003, .12), -23)
for i, n in enumerate("04 06 09 07 03".split()): save(f"step_wood{i}", fade(low(mix((load(im + f"footstep_wood_00{i}", 0, .2), 0, 1), (load(rp + "footstep" + n, 0, .22), 0, .7)), 3000)), -21)
for i, (n, a, b) in enumerate([("splash-1", .02, .3), ("splash-4", 0, .3), ("splash-2", 0, .32), ("swim-1", .19, .45), ("swim-1", .48, .85)]): save(f"step_water{i}", fade(low(load(og + n, a, b), 3500), .008, .14), -22)
cloth = lambda n, a=0, b=None: low(load(rp + n, a, b), 5000)
save("jump", fade(mix((low(load(rp + "footstep07", 0, .2), 3000), 0, .8), (cloth("cloth3", 0, .35), .03, .7)), .002, .12), -22)
save("land", fade(mix((load(im + "impactSoft_medium_001"), 0, .9), (low(load(rp + "footstep01"), 3500), .0, .8), (low(load(rp + "footstep08"), 3500), .045, .5), (cloth("cloth2"), .03, .35))), -19)
save("sit", fade(mix((cloth("cloth1"), 0, .8), (load(im + "impactSoft_medium_003"), .16, .5)), .01, .15), -23)
save("thud", fade(mix((load(im + "impactPunch_heavy_001"), 0, 1), (load(im + "impactSoft_heavy_001"), 0, .8))), -17)
# guns: recorded shots, each with the echo of the street
shot = lambda n, a, b, k=1., f=7000: fade(low(pitch(load(og + n, a, b), k), f), .0005, .1)
body = lambda k=1.: pitch(load(im + "impactPunch_heavy_002", 0, .3), k)
save("gun", air(mix((shot("gunshot-2", .69, 1.25), 0, 1), (body(1.3), 0, .4)), .16, .6), -15)
save("rifle", air(mix((shot("gunshot-4", .80, 1.15, .95), 0, 1), (body(1.1), 0, .5)), .14, .5), -15)
save("shotgun", air(mix((shot("gunshot-1", 2.04, 3.0, .8, 6000), 0, 1), (body(.8), 0, .7)), .22, .9, 1800), -13)
save("sniper", air(mix((shot("gunshot-3", .68, 1.35, .85), 0, 1), (body(.9), 0, .6)), .28, 1.4, 1800), -13)
save("mini", fade(air(mix((shot("gunshot-4", 1.24, 1.45, 1., 5000), 0, 1), (body(1.4), 0, .5)), .08, .2), .0005, .08), -18)
save("reload", fade(low(load(og + "reload-2", .86, 1.34), 6500)), -23)
save("ping", fade(low(load(im + "impactMetal_light_001"), 6000)), -25)
boom = mix((low(load(sc + "explosionCrunch_002"), 3500), 0, .9), (load(sc + "lowFrequency_explosion_000"), 0, .8), (load(og + "thunder-1", .6, 2.2), .05, .5))
save("boom", fade(air(boom, .15, 1.2, 1200), .001, .6), -12)
crackle = high(load(og + "campfire-1", 1, 2.6), 1500) * np.exp(-np.linspace(0, 4, int(1.6 * R)))
save("firework", fade(mix((low(pitch(load(sc + "explosionCrunch_000"), 1.3), 1500), 0, 1), (low(crackle, 6000), .12, .3)), .002, .5), -20)
save("crash", fade(low(load(og + "car_crash-1"), 6000)), -16)
save("roar", fade(air(mix((load(og + "roar-3"), 0, 1), (pitch(load(og + "roar-1"), .9), .02, .6)), .15, .8), .01, .5), -13)
save("thunder", fade(load(og + "thunder-1", .4), .02, .8), -15)
save("splash", fade(low(load(og + "splash-3"), 5000), .005, .6), -20)
# small things
save("click", fade(low(load("ui-audio/click3"), 4500), .001, .03), -28)
save("coin", fade(low(mix((load(rp + "handleCoins2"), 0, .8), (load(og + "ding-3", 0, .8), .06, .35)), 6000), .002, .3), -23)
save("ding", fade(low(load(og + "ding-3"), 5000), .002, .5), -22)
save("win", fade(load("music-jingles/jingles_PIZZI10"), .002, .2), -18)
save("whoosh", fade(low(load(og + "whoosh-1", 0, 1.3), 2200), .12, .8), -24)
save("cardoor", fade(mix((low(load(rp + "doorClose_4"), 4000), 0, 1), (load(im + "impactSoft_heavy_002", 0, .35), .07, .8))), -19)
save("horn", fade(low(mix((load(og + "car_horn-1"), 0, 1)), 4500), .003, .12), -18)
# loops
save("engine", loop(low(even(load("engine.ogg"), .22), 3500), .5), -20, r=22050)
save("bike", loop(low(even(load("engine-motorcycle.ogg"), .22), 4000), .5), -20, r=22050)
save("rotor", loop(low(even(load(og + "helicopter-1", 3, 9), 1.), 3000), .6), -20, r=22050)
save("jetloop", loop(low(even(load(og + "airplane-2", 1, 12), 1.), 2500), 1.), -20, r=22050)
w = load(og + "siren-1", 3.4, 6.9); s_ = np.convolve(np.abs(np.diff(np.sign(low(w, 1500)))), np.ones(2205), "same")[::100]; s_ = s_ - s_.mean() # how high it sings
ac = np.correlate(s_, s_, "full")[len(s_):]; T = (np.argmax(ac[int(1. * 441):int(2. * 441)]) + int(1. * 441) + 1) / 441; print("one wail", T, "s"); wails = w[int(.3 * R):int((.33 + T) * R)]
save("siren", loop(low(wails, 2600), .03), -20, r=22050)
save("rain", loop(low(even(load(og + "rain-2", .3, 10.6), 2.), 5500), 1.5), -24, r=22050)
save("river", loop(low(even(load(og + "water_flow-2"), 1.5), 3500), 1.5), -24, r=22050)
save("wind", loop(low(even(load(og + "wind-4", .8, 14), 3.), 1500), 2.), -24, r=22050)
save("birds", loop(low(load(og + "forest-1", .1, 14.8), 6500), 1.5), -24, r=22050)
save("night", loop(low(load(og + "crickets-2", .2, 14.5), 4500), 1.5), -26, r=22050)
save("city", loop(low(even(load(og + "crowd-1", .3, 14.5), 2.), 1100), 2.), -26, r=22050)
