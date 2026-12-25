# four round, billowing clouds on one picture (2x2), white with soft shade below; the game tints them as fire, smoke or dust
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, zoom
N = 256; out = np.zeros((N * 2, N * 2, 4))
def noise(rng, cells):
    a = zoom(rng.random((cells + 3, cells + 3)), N / cells, order=3)[:N, :N]; return a - a.mean()
for k in range(4):
    rng = np.random.default_rng(20 + k); y, x = np.mgrid[0:N, 0:N] / N * 2 - 1.
    height = np.zeros((N, N)); height[:] = -1.
    balls = [(0, 0, .56)] + [(np.cos(a) * r, np.sin(a) * r, s) for a, r, s in zip(np.arange(9) / 9 * 6.283 + rng.random(9) * .5, rng.uniform(.3, .46, 9), rng.uniform(.26, .38, 9))]
    for bx, by, r in balls: # billows: many overlapping balls
        d = r * r - (x - bx) ** 2 - (y - by) ** 2; height = np.maximum(height, np.where(d > 0, np.sqrt(np.maximum(d, 0)), -.4))
    height = gaussian_filter(height, 5) + noise(rng, 7) * .13 + noise(rng, 15) * .07
    alpha = np.clip((height + .02) / .52, 0, 1); alpha = gaussian_filter(alpha * alpha * (3 - 2 * alpha), 3)
    alpha *= np.clip((.97 - np.hypot(x, y)) / .22, 0, 1)
    gy, gx = np.gradient(gaussian_filter(height, 3)); light = np.clip(.88 - gy * 7 - gx * 3, .58, 1.)
    j, i = divmod(k, 2); t = out[j * N:(j + 1) * N, i * N:(i + 1) * N]; t[..., :3] = light[..., None]; t[..., 3] = alpha
im = Image.fromarray((np.clip(out, 0, 1) * 255).astype('uint8'), 'RGBA').resize((256, 256), Image.LANCZOS); im.save(sys.argv[1])
