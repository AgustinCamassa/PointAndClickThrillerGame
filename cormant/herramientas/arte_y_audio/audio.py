import numpy as np, wave, subprocess, os
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
DEST = "../../assets/audio"
TMP = "/tmp/cormant_wav"
os.makedirs(DEST, exist_ok=True); os.makedirs(TMP, exist_ok=True)
rng = np.random.RandomState(7)

def t_(seg): return np.arange(int(seg*SR))/SR
def bp(x, lo, hi, orden=2):
    return sosfilt(butter(orden, [lo, hi], btype="band", fs=SR, output="sos"), x)
def lp(x, f, orden=2): return sosfilt(butter(orden, f, btype="low", fs=SR, output="sos"), x)
def hp(x, f, orden=2): return sosfilt(butter(orden, f, btype="high", fs=SR, output="sos"), x)
def env_ad(n, ataque, caida):
    t = np.arange(n)/SR
    return np.minimum(t/max(ataque, 1e-4), 1.0)*np.exp(-t/caida)
def ruido_periodico(seg, lo, hi, pend=0.0, semilla=None):
    """Ruido de banda perfectamente periódico (apto para bucles)."""
    r = np.random.RandomState(semilla if semilla is not None else rng.randint(1e6))
    n = int(seg*SR)
    f = np.fft.rfftfreq(n, 1/SR)
    mag = np.where((f >= lo) & (f <= hi), 1.0, 0.0)*(np.maximum(f, 1.0)**pend)
    fase = r.uniform(0, 2*np.pi, len(f))
    x = np.fft.irfft(mag*np.exp(1j*fase), n)
    return x/np.max(np.abs(x))
def tono_p(seg, f, fase=0.0):
    f = max(1, round(f*seg))/seg
    return np.sin(2*np.pi*f*t_(seg)+fase)
def reverb(x, tiempo=1.6, mezcla=0.3, semilla=3):
    r = np.random.RandomState(semilla)
    n = int(tiempo*SR)
    ir = r.randn(n)*np.exp(-np.arange(n)/SR*6.0/tiempo)
    ir = lp(ir, 5000)
    y = fftconvolve(x, ir)[:len(x)+n]
    y /= np.max(np.abs(y))+1e-9
    out = np.zeros(len(y)); out[:len(x)] += x*(1-mezcla)
    return out+y*mezcla*np.max(np.abs(x))
def norm(x, pico):
    return x/(np.max(np.abs(x))+1e-9)*pico
def anillo(x, pos, pulso):
    """Suma un pulso en 'pos' (s) con envoltura circular, para bucles."""
    n = len(x); i = int(pos*SR)
    idx = (np.arange(len(pulso))+i) % n
    np.add.at(x, idx, pulso)
def cerrar_bucle(x, seg):
    n = int(seg*SR)
    if len(x) > n:
        cola = x[n:]
        x = x[:n].copy()
        x[:len(cola)] += cola[:n]
    return x
def guardar(nombre, x, pico=0.8, bucle=False):
    x = np.clip(norm(x, pico), -1, 1)
    ruta = os.path.join(TMP, nombre+".wav")
    with wave.open(ruta, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x*32767).astype(np.int16).tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", ruta, "-c:a", "libvorbis", "-q:a", "4", os.path.join(DEST, nombre+".ogg")], check=True)

# ---------------------------------------------------------- bucles ambientales
def zumbido(seg, base=60, arm=(1, 2, 3, 5), niv=(1, .5, .3, .15)):
    return sum(n*tono_p(seg, base*a) for a, n in zip(arm, niv))

def ambiente_recepcion():
    L = 20
    x = 0.5*zumbido(L, 60)+0.25*ruido_periodico(L, 80, 900, -0.5, 1)+0.05*ruido_periodico(L, 2000, 4500, 0, 2)*(0.6+0.4*tono_p(L, 0.2))
    x += 0.04*tono_p(L, 120)*(0.5+0.5*tono_p(L, 0.35))
    for p in (3.1, 9.4, 15.2):    # chasquidos del fluorescente
        anillo(x, p, 0.5*env_ad(int(0.03*SR), 0.001, 0.008)*rng.randn(int(0.03*SR)))
    return x
def ambiente_pasillo():
    L = 24
    x = 0.6*tono_p(L, 44)+0.35*tono_p(L, 88)+0.3*ruido_periodico(L, 100, 700, -0.7, 3)*(0.7+0.3*tono_p(L, 1/12))
    x += 0.12*ruido_periodico(L, 600, 1800, 0, 4)*(0.5+0.5*tono_p(L, 1/8, 1.0))
    return x
def ambiente_vigilancia():
    L = 20
    x = 0.4*zumbido(L, 60, (1, 2, 4), (1, .4, .2))+0.3*ruido_periodico(L, 120, 1000, -0.6, 5)
    x += 0.025*tono_p(L, 7800)+0.02*tono_p(L, 3900)
    for p in (2.2, 6.5, 11.7, 16.1, 18.3):       # relés
        anillo(x, p, 0.7*env_ad(int(0.04*SR), 0.0005, 0.01)*np.sign(rng.randn(int(0.04*SR))))
    return x
def ambiente_laboratorio():
    L = 24
    x = 0.4*tono_p(L, 100)+0.25*tono_p(L, 200)+0.3*ruido_periodico(L, 60, 500, -0.5, 6)
    burb = bp(ruido_periodico(L, 100, 800, 0, 7), 150, 500)*np.clip(tono_p(L, 1.5)+tono_p(L, 2.3), 0, 1)
    x += 0.35*burb
    for p in np.arange(2, L, 6):                 # pitido de un equipo
        anillo(x, p, 0.18*np.sin(2*np.pi*1180*t_(0.12))*env_ad(int(0.12*SR), 0.003, 0.05))
    return x
def ambiente_oficina():
    L = 20
    x = 0.25*zumbido(L, 60, (1, 2), (1, .3))+0.2*ruido_periodico(L, 80, 600, -0.8, 8)
    for p in np.arange(0.5, L, 1.0):             # reloj de pared
        n = int(0.05*SR)
        tic = bp(rng.randn(n), 1500, 4000)*env_ad(n, 0.0005, 0.008)
        anillo(x, p, 0.9*tic*(1.0 if int(p) % 2 == 0 else 0.75))
    return x
def ambiente_habitacion():
    L = 20
    x = 0.3*tono_p(L, 50)+0.18*ruido_periodico(L, 60, 400, -0.6, 9)
    for p in np.arange(0.2, L, L/24):            # monitor de pulso: 72 pulsaciones/min
        n = int(0.11*SR)
        anillo(x, p, 0.5*np.sin(2*np.pi*880*np.arange(n)/SR)*env_ad(n, 0.002, 0.07))
    for p in (4.7, 13.3):                         # gotas
        n = int(0.25*SR)
        anillo(x, p, 0.4*np.sin(2*np.pi*(900-np.arange(n)/SR*2200)*np.arange(n)/SR)*env_ad(n, 0.001, 0.04))
    return x
