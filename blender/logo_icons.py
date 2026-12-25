"""Makes every app icon from one square portrait of Sheru Bhai (an AI picture made in Canva, enlarged with ESRGAN).
The portrait came with dark rounded corners: they are filled with the sky and suit next to them, and a little sky is added above the mane.
Usage: python logo_icons.py PORTRAIT.png   (writes brand/, icon.png and splash.png)"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/"
src = np.array(Image.open(sys.argv[1]).convert("RGB").resize((1788, 1788), Image.LANCZOS)).astype(np.float32); n = 1788
def extend(im, ok, left, top, right, bottom, use=None):
    """grows the picture and fills everything unknown smoothly from what is around it (only from the pixels in `use`, if given)"""
    H, W = im.shape[0] + top + bottom, im.shape[1] + left + right
    a = np.zeros((H, W, 3), np.float32); k = np.zeros((H, W), np.float32)
    a[top:top + im.shape[0], left:left + im.shape[1]] = im; k[top:top + im.shape[0], left:left + im.shape[1]] = ok
    out = a * k[..., None]; have = k.copy(); s = 6.
    if use is not None: k[top:top + im.shape[0], left:left + im.shape[1]] *= use
    while (have < 1).any():
        blur = lambda q: np.array(Image.fromarray(gaussian_filter(np.array(Image.fromarray(q.astype(np.float32)).resize((max(2, int(W / s)), max(2, int(H / s))), Image.BOX)), 1.2)).resize((W, H), Image.BICUBIC))
        w = blur(k); c = np.dstack([blur(a[..., i] * k) for i in range(3)]) / np.maximum(w, 1e-4)[..., None]
        t = np.clip((w - .02) / .25, 0, 1) * (1 - have); out += c * t[..., None]; have = np.minimum(1, have + t)
        s *= 1.6
        if s > W / 3: out += c * (1 - have)[..., None]; break
    return out
y, x = np.mgrid[0:n, 0:n].astype(np.float32); R = 330. # everything outside a rounded square is corner frame
dx = np.maximum(np.maximum(R - x, x - (n - 1 - R)), 0); dy = np.maximum(np.maximum(R - y, y - (n - 1 - R)), 0)
ok = np.array(Image.fromarray((np.hypot(dx, dy) < R - 12).astype(np.uint8) * 255).filter(ImageFilter.GaussianBlur(5))).astype(np.float32) / 255
ok = np.clip(ok * 2 - 1, 0, 1); ok[:4] = 0; ok[:, :4] = 0; ok[:, -4:] = 0; ok[-4:] = 0
fur = gaussian_filter((src.min(2) > 95).astype(np.float32), 9); sky = np.where(y < 420, np.clip(1 - fur * 6, 0, 1), 1.) # the sky goes on, not the mane
full = extend(src, ok, 0, 120, 0, 0, sky)[:n]; full += np.random.RandomState(3).normal(0, 1.1, full.shape[:2])[..., None]
full = Image.fromarray(np.clip(full, 0, 255).astype(np.uint8)); N = full.width
def rounded(im):
    m = Image.new("L", (im.width * 2,) * 2, 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width * 2 - 1, im.width * 2 - 1), int(im.width * .45), fill=255)
    o = im.convert("RGBA"); o.putalpha(m.resize(im.size, Image.LANCZOS)); return o
small = lambda im, z: im.resize((z, z), Image.LANCZOS).filter(ImageFilter.UnsharpMask(.7, 60, 1))
big = full.resize((1024, 1024), Image.LANCZOS); os.makedirs(P + "brand", exist_ok=True)
big.save(P + "brand/logo_1024.png"); rounded(big).save(P + "brand/logo_round_1024.png"); small(full, 512).save(P + "brand/icon_512.png")
rounded(small(full, 192)).save(P + "brand/icon_192.png"); rounded(small(full, 256)).save(P + "icon.png"); rounded(small(full, 360)).save(P + "splash.png") # opening screen
# Android cuts its own shape out of the middle two thirds of a 432 picture and may shift it a little: sky, towers and suit go on outside it
z = 300; e = (432 - z) // 2; a = np.array(small(full, z)).astype(np.float32)
bg = extend(a, np.ones((z, z), np.float32), e, e, e, e); Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8)).save(P + "brand/adaptive_bg.png")
Image.new("RGBA", (432, 432), (0, 0, 0, 0)).save(P + "brand/adaptive_fg.png")
# phones with one-colour "themed" icons: the lion alone, sky and towers left out
from scipy.ndimage import label, binary_fill_holes, binary_opening
q = np.array(small(full, 864)).astype(np.float32); lum = q @ np.array([.3, .59, .11]); sat = (q.max(2) - q.min(2)) / np.maximum(q.max(2), 1)
body = binary_opening((lum > 105) & (sat < .5), iterations=3); lab, _ = label(body); body = binary_fill_holes(lab == np.bincount(lab.ravel())[1:].argmax() + 1)
al = np.clip((lum - 70) / 120, 0, 1) ** 1.3 * np.clip(gaussian_filter(body.astype(np.float32), 2) * 2 - .5, 0, 1)
al = Image.fromarray((al * 255).astype(np.uint8)).resize((z, z), Image.LANCZOS); m = Image.new("L", (432, 432), 0); m.paste(al, (e, e))
o = Image.new("RGBA", (432, 432), (255, 255, 255, 0)); o.putalpha(m); o.save(P + "brand/adaptive_mono.png")
