# Busca el video en vivo de cada canal en YouTube y lo guarda en tv.json (lo usa el reloj del iPad)
import json, re, urllib.request

CANALES = [
    ("TN", "UCj6PcyLvpnIRT_2W_mwa9Aw"),
    ("C5N", "UCFgk2Q2mVO1BklRQhSv6p0w"),
    ("LN+", "UCba3hpU7EFBSk817y9qZkiA"),
    ("A24", "UCR9120YBAqMfntqgRTKmkjQ"),
    ("Canal 26", "UCrpMfcQNog595v5gAS-oUsQ"),
    ("TV Pública", "UCs231K71Bnu5295_x0MB5Pg"),
]

def vivo(cid):
    req = urllib.request.Request("https://www.youtube.com/channel/%s/live" % cid,
                                 headers={"User-Agent": "Mozilla/5.0", "Accept-Language": "es-AR"})
    html = urllib.request.urlopen(req, timeout=20).read().decode("utf-8", "ignore")
    m = re.search(r'<link rel="canonical" href="https://www\.youtube\.com/watch\?v=([\w-]{11})"', html)
    return m.group(1) if m else None

try:
    viejo = {c["n"]: c for c in json.load(open("tv.json", encoding="utf-8"))["canales"]}
except Exception:
    viejo = {}
salida = []
for n, cid in CANALES:
    try:
        v = vivo(cid)
    except Exception:
        v = None
    if not v and n in viejo:
        v = viejo[n].get("v")   # si falla la búsqueda, queda el último conocido
    salida.append({"n": n, "canal": cid, "v": v})
json.dump({"canales": salida}, open("tv.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(salida)
