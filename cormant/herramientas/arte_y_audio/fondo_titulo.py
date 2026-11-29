"""Fondos del título (edificio de Cormant, nítido, como el archivo original).
Uso: python3 fondo_titulo.py
Copia los renders 1280x720 de fuentes/ a assets/fondos:
  titulo_nitido.png                 -> titulo.png             (edificio normal)
  titulo_macabro_nitido.png         -> titulo_macabro.png     (edificio macabro, farola encendida)
  titulo_macabro_apagado_nitido.png -> titulo_macabro_apagado.png (farola apagada)
Ya no hay cartel aparte ni niveles de borroso: el cartel se ve nítido en el propio fondo."""
import os, shutil

aqui = os.path.dirname(os.path.abspath(__file__))
carpeta = os.path.join(aqui, "..", "..", "assets", "fondos")
for fuente, salida in (("titulo_nitido.png", "titulo.png"),
                       ("titulo_macabro_nitido.png", "titulo_macabro.png"),
                       ("titulo_macabro_apagado_nitido.png", "titulo_macabro_apagado.png")):
    shutil.copyfile(os.path.join(aqui, "fuentes", fuente), os.path.join(carpeta, salida))
    print("ok", salida)