def ambiente_pasillo_alterado():
    L = 24
    x = 0.5*tono_p(L, 36)+0.3*tono_p(L, 54.5)+0.2*tono_p(L, 72.7)
    viento = bp(ruido_periodico(L, 200, 1200, 0, 10), 250, 900)*(0.5+0.5*tono_p(L, 1/6))
    x += 0.5*viento*(0.6+0.4*tono_p(L, 1/4, 2.0))
    for p in (3.0, 8.2, 14.7, 20.5):
        n = int(0.35*SR)
        anillo(x, p, 0.35*np.sin(2*np.pi*(700-np.arange(n)/SR*1800)*np.arange(n)/SR)*env_ad(n, 0.001, 0.05))
    anillo(x, 11.0, 0.5*bp(rng.randn(int(0.9*SR)), 300, 800)*env_ad(int(0.9*SR), 0.2, 0.3))   # crujido metálico
    return x
def ambiente_tramo(n):
    L = 16
    if n == 1:
        return 0.6*tono_p(L, 38)+0.3*tono_p(L, 57)+0.15*ruido_periodico(L, 60, 300, -1, 11)
    if n == 2:
        return 0.6*tono_p(L, 34)*(0.7+0.3*tono_p(L, 0.5))+0.35*tono_p(L, 51)+0.2*tono_p(L, 203.5)*(0.3+0.7*tono_p(L, 0.25))+0.2*ruido_periodico(L, 60, 400, -1, 12)
    x = 0.8*tono_p(L, 28)*(0.6+0.4*tono_p(L, 1.0))+0.4*tono_p(L, 42)+0.3*tono_p(L, 63.7)
    x += 0.25*(tono_p(L, 311)+tono_p(L, 330.5))*(0.2+0.8*np.abs(tono_p(L, 0.5)))
    x += 0.15*bp(ruido_periodico(L, 300, 900, 0, 13), 300, 900)*(0.5+0.5*tono_p(L, 0.25, 1.0))
    return x
def tono_grave():
    L = 12
    return 0.7*tono_p(L, 55)+0.7*tono_p(L, 56.75)+0.3*tono_p(L, 110)*(0.5+0.5*tono_p(L, 0.25))+0.1*ruido_periodico(L, 40, 200, 0, 14)
def susurro_base(L, bursts, semilla, periodico=True):
    n = int(L*SR); y = np.zeros(n); r = np.random.RandomState(semilla)
    for _ in range(bursts):
        p = r.uniform(0, L-0.5); d = r.uniform(0.12, 0.35); m = int(d*SR)
        b = bp(r.randn(m), 1800, 6500)*0.7 + bp(r.randn(m), 500, 1400)*0.5
        e = np.sin(np.linspace(0, np.pi, m))**2
        idx = (np.arange(m)+int(p*SR)) % n
        np.add.at(y, idx, b*e)
    return y
def susurro_fijo():
    return reverb(susurro_base(12, 30, 21), 1.2, 0.3)
def musica_titulo():
    L = 32
    x = 0.45*tono_p(L, 55)+0.25*tono_p(L, 82.5)
    for f, niv in [(220, .22), (261.6, .18), (329.6, .14), (415.3, .10)]:
        x += niv*tono_p(L, f)*(0.5+0.5*tono_p(L, 1/16, f/100))
    notas = [(1.0, 440), (5.0, 523.3), (9.0, 659.3), (13.0, 392), (17.0, 440), (21.5, 622.3), (25.0, 523.3), (28.5, 329.6)]
    for p, f in notas:
        n = int(5.0*SR); tt = np.arange(n)/SR
        campana = (np.sin(2*np.pi*f*tt+1.5*np.sin(2*np.pi*f*2.01*tt)*np.exp(-tt/0.6))*np.exp(-tt/1.6))*0.28
        anillo(x, p, campana)
    x += 0.12*ruido_periodico(L, 100, 800, -1, 15)*(0.5+0.5*tono_p(L, 1/8))
    return reverb(x, 2.2, 0.3)

# ---------------------------------------------------------- efectos
def alerta_terminal():
    n = int(0.14*SR); tt = np.arange(n)/SR
    b = lambda f: np.sign(np.sin(2*np.pi*f*tt))*0.4*env_ad(n, 0.002, 0.06)+np.sin(2*np.pi*f*tt)*0.4*env_ad(n, 0.002, 0.08)
    x = np.concatenate([b(1250), np.zeros(int(0.05*SR)), b(940)])
    return lp(x, 5000)
def detector_bip():
    n = int(0.1*SR); tt = np.arange(n)/SR
    x = np.sin(2*np.pi*1900*tt)*0.55*env_ad(n, 0.002, 0.05) + np.sign(np.sin(2*np.pi*1900*tt))*0.25*env_ad(n, 0.002, 0.04)
    return lp(x, 6000)


def detector_alarma():
    """Pitido de alarma grave y redondo (unos 300 Hz, sin armónicos agudos ni trémolo): suena sin parar en el modo 3 y no debe cansar."""
    n = int(0.3*SR); tt = np.arange(n)/SR
    x = (np.sin(2*np.pi*300*tt) + 0.18*np.sin(2*np.pi*600*tt))*np.minimum(tt/0.04, 1.0)*np.exp(-tt/0.14)
    return lp(x, 900)*0.7


def aturdimiento():
    """Pitido corto de aturdimiento (zumbido de oídos) para el flash blanco de las ayudas ocultas: ~2,9 kHz, suave y que se apaga."""
    L = 1.9; n = int(L*SR); tt = np.arange(n)/SR
    x = np.sin(2*np.pi*2900*tt)*np.minimum(tt/0.02, 1.0)*np.exp(-tt/0.7)
    x += 0.25*np.sin(2*np.pi*4350*tt)*np.exp(-tt/0.4)
    return lp(x, 6000)*0.5


def tecla():
    n = int(0.06*SR); tt = np.arange(n)/SR
    return (bp(rng.randn(n), 1500, 5000)*0.5 + np.sin(2*np.pi*1100*tt)*0.4)*env_ad(n, 0.001, 0.035)*0.8


