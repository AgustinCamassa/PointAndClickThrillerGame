"""Tráiler de presentación de CORMANT (maqueta, NO es gameplay grabado).
Monta con los fondos, sprites y sonidos del proyecto una pieza de ~80 s que emula una partida: inicio, turno de vigilancia,
anomalías y detector, destellos (inmunidad del cuadro y ataque sobrevivido), segunda vida (nivel rojo) y modo 3.
Uso: python3 trailer.py salida.mp4 [segundos_hasta_probar]   (requiere numpy, opencv, Pillow y ffmpeg)."""
import os
import subprocess
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))
F = os.path.join(RAIZ, "assets", "fondos")
SP = os.path.join(RAIZ, "assets", "sprites")
AU = os.path.join(RAIZ, "assets", "audio")
W, H, FPS = 1280, 720, 24
DUR = 82.0
rng = np.random.RandomState(7)
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"


# ---------------------------------------------------------------- carga
_cache = {}


def img(ruta, tam=None, alfa=False):
    k = (ruta, tam, alfa)
    if k not in _cache:
        im = Image.open(ruta).convert("RGBA" if alfa else "RGB")
        if tam is not None:
            im = im.resize(tam, Image.LANCZOS)
        _cache[k] = np.asarray(im, np.float32) / 255.0
    return _cache[k]


def fondo(n):
    return img(os.path.join(F, n + ".png"), (W, H))


def sprite(n, tam=None):
    return img(os.path.join(SP, n + ".png"), tam, True)


def componer(base, rgba, x, y, a=1.0):
    """Pega `rgba` (alto, ancho, 4) sobre `base` en (x, y) con alfa global `a`; admite salirse del cuadro."""
    h, w = rgba.shape[:2]
    x0, y0 = max(0, int(x)), max(0, int(y)); x1, y1 = min(W, int(x)+w), min(H, int(y)+h)
    if x1 <= x0 or y1 <= y0 or a <= 0:
        return base
    r = rgba[y0-int(y):y1-int(y), x0-int(x):x1-int(x)]
    al = (r[..., 3:4])*a
    base[y0:y1, x0:x1] = base[y0:y1, x0:x1]*(1-al)+r[..., :3]*al
    return base


def escalar(rgba, k):
    h, w = rgba.shape[:2]
    return cv2.resize(rgba, (max(1, int(w*k)), max(1, int(h*k))), interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_LINEAR)


# ---------------------------------------------------------------- texto
_fuentes = {}


def fuente(ruta, tam):
    if (ruta, tam) not in _fuentes:
        _fuentes[(ruta, tam)] = ImageFont.truetype(ruta, tam)
    return _fuentes[(ruta, tam)]


_txt = {}


def texto_rgba(texto, tam, ruta=SANS, color=(255, 255, 255), contorno=3, espacio=0, ancho_max=None):
    k = (texto, tam, ruta, color, contorno, espacio, ancho_max)
    if k in _txt:
        return _txt[k]
    f = fuente(ruta, tam)
    lineas = texto.split("\n")
    d0 = ImageDraw.Draw(Image.new("L", (4, 4)))
    def ancho(l):
        return sum(d0.textlength(c, font=f)+espacio for c in l) if espacio else d0.textlength(l, font=f)
    w = int(max(ancho(l) for l in lineas))+contorno*2+8
    lh = int(tam*1.3)
    h = lh*len(lineas)+contorno*2+8
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    for i, l in enumerate(lineas):
        x = (w-ancho(l))/2; y = contorno+4+i*lh
        for c in (l if espacio else [l]):
            d.text((x, y), c, font=f, fill=color+(255,), stroke_width=contorno, stroke_fill=(0, 0, 0, 255))
            x += d.textlength(c, font=f)+espacio
    a = np.asarray(im, np.float32)/255.0
    _txt[k] = a
    return a


