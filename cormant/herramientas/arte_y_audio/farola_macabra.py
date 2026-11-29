"""Acerca la farola del fondo macabro a la del normal (cabeza más baja y algo más pequeña, luz algo más cálida),
conservando su estética (poste en arco, goteo). Parte de fuentes/titulo_macabro_original.png y escribe
fuentes/titulo_macabro_nitido.png (farola encendida) y fuentes/titulo_macabro_apagado_nitido.png (apagada).
Después hay que copiar el resultado a fuentes/ y ejecutar fondo_titulo.py. Requiere opencv, numpy y scipy."""
import os
import cv2
import numpy as np
from scipy.ndimage import gaussian_filter

aqui = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(aqui, "fuentes", "titulo_macabro_original.png")).astype(np.float32)
H, W = im.shape[:2]
SCALA, BAJA = 0.85, 24          # tamaño de la cabeza y cuánto baja respecto a la escala (cabeza del macabro y≈247 → ≈285 como la normal)
ANCLA = (1157, 340)             # base del tramo trasladado: columna del poste, fila ya recta
x0, x1, y0, y1 = 1120, 1262, 215, 345

sky = im[240:340, 1236:1262].reshape(-1, 3).mean(0)
out = im.copy()
# 1) se borra la farola antigua (por encima del ancla) rellenando con cielo (inpainting sobre una caja oscura)
mask = np.zeros((H, W), np.uint8); mask[y0:300, x0:x1] = 255
base = cv2.inpaint(np.clip(im, 0, 255).astype(np.uint8), mask, 6, cv2.INPAINT_TELEA).astype(np.float32)
m = np.zeros((H, W), np.float32); m[y0:300, x0:x1] = 1; m = gaussian_filter(m, 2.5)
out = im * (1 - m[..., None]) + base * m[..., None]
# 2) la cabeza y el brazo se reducen y bajan, pegados al poste
M = np.array([[SCALA, 0, ANCLA[0] - SCALA * ANCLA[0]], [0, SCALA, ANCLA[1] - SCALA * ANCLA[1] + BAJA]], np.float32)
patch = cv2.warpAffine(im, M, (W, H), flags=cv2.INTER_LANCZOS4, borderMode=cv2.BORDER_REPLICATE)
pm = np.zeros((H, W), np.float32); pm[int(y0 + BAJA + 18):y1 - 30 + BAJA, 1135:x1] = 1; pm = gaussian_filter(pm, 4)
out = out * (1 - pm[..., None]) + patch * pm[..., None]
# 3) luz algo más cálida, como la de la farola normal (BGR)
cal = np.zeros((H, W), np.float32); cal[250:340, 1150:1250] = 1; cal = gaussian_filter(cal, 8)
lum = np.clip((out.mean(2) - sky.mean()) / 120.0, 0, 1) * cal
out[..., 0] *= 1 - 0.18 * lum; out[..., 1] *= 1 - 0.05 * lum
encendida = np.clip(out, 0, 255).astype(np.uint8)
cv2.imwrite(os.path.join(aqui, "fuentes", "titulo_macabro_nitido.png"), encendida)
# 4) versión apagada: se limita al nivel del cielo todo el cono y la cabeza (la posición sube con BAJA)
o = encendida.astype(np.float32)
a = np.zeros((H, W), np.float32); a[240 + BAJA - 8:350 + BAJA, 1150:1246] = 1; a[244 + BAJA - 8:262 + BAJA, 1146:1250] = 1; a = gaussian_filter(a, 5)
ref = o[240:340, 1250:1262].reshape(-1, 3).mean(0)
ap = o * (1 - a[..., None]) + np.minimum(o, ref * 1.05) * a[..., None]
cv2.imwrite(os.path.join(aqui, "fuentes", "titulo_macabro_apagado_nitido.png"), np.clip(ap, 0, 255).astype(np.uint8))