def apagon_inicio():
    """Corte de corriente: golpe grave, caída de tono (220 -> 35 Hz) y chasquido de relés."""
    L = 1.4; n = int(L*SR); tt = np.arange(n)/SR
    f = 35 + 185*np.exp(-tt*3.2)
    x = np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-tt*1.6)*0.9
    x += 0.5*bp(rng.randn(n), 80, 900)*np.exp(-tt*18)
    x += 0.35*np.sign(np.sin(2*np.pi*55*tt))*np.exp(-tt*5)
    x += 0.25*bp(rng.randn(n), 2500, 6000)*np.exp(-((tt-0.08)**2)/0.0004)
    return reverb(lp(x, 3000), 1.4, 0.3)*0.9


def apagon_fin():
    """Vuelve la corriente: chasquido y zumbido que sube de 40 a 110 Hz hasta estabilizarse."""
    L = 1.1; n = int(L*SR); tt = np.arange(n)/SR
    f = 40 + 70*(1-np.exp(-tt*5))
    x = np.sin(2*np.pi*np.cumsum(f)/SR)*0.5*np.minimum(1, tt/0.1)*np.minimum(1, (L-tt)/0.4)
    x += 0.3*np.sin(2*np.pi*50*tt)*np.minimum(1, (L-tt)/0.5)
    x += 0.6*bp(rng.randn(n), 1800, 7000)*np.exp(-tt*60)
    return lp(x, 4000)*0.8


def susurro_terminal():
    x = susurro_base(1.8, 7, 31)
    x = bp(x, 400, 3200)+0.05*bp(rng.randn(len(x)), 800, 3000)
    return x*np.minimum(1, np.minimum(np.arange(len(x))/2000, (len(x)-np.arange(len(x)))/4000))
def susurro_pasillo():
    x = np.concatenate([susurro_base(2.2, 9, 41), np.zeros(int(1.5*SR))])
    return reverb(x, 1.8, 0.55)
def estatica_breve():
    n = int(0.55*SR)
    x = rng.randn(n)*np.minimum(1, np.arange(n)/200)*np.exp(-np.arange(n)/SR/0.28)
    x += 0.5*hp(rng.randn(n), 3000)*(rng.rand(n) > 0.7)
    return x
def confirmacion():
    n = int(0.22*SR); tt = np.arange(n)/SR
    a = np.sin(2*np.pi*660*tt)*env_ad(n, 0.005, 0.1); b = np.sin(2*np.pi*990*tt)*env_ad(n, 0.005, 0.14)
    return reverb(np.concatenate([a, b, np.zeros(int(0.1*SR))]), 0.5, 0.2)
def error_terminal():
    n = int(0.5*SR); tt = np.arange(n)/SR
    saw = 2*((150*tt) % 1)-1
    x = (saw*0.6+np.sign(np.sin(2*np.pi*75*tt))*0.4)*np.minimum(1, tt/0.01)*np.exp(-tt/0.35)
    return lp(x, 2500)
def golpe_grave():
    n = int(1.6*SR); tt = np.arange(n)/SR
    x = np.sin(2*np.pi*(48+60*np.exp(-tt/0.04))*tt)*np.exp(-tt/0.35)
    x += 0.35*lp(rng.randn(n), 900)*np.exp(-tt/0.08)
    return reverb(x, 1.2, 0.3)
def rugido():
    """Rugido de criatura (~2,5 s): fuente glotal con tono irregular (sube y baja), formantes de boca abierta que se cierran,
    aspereza por modulación rápida, saturación y soplo de aire. Sin ventana de tono limpio: suena a gruñido bestial."""
    r = np.random.RandomState(77)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR
    # contorno de tono: ataque brusco hacia arriba, meseta con temblor y caída larga
    f0 = 70 + 85*np.minimum(tt/0.18, 1.0)*np.exp(-np.maximum(tt-0.25, 0)/0.9) + 25*np.exp(-tt/1.8)
    jit = lp(r.randn(n), 25); jit /= np.max(np.abs(jit)); f0 = f0*(1 + 0.10*jit + 0.04*np.sin(2*np.pi*7.5*tt))
    fase = 2*np.pi*np.cumsum(f0)/SR
    # tren de pulsos glotales (armónicos ricos) + subarmónico ronco
    arm = sum(np.sin(k*fase + k*0.3)/(k**0.9) for k in range(1, 40))
    sub = np.sin(0.5*fase)*0.6
    aspera = 0.65 + 0.35*np.sin(2*np.pi*(38+10*np.sin(2*np.pi*0.9*tt))*tt)   # aspereza ~40 Hz (cuerdas vocales)
    fuente = (arm + sub)*aspera
    # formantes de boca abierta que se mueven ("aaa" -> "ooo")
    k = tt/L
    y = np.zeros(n)
    for cen0, cen1, bw, g in ((750, 450, 180, 1.0), (1200, 800, 260, 0.8), (2600, 2000, 500, 0.45), (3300, 2800, 600, 0.25)):
        par = bp(fuente, 60, 6000)
        bloques = 6; seg = n//bloques
        for i in range(bloques):
            c = cen0 + (cen1-cen0)*(i+0.5)/bloques
            tramo = par[i*seg:(i+1)*seg if i < bloques-1 else n]
            y[i*seg:(i+1)*seg if i < bloques-1 else n] += g*bp(tramo, max(60, c-bw), c+bw)
    aire = bp(r.randn(n), 300, 2500)*0.35*(1-k)                     # soplo de aire que se apaga
    x = y + aire*np.abs(y)/ (np.max(np.abs(y))+1e-9)*0.0 + aire*0.4
    x = lp(np.tanh(1.5*x/np.max(np.abs(x))), 4500, 3)           # saturación suave y sin siseo agudo
    env = np.minimum(tt/0.06, 1.0)*(0.45 + 0.55*np.exp(-np.maximum(tt-0.2, 0)/0.8))*np.minimum(1, (L-tt)/0.5)*(0.88+0.12*np.sin(2*np.pi*11*tt))
    x = x*env
    x += 0.5*lp(np.sin(2*np.pi*(46-12*k)*tt), 120)*env          # pecho: cuerpo grave
    return reverb(x, 0.9, 0.2)