def subtitulo(base, texto, a=1.0):
    t = texto_rgba(texto, 22, contorno=3)
    return componer(base, t, (W-t.shape[1])//2, 520, a)


def centrado(base, texto, y, tam=40, ruta=SERIF, color=(255, 255, 255), espacio=0, a=1.0, contorno=2):
    t = texto_rgba(texto, tam, ruta, color, contorno, espacio)
    return componer(base, t, (W-t.shape[1])//2, y, a)


# ---------------------------------------------------------------- efectos
_yy, _xx = np.mgrid[0:H, 0:W].astype(np.float32)
_vig = np.clip(1-(((_xx-W/2)/(W*0.62))**2+((_yy-H/2)/(H*0.7))**2), 0, 1)[..., None]**0.8


def vineta(f, k=1.0):
    return f*(1-k+k*_vig)


def grano(f, k=0.05):
    return np.clip(f+(rng.rand(H, W, 1).astype(np.float32)-0.5)*k, 0, 1)


def estatica(f, k):
    if k <= 0:
        return f
    ruido = rng.rand(H, W, 1).astype(np.float32)*0.9
    bandas = ((np.sin(_yy[:, :1]*0.15+rng.rand()*40) > 0.2)*0.15).astype(np.float32)[..., None]
    return f*(1-k)+(ruido+bandas)*k


def interferencia(f, k):
    """Descoloca franjas horizontales (efecto de imagen que se rompe)."""
    if k <= 0:
        return f
    f = f.copy()
    for _ in range(int(2+8*k)):
        y = rng.randint(0, H-30); h = rng.randint(6, 50); d = rng.randint(-int(60*k)-4, int(60*k)+4)
        f[y:y+h] = np.roll(f[y:y+h], d, axis=1)
    return f


def tinte_rojo(f, k):
    g = f.mean(2, keepdims=True)
    return np.clip(f*(1-k)+np.concatenate([g*1.35+0.04, g*0.35, g*0.3], 2)*k, 0, 1)


def blanco(f, a):
    return f*(1-a)+a


def cam(f, t0, t, zoom=0.04, cx=0.5, cy=0.5):
    """Plano con deriva lenta (zoom y desplazamiento muy suaves)."""
    k = 1+zoom*min(max(t-t0, 0)/6.0, 1)
    M = np.float32([[k, 0, W*cx*(1-k)], [0, k, H*cy*(1-k)]])
    return cv2.warpAffine(f, M, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)


def mezcla(a, b, k):
    return a*(1-k)+b*k


def fundido(f, a):
    return f*np.clip(a, 0, 1)


def rampa(t, a, b):
    return float(np.clip((t-a)/max(b-a, 1e-6), 0, 1))


# ---------------------------------------------------------------- piezas del juego
LED_X = [82+21.6*i for i in range(9)]
LED_Y = 405
LED_COL = [(0.4, 0.82, 0.2)]*4+[(0.85, 0.82, 0.2)]*2+[(0.95, 0.55, 0.15)]+[(0.95, 0.25, 0.15)]*2


def detector(f, t, niveles=0, todos_blancos=False, parpadeo=False, texto="", y_off=0.0, esc=0.56):
    d = sprite("detector")
    d = escalar(d, esc)
    x = W-8-d.shape[1]; y = H-d.shape[0]+y_off
    f = componer(f, d, x, y)
    for i in range(9):
        on = i < niveles
        if not on:
            continue
        if parpadeo and int(t*10) % 2:
            continue
        c = (1, 1, 1) if todos_blancos else LED_COL[i]
        cx = x+LED_X[i]*esc; cy = y+LED_Y*esc
        r = 3.6
        x0, x1, y0, y1 = int(cx-r*2), int(cx+r*2), int(cy-r*2), int(cy+r*2)
        if y0 < 0 or y1 > H:
            continue
        f[y0:y1, x0:x1] = np.clip(f[y0:y1, x0:x1]+np.array(c, np.float32)*0.25, 0, 1)
        f[int(cy-r):int(cy+r), int(cx-r*0.8):int(cx+r*0.8)] = c
    if texto:
        t_ = texto_rgba(texto, 11, MONO, (110, 255, 140), 0)
        f = componer(f, t_, x+int(30*esc/0.56)-4, y+int(470*esc), 0.9)
    return f


def hud_camara(f, t, nombre, n):
    f = componer(f, texto_rgba("CAM 0%d  ·  %s" % (n, nombre), 20, MONO, (230, 230, 230), 2), 18, 14, 0.9)
    if int(t*1.6) % 2 == 0:
        cv2.circle(f, (W-34, 28), 8, (0.1, 0.1, 0.9), -1)
    f = componer(f, texto_rgba("REC", 18, MONO, (230, 230, 230), 2), W-96, 14, 0.9)
    seg = int(t)
    f = componer(f, texto_rgba("02:%02d:%02d" % (seg//60 % 60, seg % 60), 18, MONO, (200, 200, 200), 2), W-150, 52, 0.8)
    return f


def luz_parpadeante(f, t, k=0.25):
    """Fluorescente que parpadea: la imagen baja y sube de brillo con saltos."""
    on = 0.75+0.25*(np.sin(t*37)*np.sin(t*11) > -0.2)
    return f*(1-k+k*on)


# ---------------------------------------------------------------- escenas (devuelven un fotograma)
def titulo_normal(t, lampara_apagada=False):
    f = fondo("titulo").copy()
    return f


def boton(f, texto, y, hover=False, rojo=False):
    x0, x1, y0, y1 = 56, 416, y, y+50
    f[y0:y1, x0:x1] = f[y0:y1, x0:x1]*0.25+np.array([0.14, 0.03, 0.03] if rojo else [0.03, 0.03, 0.05], np.float32)*0.75
    col = np.array([0.95, 0.3, 0.25] if hover and rojo else [0.9, 0.75, 0.6] if hover else [0.55, 0.15, 0.12] if rojo else [0.45, 0.45, 0.5], np.float32)
    f[y0:y0+2, x0:x1] = col; f[y1-2:y1, x0:x1] = col; f[y0:y1, x0:x0+2] = col; f[y0:y1, x1-2:x1] = col
    if texto:
        t_ = texto_rgba(texto, 24, SANS, (240, 230, 225) if not rojo else (220, 90, 80), 0)
        f = componer(f, t_, x0+(360-t_.shape[1])//2, y0+8)
    return f


def menu(f, t0, t, rojo3=False, hover=None):
    a = rampa(t, t0, t0+0.8)
    if a <= 0:
        return f
    g = f.copy()
    g = boton(g, "Nueva partida +" if rojo3 else "Nueva partida", 330, hover == 0, False)
    g = boton(g, "Opciones", 392, hover == 1)
    g = boton(g, "Salir", 454, hover == 2)
    return mezcla(f, g, a)


def constelacion(f, t0, t, completa=True, brillo=1.0):
    pos = [(0.0, 0.0), (3.5, 3.5), (7.15, 3.0), (9.2, 7.2), (13.1, 4.5)]
    pts = [(470+p[0]*17, 34+p[1]*17) for p in pos]
    for i, p in enumerate(pts):
        a = rampa(t, t0+i*0.5, t0+i*0.5+0.8)*brillo
        if a <= 0:
            continue
        cv2.circle(f, (int(p[0]), int(p[1])), 3, (a, a, a), -1, cv2.LINE_AA)
        cv2.line(f, (int(p[0])-14, int(p[1])), (int(p[0])+14, int(p[1])), (0.6*a,)*3, 1, cv2.LINE_AA)
        cv2.line(f, (int(p[0]), int(p[1])-14), (int(p[0]), int(p[1])+14), (0.6*a,)*3, 1, cv2.LINE_AA)
    if completa:
        tl = rampa(t, t0+2.6, t0+5.0)
        tot = sum(np.hypot(pts[i+1][0]-pts[i][0], pts[i+1][1]-pts[i][1]) for i in range(4))
        rec = tot*tl; ac = 0
        for i in range(4):
            seg = np.hypot(pts[i+1][0]-pts[i][0], pts[i+1][1]-pts[i][1])
            u = np.clip((rec-ac)/seg, 0, 1); ac += seg
            if u > 0:
                a = (pts[i][0]+(pts[i+1][0]-pts[i][0])*u, pts[i][1]+(pts[i+1][1]-pts[i][1])*u)
                cv2.line(f, (int(pts[i][0]), int(pts[i][1])), (int(a[0]), int(a[1])), (0.9*brillo,)*3, 1, cv2.LINE_AA)
    return f


# ---- timeline principal ----
def fotograma(t):
    f = None
    # S1: título (0-9)
    if t < 9.0:
        f = fondo("titulo").copy()
        f = cam(f, 0, t, 0.05, 0.6, 0.5)
        f = menu(f, 4.0, t, False, hover=0 if t > 6.3 else None)
        f = constelacion(f, 0, 0, False, 0.0)
        f = fundido(f, rampa(t, 0.0, 2.0))
        if t > 6.8:
            f = blanco(f, 0.5*(1-rampa(t, 6.8, 7.1))*(t < 7.1))
        f = fundido(f, 1-rampa(t, 8.2, 9.0))
        return vineta(grano(f, 0.05), 0.5)
    # S2: turno de vigilancia (9-24)
    if t < 24.0:
        u = t-9.0
        if u < 2.2:
            f = np.zeros((H, W, 3), np.float32)
            f = centrado(f, "CORMANT MEDICAL SYSTEMS", 300, 36, SERIF, (225, 225, 225), 5, rampa(u, 0.2, 0.8)*(1-rampa(u, 1.7, 2.2)))
            f = centrado(f, "TURNO DE NOCHE", 360, 22, SANS, (170, 170, 170), 6, rampa(u, 0.6, 1.2)*(1-rampa(u, 1.7, 2.2)))
            return grano(f, 0.04)
        planos = [("vigilancia", "VIGILANCIA", 1, 2.2), ("recepcion", "RECEPCIÓN", 2, 5.0), ("pasillo", "PASILLO", 3, 8.0),
                  ("oficina", "OFICINA", 4, 11.0), ("laboratorio", "LABORATORIO", 5, 13.4)]
        idx = 0
        for i, p in enumerate(planos):
            if u >= p[3]:
                idx = i
        nombre, etiqueta, n, ini = planos[idx]
        f = cam(fondo(nombre).copy(), ini, u, 0.05, 0.5, 0.5)
        f = luz_parpadeante(f, t, 0.15)
        # ráfaga de estática al cambiar de cámara
        d = u-ini
        if idx > 0 and d < 0.3:
            f = estatica(f, 0.9*(1-d/0.3))
        f = hud_camara(f, t, etiqueta, n)
        if 3.0 < u < 6.4:
            f = subtitulo(f, "Cinco cámaras. Una sola noche.", rampa(u, 3.0, 3.4)*(1-rampa(u, 6.0, 6.4)))
        if u > 9.0:
            f = detector(f, t, 0, y_off=(1-rampa(u, 9.0, 10.0))*380)
            if 10.5 < u < 14.5:
                f = subtitulo(f, "Y un detector que avisa antes de que lo veas.", rampa(u, 10.5, 11.0)*(1-rampa(u, 14.0, 14.5)))
        return vineta(grano(f, 0.05), 0.6)
    # S3: anomalías (24-40)
    if t < 40.0:
        u = t-24.0
        if u < 4.6:
            f = cam(fondo("pasillo").copy(), 0, u, 0.07, 0.5, 0.55)
            f = luz_parpadeante(f, t, 0.2)
            a = rampa(u, 1.2, 1.5)
            m = sprite("mancha_suelo"); m = escalar(m, 1.15)
            f = componer(f, m, 540, 592, a*(0.7+0.3*(int(t*14) % 2)) if u < 2.2 else a)
            niv = 0 if u < 1.4 else (3 if u < 2.6 else 5)
            f = detector(f, t, niv, parpadeo=1.4 < u < 2.4, texto="SEÑAL 01\nMANCHA\nPASILLO" if u > 1.6 else "")
            f = hud_camara(f, t, "PASILLO", 3)
            f = subtitulo(f, "Una mancha donde antes no había nada.", rampa(u, 1.5, 2.0)*(1-rampa(u, 4.0, 4.5)))
        elif u < 8.0:
            v = u-4.6
            base = fondo("pasillo"); alt = fondo("pasillo_alterado")
            k = 1.0 if v > 0.9 else float(int(v*24) % 2)*(v > 0.35)
            f = mezcla(base, alt, k).copy()
            f = cam(f, 0, v, 0.06, 0.5, 0.5)
            f = interferencia(luz_parpadeante(f, t, 0.3), 0.6*(1-rampa(v, 0.0, 1.0)))
            f = detector(f, t, 6, parpadeo=0.0 < v < 1.5, texto="SEÑAL 02\nPASILLO\nALTERADO")
            f = hud_camara(f, t, "PASILLO", 3)
            f = subtitulo(f, "El pasillo ya no es el mismo.", rampa(v, 0.9, 1.4)*(1-rampa(v, 2.9, 3.4)))
        else:
            v = u-8.0
            f = fondo("ventana_recepcion").copy()
            f = cam(f, 0, v, 0.05, 0.5, 0.55)
            f = luz_parpadeante(f, t, 0.25)
            a = rampa(v, 1.0, 2.8)*(0.55+0.45*(np.sin(t*21) > -0.5))
            s = escalar(sprite("entidad_a"), 0.30+0.55*rampa(v, 2.8, 7.0)**2)
            sx = 640-s.shape[1]//2+int(40*np.sin(v*0.8)); sy = int(300-s.shape[0]*0.25+130*rampa(v, 2.8, 7.0))
            f = componer(f, s, sx, sy, a)
            niv = 5+int(4*rampa(v, 1.0, 5.0))
            f = detector(f, t, niv, parpadeo=1.0 < v < 2.0, texto="SEÑAL 03\nSILUETA\nVENTANA" if v > 1.2 else "")
            f = hud_camara(f, t, "RECEPCIÓN", 2)
            f = estatica(f, 0.18*(np.sin(t*17) > 0.6))
            if v < 5.5:
                f = subtitulo(f, "Una silueta en la ventana.", rampa(v, 1.2, 1.7)*(1-rampa(v, 3.0, 3.4)))
                f = subtitulo(f, "Reacciona antes de que te alcance.", rampa(v, 3.6, 4.0)*(1-rampa(v, 5.2, 5.5))) if v > 3.6 else f
        return vineta(grano(f, 0.05), 0.65)
    # S4: destellos / inmunidad / ataque sobrevivido (40-52)
    if t < 52.0:
        u = t-40.0
        if u < 4.6:
            f = cam(fondo("pasillo").copy(), 0, u, 0.04, 0.55, 0.45)
            q = escalar(sprite("cuadro_zoom"), 0.9) if False else img(os.path.join(SP, "cuadro_zoom.png"), (640, 360))
            a = rampa(u, 0.3, 1.0)
            f = mezcla(f*0.35, np.zeros_like(f), 0.0)
            ff = f.copy(); ff[180:540, 320:960] = q
            f = mezcla(f, ff, a)
            f = cam(f, 0, u, 0.07, 0.5, 0.5)
            f = detector(f, t, 9 if u < 1.8 else 9, todos_blancos=u > 2.2, parpadeo=False, texto="CUADRO\nINMUNIDAD" if u > 2.2 else "")
            if u > 2.2:
                f = blanco(f, 0.7*(1-rampa(u, 2.2, 2.9))*(u < 2.9))
            f = subtitulo(f, "El cuadro del pasillo te protege... una vez." if u < 2.2 else "Las luces blancas lo llenan todo.", rampa(u, 1.0, 1.5)*(1-rampa(u, 4.1, 4.6)))
            return vineta(grano(f, 0.05), 0.7)
        v = u-4.6   # ataque sobrevivido: negro (1,2 s), 5 parpadeos y fundido: 2,5 s en total
        if v < 2.5:
            base = fondo("ventana_recepcion").copy()
            s = escalar(sprite("entidad_a"), 1.15)
            base = componer(base, s, 640-s.shape[1]//2, 20, 1.0)
            base = estatica(base, 0.2)
            if v < 1.2:
                a = 1.0
            elif v < 2.1:
                ciclo = (v-1.2)/0.18
                a = 1.0 if (ciclo % 1.0) > 0.45 else 0.0
            else:
                a = 1-(v-2.1)/0.4
            return fundido(base, 1-a) if a < 1.0 else np.zeros_like(base)
        w = v-2.5
        f = fondo("vigilancia").copy()
        f = cam(f, 0, w, 0.03)
        f = detector(f, t, 0)
        f = subtitulo(f, "Sobrevives. Pero algo ha cambiado.", rampa(w, 0.5, 1.0)*(1-rampa(w, 4.4, 4.9)))
        return vineta(grano(f, 0.05), 0.7)
    # S5: segunda vida, nivel rojo (52-66)
    if t < 66.0:
        u = t-52.0
        if u < 3.2:
            f = np.zeros((H, W, 3), np.float32)
            if u < 0.9:
                f = estatica(fondo("ventana_recepcion").copy(), 0.4+0.6*rampa(u, 0, 0.9))
            else:
                v = u-0.9
                f = centrado(f, "SEGUNDA PARTIDA", 300, 54, SERIF, (190, 30, 30), 14, rampa(v, 0.0, 0.7)*(1-rampa(v, 1.8, 2.3)), 3)
                f = centrado(f, "NIVEL ROJO", 380, 22, SANS, (150, 150, 150), 9, rampa(v, 0.5, 1.0)*(1-rampa(v, 1.8, 2.3)), 2)
                f = interferencia(f, 0.25*(np.sin(t*9) > 0.8))
            return grano(f, 0.06)
        planos = [("pasillo_macabro_haces", "sangre_cuadro_aqui", "Sabes lo que haces aquí.", 3.2),
                  ("oficina_macabro", None, "El edificio recuerda.", 6.0),
                  ("laboratorio_macabro", None, "", 8.0),
                  ("pasillo_macabro_quieres", "sangre_cuadro_quieres", "No haces lo que quieres.", 9.8),
                  ("pasillo_macabro_m3_eres", "sangre_cuadro_ser", "No eres quien crees ser.", 12.0)]
        idx = 0
        for i, p in enumerate(planos):
            if u >= p[3]:
                idx = i
        nombre, sang, frase, ini = planos[idx]
        d = u-ini
        f = cam(fondo(nombre).copy(), ini, d, 0.06, 0.5, 0.5)
        if sang:
            f = componer(f, sprite(sang), 0, 0, rampa(d, 0.4, 1.0))
        f = np.clip(tinte_rojo(f, 0.35)*1.45, 0, 1)
        f = luz_parpadeante(f, t, 0.4)
        if d < 0.35:
            f = estatica(f, 0.7*(1-d/0.35))
        f = interferencia(f, 0.3*(np.sin(t*7.3) > 0.9))
        f = vineta(f, 0.8)
        if frase:
            f = subtitulo(f, frase, rampa(d, 0.5, 0.9)*(1-rampa(d, 1.6, 2.0)) if idx != 4 else rampa(d, 0.5, 0.9))
        if idx == 4:
            f = fundido(f, 1-rampa(u, 13.0, 14.0))
        return grano(f, 0.06)
    # S6: modo 3, título alternante, constelación y destello (66-74)
    if t < 74.0:
        u = t-66.0
        ciclo = int(u/1.6) % 2
        macabro = ciclo == 1 or (u > 5.0)
        glitch = abs((u % 1.6)-0.0) < 0.22 or abs((u % 1.6)-1.6) < 0.05
        n = fondo("titulo"); m = fondo("titulo_macabro"); ap = fondo("titulo_macabro_apagado")
        if u < 4.2:
            f = (m if macabro else n).copy()
            if macabro:   # la farola titila mientras se ve el macabro
                f = mezcla(m, ap, float(np.sin(t*31) > 0.5)) if True else m
        else:
            f = n.copy()
            v = u-4.2
            if v > 1.6:
                f = mezcla(n, ap, float(int(t*24) % 3 != 0)) if v < 2.1 else ap.copy()
        f = f.copy()
        if glitch and u < 4.2:
            f = interferencia(f, 0.8); f = estatica(f, 0.2)
        if u < 4.2:
            f = menu(f, 0.0, 9.0 if False else u+1.0, False)
            f = boton(f, "", 330, False, True)
            btn = sprite("menu_nueva_partida_mas"); btn = escalar(btn, 330/979*0.98)
            f = componer(f, btn, 56+(360-btn.shape[1])//2, 330+(50-btn.shape[0])//2+2, 1.0)
        f = constelacion(f, 0.0, u, True, 1.0 if u < 5.0 else 0.55)
        if u > 5.2:
            vel = rampa(u, 5.2, 6.6)
            f = f*(1-0.35*vel)
            f = vineta(f, vel)
            f = tinte_rojo(f, 0.25*vel)
            f = f*(0.85+0.15*(np.sin(t*40) > -0.3))
            btn = sprite("menu_nueva_partida_mas"); btn = escalar(btn, 330/979*0.98)
        if u > 7.0:
            f = blanco(f, 1.0-rampa(u, 7.0, 7.9) if False else 1.0)
        return vineta(grano(f, 0.05), 0.5)
    # S7: cierre (74-80)
    u = t-74.0
    f = np.zeros((H, W, 3), np.float32)
    # el flash blanco de la constelación completa se disipa hasta el negro del título
    f = blanco(f, max(0.0, 1.0-rampa(u, 0.0, 2.0)))
    f = f*(1.0-0.0)
    a = rampa(u, 1.8, 3.0)
    f = centrado(f, "SABES QUIÉN SOY...", 250, 26, SANS, (170, 20, 20), 8, a*(1-rampa(u, 3.4, 3.9)) if False else 0.0)
    snd = sprite("sangre_sabes_quien_soy")
    f = componer(f, escalar(snd, 0.8), (W-int(1210*0.8))//2, 300, rampa(u, 1.5, 2.5)*(1-rampa(u, 3.0, 3.5)))
    f = centrado(f, "CORMANT", 270, 96, SERIF, (235, 235, 235), 18, rampa(u, 3.7, 4.6), 3)
    f = centrado(f, "PRÓXIMAMENTE", 400, 24, SANS, (170, 170, 170), 10, rampa(u, 4.4, 5.2), 2)
    f = fundido(f, 1-rampa(u, 7.2, 8.0))
    return grano(f, 0.04)


# ---------------------------------------------------------------- audio
def pcm(nombre, sr=44100):
    ruta = os.path.join(AU, nombre+".ogg")
    out = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", ruta, "-f", "f32le", "-ac", "2", "-ar", str(sr), "-"], capture_output=True, check=True).stdout
    return np.frombuffer(out, np.float32).reshape(-1, 2)


def mezclar():
    sr = 44100
    n = int(DUR*sr)
    pista = np.zeros((n, 2), np.float32)

    def poner(nombre, t0, db=0.0, dur=None, fi=0.0, fo=0.0, bucle=False, v_ini=None):
        x = pcm(nombre, sr)
        if bucle and dur:
            x = np.tile(x, (int(dur*sr/len(x))+2, 1))
        if dur:
            x = x[:int(dur*sr)]
        g = 10**(db/20)
        x = x*g
        m = len(x)
        if fi > 0:
            k = min(int(fi*sr), m); x[:k] *= np.linspace(0, 1, k)[:, None]
        if fo > 0:
            k = min(int(fo*sr), m); x[-k:] *= np.linspace(1, 0, k)[:, None]
        a = int(t0*sr); b = min(n, a+m)
        if a < n and b > a:
            pista[a:b] += x[:b-a]

    poner("musica_titulo", 0.0, -6, 9.5, 1.5, 2.0)
    poner("confirmacion", 6.8, -4)
    poner("ambiente_vigilancia", 9.0, -9, 15.5, 2.0, 1.5, True)
    for tc in (11.2, 14.0, 17.0, 20.0, 22.4):
        poner("cambio_camara", tc, -3)
        poner("estatica_breve", tc, -9)
    poner("detector_bip", 18.8, -6); poner("detector_bip", 19.1, -6)
    poner("ambiente_pasillo", 24.0, -8, 8.0, 1.0, 0.8, True)
    poner("detector_bip", 25.6, -4); poner("detector_bip", 25.9, -4); poner("detector_bip", 26.2, -4)
    poner("pasos_entidad", 28.6, -5)
    poner("detector_alarma", 29.0, -10, 3.0, 0.2, 0.5)
    poner("estatica_breve", 28.6, -6)
    poner("pitidos_9", 33.0, -8, 5.0, 0.3, 0.5)
    poner("latido", 34.0, -3, 6.0, 0.3, 0.5, True)
    poner("entidad_acecho", 33.5, -9, 6.0, 0.5, 0.8)
    poner("tono_revelacion", 40.0, -10, 4.2, 0.6, 0.6)
    poner("detector_alarma", 42.2, -8, 1.8, 0.1, 0.3)
    poner("golpe_grave", 44.2, 0)
    poner("aliento_ataque", 44.6, 3, 2.5)
    poner("ambiente_vigilancia", 47.1, -10, 5.0, 0.8, 0.6, True)
    poner("estatica_breve", 52.0, -4); poner("aturdimiento", 52.2, -6)
    poner("tono_grave", 52.8, -6, 3.0, 0.5, 0.6)
    poner("musica_modo3", 55.2, -7, 11.0, 1.5, 1.5)
    poner("susurro_pasillo", 56.0, -9, 8.0, 0.8, 1.0)
    poner("latido", 58.0, -6, 8.0, 0.5, 0.8, True)
    poner("musica_titulo", 66.0, -8, 8.0, 0.8, 1.5)
    poner("tono_revelacion", 70.6, -6, 3.4, 0.2, 0.2)
    poner("viento", 74.0, -8, 8.0, 1.0, 2.0, True)
    poner("tono_grave", 77.5, -6, 4.0, 0.3, 2.0)
    # marcador de destello blanco al terminar la constelación
    poner("estatica_breve", 73.0, -3)
    pista = np.tanh(pista*1.15)*0.92
    return pista, sr


def main():
    salida = sys.argv[1] if len(sys.argv) > 1 else os.path.join(AQUI, "trailer.mp4")
    limite = float(sys.argv[2]) if len(sys.argv) > 2 else DUR
    pista, sr = mezclar()
    wav = salida+".wav"
    import wave
    with wave.open(wav, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes((np.clip(pista, -1, 1)*32767).astype(np.int16).tobytes())
    n = int(limite*FPS)
    p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(FPS),
                          "-i", "-", "-i", wav, "-c:v", "libx264", "-preset", "veryfast", "-crf", "21", "-pix_fmt", "yuv420p",
                          "-c:a", "aac", "-b:a", "192k", "-t", str(limite), "-shortest", salida], stdin=subprocess.PIPE)
    for i in range(n):
        f = fotograma(i/FPS)
        p.stdin.write((np.clip(f, 0, 1)*255).astype(np.uint8).tobytes())
        if i % 240 == 0:
            print("frame", i, "/", n, flush=True)
    p.stdin.close(); p.wait(); os.remove(wav)
    print("ok", salida)


if __name__ == "__main__":
    main()
