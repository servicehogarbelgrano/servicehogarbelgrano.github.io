# Busca el video en vivo de cada canal en YouTube y lo guarda en tv.json (lo usa el reloj del iPad)
import json, re, urllib.request

CANALES = [
    ("TN", "UCj6PcyLvpnIRT_2W_mwa9Aw"),
    ("C5N", "UCFgk2Q2mVO1BklRQhSv6p0w"),
    ("LN+", "UCba3hpU7EFBSk817y9qZkiA"),
    ("A24", "UCR9120YBAqMfntqgRTKmkjQ"),
    ("Canal 26", "UCrpMfcQNog595v5gAS-oUsQ"),
    ("TV Pública", "UCs231K71Bnu5295_x0MB5Pg"),
    ("Canal 9", "UCUT4NmGqjrVpKf2JyiS_bbA"),
    ("Crónica TV", "UCT7KFGv6s2a-rh2Jq8ZdM1g"),
    ("Canal de la Ciudad", "UCOV_Vx1baZJY9Tfvgm-UI3w"),
    ("Pelis de acción", "UC9siLvJBvmESA3zNS9Jnxbw"),
    ("Adrenalina Pura", "UCzmWjMOI7_ycJ3JFAXSrM7A"),
    ("TodoCine", "UCNaBqvbgUDVSP3TLLolknwg"),
    ("Suspenso", "UCkw_YisZMwl8OZ8ADL1ZazA"),
    ("Romance", "UCcLzwVXQXSFlWYzhnYTaWqw"),
    ("Cine mexicano", "UCVfDJV9G7Rbfo7dJRIKKanw"),
    ("Cine clásico", "UCCkCJ01rng-S0WY_vEvOuew"),
    ("Luzu TV", "UCTHaNTsP7hsVgBxARZTuajw"),
    ("Olga", "UC7mJ2EDXFomeDIRFu5FtEbA"),
    ("Quiero Música", "UC_-fqnv3Rp8k9VJ06_aDIHg"),
    ("LN 104.9 Música", "UCwFdmeWekV3uGthAJENUu7A"),
    ("Éxitos latinos", "UCV_-bBDBHoPC2yzd7QKjSWw"),
    ("Cumbia", "UCKJTZ-XqjoGz8hwwq1vz7WQ"),
    ("Salsa", "UCnz5F49FHMd35MRzNkhETdQ"),
    ("70s y 80s", "UCCTVoz8uUBKn4TUKntJacng"),
    ("Rock clásico", "UCx3H_0xNy6vB_RUtG-_7Hhw"),
    ("Jazz piano", "UCJhjE7wbdYAae1G25m0tHAA"),
    ("Lofi relax", "UCSJ4gkVC6NrvII8umztf0Ow"),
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