def grito(v):
    """Gritos de criatura/persona (2,5 s) para el ataque sobrevivido. 5 variantes para elegir:
    1 grito agudo humano, 2 grito desgarrado y saturado, 3 chillido de criatura de dos voces, 4 chillido descendente largo, 5 grito ahogado con eco."""
    r = np.random.RandomState(100+v)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR; k = tt/L
    P = {
        1: dict(f=lambda: 620+520*np.minimum(tt/0.35, 1)**0.6-120*np.maximum(k-0.6, 0)/0.4, vib=(6.0, 0.035), asp=0.25, sat=1.6, tope=7000, aire=0.18, voces=[1.0], form=((850, 1500, 2700), (1100, 1800, 3000))),
        2: dict(f=lambda: 520+380*np.minimum(tt/0.2, 1)**0.5+60*np.sin(2*np.pi*4*tt)-150*np.maximum(k-0.7, 0)/0.3, vib=(7.5, 0.05), asp=0.7, sat=3.2, tope=8000, aire=0.35, voces=[1.0, 1.5], form=((900, 1700, 2900), (1000, 2000, 3200))),
        3: dict(f=lambda: 330+260*np.minimum(tt/0.5, 1)+40*np.sin(2*np.pi*3.1*tt), vib=(5.0, 0.06), asp=0.55, sat=2.4, tope=6500, aire=0.3, voces=[1.0, 2.01, 0.499], form=((700, 1300, 2400), (500, 1100, 2200))),
        4: dict(f=lambda: 1500*np.exp(-k*1.25)+380+80*np.sin(2*np.pi*9*tt), vib=(9.0, 0.02), asp=0.3, sat=2.0, tope=9000, aire=0.2, voces=[1.0], form=((1000, 2000, 3200), (700, 1500, 2600))),
        5: dict(f=lambda: 700+220*np.sin(2*np.pi*0.7*tt)+260*np.minimum(tt/0.3, 1), vib=(5.5, 0.045), asp=0.4, sat=2.0, tope=5000, aire=0.25, voces=[1.0], form=((800, 1400, 2500), (650, 1200, 2300))),
    }[v]
    f0 = P["f"]()*(1+P["vib"][1]*np.sin(2*np.pi*P["vib"][0]*tt))
    jit = lp(r.randn(n), 30); jit /= np.max(np.abs(jit)); f0 = f0*(1+0.03*jit)
    fase = 2*np.pi*np.cumsum(f0)/SR
    fuente = np.zeros(n)
    for m in P["voces"]:
        for h in range(1, 30):
            fuente += np.sin(h*m*fase+h*0.4)/(h**0.8)
    fuente *= (1-P["asp"]*0.5) + P["asp"]*0.5*np.sin(2*np.pi*(70+20*np.sin(2*np.pi*1.3*tt))*tt)   # aspereza
    y = np.zeros(n); bloques = 6; seg = n//bloques
    for i in range(bloques):
        a, b = i*seg, (i+1)*seg if i < bloques-1 else n
        kk = (i+0.5)/bloques
        for j, bw in enumerate((220, 340, 520)):
            c = P["form"][0][j]*(1-kk)+P["form"][1][j]*kk
            y[a:b] += (1.0, 0.7, 0.4)[j]*bp(fuente[a:b], max(80, c-bw), c+bw)
    y += P["aire"]*bp(r.randn(n), 1500, 6000)*np.abs(y)/(np.max(np.abs(y))+1e-9)*2.0
    x = lp(np.tanh(P["sat"]*y/np.max(np.abs(y))), P["tope"], 3)
    env = np.minimum(tt/0.04, 1)*(0.6+0.4*np.exp(-np.maximum(tt-0.3, 0)/1.1))*np.minimum(1, (L-tt)/(0.15 if v == 5 else 0.5))
    x *= env
    return reverb(x, 1.8 if v == 5 else 0.7, 0.45 if v == 5 else 0.18)
def suspiro(v):
    """Suspiros (2,5 s) para el ataque sobrevivido; 5 variantes. Casi todo es aire con formantes de vocal abierta ("haaah") y algo de voz que cae.
    1 suspiro humano suave, 2 suspiro largo y cansado, 3 exhalación helada (casi pura aire), 4 doble: inspira y suspira, 5 al oído con temblor y eco."""
    r = np.random.RandomState(200+v)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR; k = tt/L
    def envolvente(a, pico, caida):
        return np.minimum(tt/a, 1.0)**1.5*np.exp(-np.maximum(tt-pico, 0)/caida)*np.minimum(1, (L-tt)/0.3)
    def voz(f_ini, f_fin, nivel, fm=(800, 1300, 2600), fm2=(500, 1000, 2400)):
        f0 = f_ini+(f_fin-f_ini)*k**0.8; f0 = f0*(1+0.02*lp(r.randn(n), 8)/np.max(np.abs(lp(r.randn(n), 8))+1e-9))
        fase = 2*np.pi*np.cumsum(f0)/SR
        src = sum(np.sin(h*fase)/h for h in range(1, 25))
        ruido = r.randn(n)
        y = np.zeros(n); bl = 8; seg = n//bl
        for i in range(bl):
            a, b = i*seg, (i+1)*seg if i < bl-1 else n
            kk = (i+0.5)/bl
            for j, (bw, g) in enumerate(((200, 1.0), (350, 0.6), (600, 0.35))):
                c = fm[j]*(1-kk)+fm2[j]*kk
                y[a:b] += g*(nivel*bp(src[a:b], max(80, c-bw), c+bw)*0.6+bp(ruido[a:b], max(80, c-bw*1.4), c+bw*1.4))
        return y
    if v == 1:
        x = voz(190, 120, 0.25)*envolvente(0.35, 0.5, 0.8)
    elif v == 2:
        x = voz(150, 85, 0.45, (700, 1200, 2500), (420, 900, 2300))*envolvente(0.6, 0.8, 1.0)
    elif v == 3:
        y = hp(bp(r.randn(n), 900, 5500), 700)
        x = (y*(0.7+0.3*np.sin(2*np.pi*0.6*tt)))*envolvente(0.7, 0.9, 0.9)*1.2
    elif v == 4:
        ins = voz(0, 0, 0.0, (1200, 1800, 3000), (900, 1500, 2800))*np.minimum(tt/0.7, 1)**2*np.clip((0.88-tt)/0.12, 0, 1)
        sus = voz(170, 100, 0.3)*envolvente(0.25, 0.4, 0.8)
        d = int(0.9*SR); x = ins*0.55; x[d:] += sus[:n-d]*1.0
    else:
        x = voz(175, 110, 0.2, (900, 1400, 2700), (550, 1100, 2500))*envolvente(0.3, 0.45, 0.8)*(0.75+0.25*np.sin(2*np.pi*5.5*tt))
    x = x/(np.max(np.abs(x))+1e-9)
    return reverb(x, 1.8 if v == 5 else 0.8, 0.5 if v == 5 else 0.2)
