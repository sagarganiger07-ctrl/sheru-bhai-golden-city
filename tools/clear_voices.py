"""Makes the spoken lines easier to understand: less boom, more of the 2 to 5 kHz range that carries the words, all equally loud.
Usage: python clear_voices.py IN_FOLDER OUT_FOLDER"""
import sys, glob, os, numpy as np, soundfile as sf
from scipy.signal import butter, sosfiltfilt
for f in sorted(glob.glob(sys.argv[1] + "/*.wav")):
    x, r = sf.read(f); S = lambda b, k: butter(2, b, k, fs=r, output="sos")
    x = sosfiltfilt(S(120, "high"), x); x = x + 1.1 * sosfiltfilt(S([1900, 5200], "band"), x)
    n = int(.03 * r); e = np.sqrt(np.convolve(x ** 2, np.ones(n) / n, "same")) + 1e-6; k = max(e) * .35 # quiet syllables come up
    x = x * np.minimum(2.2, (k / np.minimum(e, k)) ** .45) * (e > max(e) * .015)
    n = int(.4 * r); lv = 10 * np.log10(np.convolve(x ** 2, np.ones(n) / n, "same").max()); x = x * 10 ** ((-11 - lv) / 20)
    m = .95; x = np.where(abs(x) < .6, x, np.sign(x) * (.6 + (m - .6) * np.tanh((abs(x) - .6) / (m - .6))))
    sf.write(sys.argv[2] + "/" + os.path.basename(f), x, r, subtype="PCM_16")
