"""python3 sheet.py out.png [size] [zoom] [ids ... or all]   looks at icons on dark cloth"""
import sys, numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
import icons
from paint import Icon
def one(a): n, s = a; i = Icon(s, seed=sum(map(ord, n))); icons.ALL[n](i); return n, i.render()
if __name__ == "__main__":
    out, size, zoom = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); ids = sys.argv[4:]
    if ids and ids[0].startswith("@"): a, b = ids[0][1:].split(":"); ids = list(icons.ALL)[int(a or 0):int(b) if b else None]
    ids = ids or list(icons.ALL)
    with ProcessPoolExecutor(2) as ex: R = list(ex.map(one, [(k, size) for k in ids]))
    c = min(12, len(R)); m = size + 6; im = np.zeros((m * -(-len(R) // c), m * c, 3)); im[:] = (24, 21, 26)
    for k, (n, a) in enumerate(R): y, x = k // c * m + 3, k % c * m + 3; al = a[..., 3:] / 255.; im[y:y + size, x:x + size] = im[y:y + size, x:x + size] * (1 - al) + a[..., :3] * al
    Image.fromarray(im.astype(np.uint8)).resize((im.shape[1] * zoom, im.shape[0] * zoom), 0).save(out)