def aah(v):
    """«Aaahhh» (2,5 s) para el ataque sobrevivido; 5 variantes con la vocal «a» bien voceada (formantes ~730/1090/2440 Hz) y algo de aire.
    1 grave y sereno, 2 medio y descendente, 3 largo y tembloroso, 4 quebrado con tirón, 5 etéreo a dos voces con eco."""
    r = np.random.RandomState(300+v)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR; k = tt/L
    P = {
        1: dict(f=lambda: 118+14*np.sin(np.pi*k)-30*k**1.5, vib=(5.0, 0.012), aire=0.18, voces=[1.0], ata=0.28, pico=0.55, cae=0.95, rev=(0.8, 0.2)),
        2: dict(f=lambda: 235+30*np.sin(np.pi*k)-95*k**1.3, vib=(5.5, 0.018), aire=0.2, voces=[1.0], ata=0.22, pico=0.45, cae=0.85, rev=(0.8, 0.2)),
        3: dict(f=lambda: 190+10*np.sin(np.pi*k)-55*k, vib=(6.5, 0.05), aire=0.3, voces=[1.0], ata=0.4, pico=0.8, cae=1.0, rev=(1.0, 0.25)),
        4: dict(f=lambda: 205+60*np.exp(-((tt-0.5)/0.12)**2)-70*k**1.2+8*np.sin(2*np.pi*11*tt), vib=(7.0, 0.03), aire=0.32, voces=[1.0], ata=0.12, pico=0.35, cae=0.7, rev=(0.9, 0.25)),
        5: dict(f=lambda: 165+10*np.sin(np.pi*k)-40*k, vib=(5.0, 0.015), aire=0.15, voces=[1.0, 1.498, 0.5], ata=0.5, pico=0.9, cae=1.0, rev=(2.0, 0.5)),
    }[v]
    f0 = P["f"]()*(1+P["vib"][1]*np.sin(2*np.pi*P["vib"][0]*tt))
    lento = lp(r.randn(n), 6); lento /= np.max(np.abs(lento))
    f0 = f0*(1+0.012*lento)
    fase0 = 2*np.pi*np.cumsum(f0)/SR
    fuente = np.zeros(n)
    for m in P["voces"]:
        fuente += sum(np.sin(h*m*fase0*(1.003 if m != 1.0 else 1.0)+h*0.3)/(h**1.1) for h in range(1, 34))
    # vocal «a» que se abre y luego se relaja hacia «o»
    formantes = ((730, 600, 110), (1090, 900, 130), (2440, 2200, 220))
    # dos juegos de formantes (vocal «a» y vocal relajada) mezclados con un fundido continuo: sin saltos entre bloques
    ya = np.zeros(n); yb = np.zeros(n)
    for j, (c0, c1, bw) in enumerate(formantes):
        g = (1.0, 0.55, 0.25)[j]
        ya += g*bp(fuente, c0-bw, c0+bw)
        yb += g*bp(fuente, c1-bw, c1+bw)
    y = ya*(1-k)+yb*k
    y = y/np.max(np.abs(y))
    aire = bp(r.randn(n), 700, 4200)*P["aire"]*(0.4+0.6*np.minimum(tt/0.3, 1))
    env = np.minimum(tt/P["ata"], 1.0)**1.3*np.exp(-np.maximum(tt-P["pico"], 0)/P["cae"])*np.minimum(1, (L-tt)/0.4)
    env_aire = np.minimum(tt/0.1, 1)*np.exp(-tt/1.2)
    x = y*env + aire*env_aire*0.5*np.abs(y)**0.0*env**0.5
    if v == 4:
        x *= 0.8+0.2*np.sin(2*np.pi*13*tt)
    x = x/(np.max(np.abs(x))+1e-9)
    return reverb(x, P["rev"][0], P["rev"][1])
def _silbido(n, f, arm=6, aire=0.1, caida=1.0, r=None):
    """Silbido tonal con contorno de frecuencia `f` (array), armónicos que decaen y algo de aire."""
    fase = 2*np.pi*np.cumsum(f)/SR
    x = sum(np.sin(h*fase)/(h**1.6) for h in range(1, arm+1))
    if r is not None and aire > 0:
        x += aire*bp(r.randn(n), 1200, 6000)*0.4
    return x
def ave(v):
    """Mezcla del lamento del urutau (silbidos largos que descienden, casi humanos) con trinos y chillidos de mono capuchino
    (cortos, muy agudos y modulados). 2,5 s. Variantes: 1 lamentos y trino final, 2 chillidos y lamento, 3 ambos a la vez,
    4 un solo lamento con vibrato de capuchino, 5 fantasmal con eco."""
    r = np.random.RandomState(400+v)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR
    def nota(t0, dur, f0, f1, vol=1.0, vib=(5.5, 0.03), arm=6, aire=0.12, curva=1.0):
        m = int(dur*SR); t = np.arange(m)/SR; k = t/dur
        f = (f0+(f1-f0)*k**curva)*(1+vib[1]*np.sin(2*np.pi*vib[0]*t))
        y = _silbido(m, f, arm, aire, r=r)
        e = np.minimum(t/0.06, 1)*np.minimum((dur-t)/0.12, 1)
        out = np.zeros(n); a = int(t0*SR); b = min(n, a+m)
        out[a:b] = (y*e*vol)[:b-a]
        return out
    def lamento(t0, dur, f0, f1, vol=1.0):   # urutau: silbido que cae, voz casi humana (vibrato lento)
        return nota(t0, dur, f0, f1, vol, (4.5, 0.025), 5, 0.14, 0.8)
    def chirrido(t0, f0, f1, vol=0.7):        # capuchino: chirrido corto muy modulado
        return nota(t0, 0.13, f0, f1, vol, (27, 0.06), 4, 0.25, 0.7)
    def trino(t0, cuantos, f0, paso, vol=0.7):
        return sum(chirrido(t0+i*0.15, f0*(1+0.04*np.sin(i*1.7)), f0*(1.35+0.05*i)*paso, vol*(1-0.06*i)) for i in range(cuantos))
    def chillido(t0, dur, vol=0.8):           # capuchino: chillido largo con tirón agudo
        x = nota(t0, dur, 2300, 4200, vol, (19, 0.07), 5, 0.35, 0.5)
        return x+0.4*bp(r.randn(n), 2500, 6500)*np.exp(-((tt-t0-0.1)/0.08)**2)*vol
    if v == 1:
        x = lamento(0.0, 0.75, 950, 520)+lamento(0.65, 0.85, 800, 410, 0.9)+lamento(1.4, 0.6, 700, 380, 0.7)+trino(1.85, 4, 3000, 1.0, 0.6)
    elif v == 2:
        x = chillido(0.0, 0.35)+trino(0.4, 4, 3200, 1.0, 0.7)+lamento(1.05, 1.4, 900, 330, 0.95)
    elif v == 3:
        x = lamento(0.0, 1.3, 900, 430)+lamento(1.2, 1.2, 760, 340, 0.85)+trino(0.15, 5, 3100, 1.0, 0.5)+trino(1.4, 5, 2800, 1.1, 0.5)
    elif v == 4:
        d = 2.2; m = int(d*SR); t = np.arange(m)/SR; k = t/d
        f = (980-600*k**0.8)*(1+0.045*np.sin(2*np.pi*(16+10*k)*t)+0.02*np.sin(2*np.pi*4.5*t))   # vibrato rápido de capuchino sobre el lamento
        y = _silbido(m, f, 7, 0.2, r=r)*np.minimum(t/0.08, 1)*np.minimum((d-t)/0.4, 1)
        x = np.zeros(n); x[int(0.05*SR):int(0.05*SR)+m] = y[:n-int(0.05*SR)]
        x += 0.35*chillido(0.0, 0.25)
    else:
        x = lamento(0.1, 1.1, 820, 380, 0.9)+lamento(1.1, 1.3, 600, 270, 0.8)+trino(0.5, 3, 3400, 1.0, 0.3)+trino(1.6, 4, 3600, 1.0, 0.3)
    x = lp(x, 7500, 3)
    x = x/(np.max(np.abs(x))+1e-9)*0.95
    x *= np.minimum(1, (L-tt)/0.3)
    return reverb(x, 2.2 if v == 5 else 0.9, 0.5 if v == 5 else 0.2)
def fantasma(v):
    """Suspiro fantasmal inspirado en una referencia (no se copia): «aaahh» susurrado, casi todo aire con resonancias marcadas
    (F1≈870 Hz, F2≈1300 Hz, más débiles ~2,3 y ~3,2 kHz en la referencia), entrada rápida, meseta corta y cola larga en la que primero
    se apagan los agudos. Aquí ~10-25 % más agudo y de 2,5 s. Variantes: 1 fiel (+12 %), 2 más agudo (+25 %), 3 con más voz,
    4 con eco largo, 5 con resonancias que bajan y ligero temblor."""
    r = np.random.RandomState(500+v)
    L = 2.5; n = int(L*SR); tt = np.arange(n)/SR; k = tt/L
    P = {
        1: dict(sub=1.12, voz=0.12, rev=(0.9, 0.2), baja=0.0, trem=0.0, ata=0.3),
        2: dict(sub=1.25, voz=0.12, rev=(0.9, 0.2), baja=0.0, trem=0.0, ata=0.28),
        3: dict(sub=1.15, voz=0.4, rev=(0.9, 0.2), baja=0.0, trem=0.0, ata=0.3),
        4: dict(sub=1.15, voz=0.15, rev=(2.0, 0.45), baja=0.0, trem=0.0, ata=0.3),
        5: dict(sub=1.2, voz=0.18, rev=(1.2, 0.3), baja=0.18, trem=0.12, ata=0.35),
    }[v]
    sub = P["sub"]
    formantes = [(870*sub, 190*sub, 1.0), (1310*sub, 250*sub, 0.6), (2300*sub, 380*sub, 0.22), (3200*sub, 500*sub, 0.12)]
    ruido = r.randn(n)
    # voz débil casi susurrada: tono ~ 440 Hz con oscilación lenta
    f0 = (440*sub)*(1+0.05*lp(r.randn(n), 5)/np.max(np.abs(lp(r.randn(n), 5)))*1.0)*(1-0.15*k)
    fase = 2*np.pi*np.cumsum(f0)/SR
    voz = sum(np.sin(h*fase)/h**1.2 for h in range(1, 20))
    exc = (1-P["voz"])*ruido/np.std(ruido) + P["voz"]*3*voz/np.std(voz)
    y = np.zeros(n)
    for j, (c, bw, g) in enumerate(formantes):
        ya = bp(exc, c-bw, c+bw)
        yb = bp(exc, c*(1-P["baja"])-bw, c*(1-P["baja"])+bw)
        yy = ya*(1-k)+yb*k
        # los agudos se apagan antes
        yy *= np.exp(-np.maximum(tt-0.5, 0)/(2.6/(1+1.2*j)))
        y += g*yy
    env = np.minimum(tt/P["ata"], 1.0)**1.4*(0.55+0.45*np.exp(-np.maximum(tt-0.5, 0)/0.55))*np.exp(-np.maximum(tt-0.9, 0)/0.9)*np.minimum(1, (L-tt)/0.35)
    if P["trem"] > 0:
        env *= 1-P["trem"]+P["trem"]*np.sin(2*np.pi*4.2*tt)
    x = y*env
    x = x/(np.max(np.abs(x))+1e-9)
    return reverb(x, P["rev"][0], P["rev"][1])
def aliento(v):
    """Exhalación breve «aah» inspirada en una referencia de 1,35 s (no se copia): aire con voz débil de ~560 Hz que baja un poco,
    energía ancha entre 300 y 2000 Hz (más fuerte hacia 450-650 Hz y otra banda hacia 1,6 kHz), entrada en ~0,25 s,
    pico a ~0,4 s y caída rápida. Variantes: 1 fiel, 2 más aguda (+15 %), 3 con más voz, 4 más larga con eco, 5 doble exhalación."""
    r = np.random.RandomState(600+v)
    P = {1: dict(L=1.4, sub=1.0, voz=0.3, rev=(0.6, 0.15)), 2: dict(L=1.4, sub=1.15, voz=0.3, rev=(0.6, 0.15)),
         3: dict(L=1.4, sub=1.0, voz=0.65, rev=(0.6, 0.15)), 4: dict(L=2.0, sub=1.05, voz=0.3, rev=(1.8, 0.4)),
         5: dict(L=1.9, sub=1.0, voz=0.3, rev=(0.7, 0.18))}[v]
    L = P["L"]; sub = P["sub"]; n = int(L*SR); tt = np.arange(n)/SR; k = tt/L
    def soplo(dur, pico, f_ini, f_fin, volumen):
        m = int(dur*SR); t = np.arange(m)/SR; kk = t/dur
        f0 = (f_ini+(f_fin-f_ini)*kk)*sub*(1+0.03*lp(r.randn(m), 6)/ (np.max(np.abs(lp(r.randn(m), 6)))+1e-9))
        fase = 2*np.pi*np.cumsum(f0)/SR
        voz = sum(np.sin(h*fase)/h**1.1 for h in range(1, 18))
        ruido = r.randn(m)
        exc = (1-P["voz"]*0.6)*ruido/np.std(ruido)+P["voz"]*2.2*voz/np.std(voz)
        y = np.zeros(m)
        for c, bw, g in ((560, 260, 1.0), (1000, 380, 0.7), (1650, 450, 0.55), (2500, 600, 0.2)):
            y += g*bp(exc, max(80, c*sub-bw), c*sub+bw)
        env = np.minimum(t/0.25, 1.0)**1.3*np.exp(-np.maximum(t-pico, 0)/0.32)*np.minimum(1, (dur-t)/0.12)
        return y*env/ (np.max(np.abs(y*env))+1e-9)*volumen
    x = np.zeros(n)
    if v == 5:
        a = soplo(1.0, 0.4, 575, 500, 1.0); b = soplo(0.9, 0.35, 520, 440, 0.65)
        x[:len(a)] += a; d = int(0.95*SR); x[d:d+len(b)] += b[:n-d]
    else:
        a = soplo(L-0.05, 0.4, 590, 500, 1.0); x[int(0.05*SR):int(0.05*SR)+len(a)] += a[:n-int(0.05*SR)]
    x = x/(np.max(np.abs(x))+1e-9)
    return reverb(x, P["rev"][0], P["rev"][1])
def advertencia_entidad():
    L = 7.0; n = int(L*SR); tt = np.arange(n)/SR
    sub = np.sin(2*np.pi*(38+10*tt/L)*tt)
    disc = np.sin(2*np.pi*(311+20*tt/L)*tt)*0.5+np.sin(2*np.pi*(329.6)*tt)*0.5
    pulso = 0.55+0.45*np.sin(2*np.pi*(1.0+2.5*tt/L)*tt)
    ruido = bp(rng.randn(n), 200, 2500)*(tt/L)**2*0.6
    x = (sub*0.8+disc*0.28*(tt/L)+ruido)*pulso*np.minimum(1, tt/0.6)
    x *= np.minimum(1, (L-tt)/0.5)
    return reverb(x, 1.5, 0.25)
def pasos_entidad():
    """Modo 3: pasos que se acercan (5 pisadas, cada vez más fuertes y más seguidas). Dura ~2,3 s: la ventana de reacción."""
    r = np.random.RandomState(31)
    L = 2.3; n = int(L*SR); x = np.zeros(n)
    tiempos = [0.05, 0.62, 1.12, 1.55, 1.93]
    for i, p in enumerate(tiempos):
        amp = 0.22 + 0.78*(i/(len(tiempos)-1))**1.2
        m = int(0.28*SR); tt = np.arange(m)/SR
        golpe = np.sin(2*np.pi*(78-40*tt/0.28)*tt)*np.exp(-tt/0.07)
        roce = lp(r.randn(m), 700)*np.exp(-tt/0.035)*0.9
        crujido = bp(r.randn(m), 900, 2200)*np.exp(-tt/0.015)*0.12*amp
        paso = (golpe + roce + crujido)*amp
        a = int(p*SR)
        x[a:a+m] += paso[:max(0, min(m, n-a))]
    return reverb(x, 1.3, 0.3)

def entidad_acecho():
    """Silueta que se acerca a la ventana de Vigilancia: chirrido agudo que sube, trémolo metálico y golpe grave final.
    Más estridente que pasos_entidad y que advertencia_entidad. Dura ~4,6 s (las 3 fases + el castigo)."""
    r = np.random.RandomState(52)
    L = 4.6; n = int(L*SR); tt = np.arange(n)/SR
    prog = tt/L
    f1 = 880 + 760*prog**1.5
    f2 = f1*1.0595*1.5            # segunda voz disonante (quinta + semitono)
    fase1 = 2*np.pi*np.cumsum(f1)/SR
    fase2 = 2*np.pi*np.cumsum(f2)/SR
    trem = 0.55 + 0.45*np.sin(2*np.pi*(6 + 14*prog)*tt)
    chirrido = (np.sin(fase1) + 0.6*np.sin(fase2) + 0.25*np.sin(3*fase1))*trem*(0.25 + 0.75*prog)
    raspa = bp(r.randn(n), 2500, 7500)*(0.15 + 0.85*prog**2)*(0.5 + 0.5*np.sin(2*np.pi*9*tt))
    sub = np.sin(2*np.pi*(42 + 12*prog)*tt)*(0.4 + 0.6*prog)
    x = (0.5*chirrido + 0.35*raspa + 0.7*sub)*np.minimum(1, tt/0.12)
    x *= np.minimum(1, (L - tt)/0.25)
    return reverb(x, 1.4, 0.25)
def musica_modo3():
    """Modo 3: colchón grave y oscuro que no tapa las pistas (todo por debajo de ~260 Hz, salvo una cola de aire muy suave).
    Dos graves en disonancia que baten despacio, un latido lejano y un oleaje de ruido filtrado. Bucle de 24 s."""
    L = 24
    base = 0.55*tono_p(L, 41.2) + 0.5*tono_p(L, 43.65)*(0.7 + 0.3*tono_p(L, 0.125)) + 0.3*tono_p(L, 61.7)*(0.5 + 0.5*tono_p(L, 0.25, 1.3))
    base += 0.18*tono_p(L, 123.5)*(0.3 + 0.7*np.abs(tono_p(L, 0.0833)))     # armónico que respira
    oleaje = lp(ruido_periodico(L, 40, 230, -1, 41), 230)*(0.4 + 0.6*np.abs(tono_p(L, 0.125, 0.6)))*0.5
    aire = lp(ruido_periodico(L, 1500, 5000, -1, 42), 5000)*0.04*(0.3 + 0.7*np.abs(tono_p(L, 0.0833, 2.0)))
    x = base + oleaje + aire
    for p in (1.5, 4.5, 7.5, 10.5, 13.5, 16.5, 19.5, 22.5):        # latido lejano, lento, muy grave
        m = int(0.5*SR); tt = np.arange(m)/SR
        anillo(x, p, 0.6*np.sin(2*np.pi*(52 - 20*tt/0.5)*tt)*np.exp(-tt/0.12))
        anillo(x, p + 0.32, 0.35*np.sin(2*np.pi*(48 - 18*tt/0.5)*tt)*np.exp(-tt/0.1))
    return lp(x, 4000)
def cambio_camara():
    n = int(0.3*SR); tt = np.arange(n)/SR
    clic = np.sign(rng.randn(int(0.01*SR)))*0.8
    x = np.zeros(n); x[:len(clic)] += clic
    x += 0.5*hp(rng.randn(n), 1500)*np.exp(-tt/0.09)*np.minimum(1, tt/0.01)
    return x
def papel():
    x = np.zeros(int(0.7*SR))
    for p, d in [(0.0, 0.18), (0.2, 0.25), (0.45, 0.15)]:
        m = int(d*SR); b = bp(rng.randn(m), 1800, 7000)*np.sin(np.linspace(0, np.pi, m))**1.5*(0.5+0.5*rng.rand(m))
        x[int(p*SR):int(p*SR)+m] += b
    return x
def puerta():
    n = int(1.1*SR); tt = np.arange(n)/SR
    chirrido = bp(rng.randn(n), 600, 1400)*np.sin(np.pi*np.clip(tt/0.7, 0, 1))*0.4*(0.6+0.4*np.sin(2*np.pi*24*tt))
    golpe = np.sin(2*np.pi*(70+80*np.exp(-(tt-0.75)/0.03))*np.clip(tt-0.75, 0, None))*np.exp(-np.clip(tt-0.75, 0, None)/0.12)*(tt >= 0.75)
    return reverb(chirrido*(tt < 0.75)+golpe*1.1, 0.8, 0.2)
def pitido_plano():
    L = 5.5; n = int(L*SR); tt = np.arange(n)/SR
    x = np.sin(2*np.pi*1000*tt)*np.minimum(1, tt/0.02)*np.minimum(1, (L-tt)/0.6)
    return x+0.15*np.sin(2*np.pi*2000*tt)*np.minimum(1, tt/0.02)
def tono_revelacion():
    L = 5.5; n = int(L*SR); tt = np.arange(n)/SR
    x = sum(np.sin(2*np.pi*f*tt+i) for i, f in enumerate([110, 164.8, 220, 261.6, 277.2, 329.6]))/6
    sw = (tt/L)**2.0*np.minimum(1, (L-tt)/0.8)
    x = x*sw + 0.2*bp(rng.randn(n), 3000, 8000)*sw
    return reverb(x, 2.0, 0.35)
def latido():
    L = 3.6; n = int(L*SR); x = np.zeros(n)
    for k in range(4):
        base = k*0.9
        for off, niv in [(0.0, 1.0), (0.24, 0.65)]:
            m = int(0.22*SR); tt = np.arange(m)/SR
            th = np.sin(2*np.pi*(55+40*np.exp(-tt/0.03))*tt)*np.exp(-tt/0.08)*niv
            anillo(x, base+off, th)
    return lp(x, 400)

def susurro_derecha():
    """Susurro insistente y fuerte (bucle); en el juego se reproduce solo por el canal derecho."""
    return reverb(susurro_base(10, 34, 57), 1.0, 0.25)


def viento():
    """Viento en bucle: ruido de banda ancha con ráfagas lentas."""
    L = 14
    base = ruido_periodico(L, 120, 1400, -0.6, 77)
    racha = 0.55+0.45*tono_p(L, 1/7, 0.4)*(0.6+0.4*tono_p(L, 1/3.5, 1.1))
    silbido = 0.25*ruido_periodico(L, 900, 2200, 0, 78)*(0.5+0.5*tono_p(L, 1/4.7, 2.0))
    return base*racha+silbido


def pitidos(n):
    """N pitidos cortos (1000 Hz) y una pausa final; el 0 es un único tono largo y grave (440 Hz)."""
    if n == 0:
        L = 0.9; tt = np.arange(int(L*SR))/SR
        x = np.sin(2*np.pi*440*tt)*np.minimum(1, tt/0.02)*np.minimum(1, (L-tt)/0.05)
        return np.concatenate([x, np.zeros(int(1.8*SR))])
    d = 0.16; paso = 0.46
    tt = np.arange(int(d*SR))/SR
    p = np.sin(2*np.pi*1000*tt)*np.minimum(1, tt/0.01)*np.minimum(1, (d-tt)/0.02)
    pausa = np.zeros(int((paso-d)*SR))
    return np.concatenate([np.concatenate([p, pausa]) for _ in range(n)]+[np.zeros(int(1.8*SR))])


if __name__ == "__main__":
    import sys
    bucles = {
        "ambiente_recepcion": (ambiente_recepcion, 0.35), "ambiente_pasillo": (ambiente_pasillo, 0.35),
        "ambiente_vigilancia": (ambiente_vigilancia, 0.35), "ambiente_laboratorio": (ambiente_laboratorio, 0.35),
        "ambiente_oficina": (ambiente_oficina, 0.3), "ambiente_habitacion": (ambiente_habitacion, 0.35),
        "ambiente_pasillo_alterado": (ambiente_pasillo_alterado, 0.4),
        "ambiente_tramo_1": (lambda: ambiente_tramo(1), 0.3), "ambiente_tramo_2": (lambda: ambiente_tramo(2), 0.35),
        "ambiente_tramo_3": (lambda: ambiente_tramo(3), 0.4),
        "tono_grave": (tono_grave, 0.5), "susurro_fijo": (lambda: cerrar_bucle(susurro_fijo(), 12), 0.5), "musica_titulo": (lambda: cerrar_bucle(musica_titulo(), 32), 0.5),
        "latido": (latido, 0.8), "musica_modo3": (musica_modo3, 0.5), "viento": (viento, 0.5), "susurro_derecha": (lambda: cerrar_bucle(susurro_derecha(), 10), 0.85),
    }
    efectos = {
        "alerta_terminal": (alerta_terminal, 0.7), "detector_bip": (detector_bip, 0.6), "detector_alarma": (detector_alarma, 0.5), "aturdimiento": (aturdimiento, 0.45), "apagon_inicio": (apagon_inicio, 0.9), "apagon_fin": (apagon_fin, 0.8), "tecla": (tecla, 0.5), "susurro_terminal": (susurro_terminal, 0.6),
        "susurro_pasillo": (susurro_pasillo, 0.6), "estatica_breve": (estatica_breve, 0.6),
        "confirmacion": (confirmacion, 0.55), "error_terminal": (error_terminal, 0.65),
        "golpe_grave": (golpe_grave, 0.9), "suspiro_ataque": ((lambda: fantasma(2)), 0.9), **{"aliento_%d" % v: ((lambda v=v: aliento(v)), 0.9) for v in range(1, 6)}, **{"fantasma_%d" % v: ((lambda v=v: fantasma(v)), 0.9) for v in range(1, 6)}, **{"ave_%d" % v: ((lambda v=v: ave(v)), 0.9) for v in range(1, 6)}, **{"aah_%d" % v: ((lambda v=v: aah(v)), 0.9) for v in range(1, 6)}, **{"suspiro_%d" % v: ((lambda v=v: suspiro(v)), 0.8) for v in range(1, 6)}, **{"grito_%d" % v: ((lambda v=v: grito(v)), 0.95) for v in range(1, 6)}, "advertencia_entidad": (advertencia_entidad, 0.8),
        "pasos_entidad": (pasos_entidad, 0.9), "entidad_acecho": (entidad_acecho, 0.85),
        "cambio_camara": (cambio_camara, 0.5), "papel": (papel, 0.5), "puerta": (puerta, 0.7),
        # CAM 3: tantos pitidos como estrellas tiene la constelación del puzzle (4 a 9), en bucle
        **{"pitidos_%d" % n: ((lambda n=n: pitidos(n)), 0.5) for n in range(4, 10)},
        "pitido_plano": (pitido_plano, 0.5), "tono_revelacion": (tono_revelacion, 0.7),
    }
    # python3 audio.py nombre1 nombre2 -> genera solo esos
    for n, (f, p) in {**bucles, **efectos}.items():
        if len(sys.argv) > 1 and n not in sys.argv[1:]:
            continue
        guardar(n, f(), p)
        print("ok", n)
