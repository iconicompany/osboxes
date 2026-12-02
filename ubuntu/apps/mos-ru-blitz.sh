#!/bin/bash
# Вход на mos.ru по КЭП: плагин Blitz Smart Card Plugin + его расширение для Chrome/Яндекс/Chromium.
# Инструкция mos.ru: https://login.mos.ru/public/legal_sudir_plugin.pdf
# Расширения нет в Chrome Web Store («Продукт недоступен»), поэтому оно ставится распакованным
# из CRX Google; в manifest вписывается ключ из CRX, чтобы ID был pomekhchngaooffdadfjnghfkaeipoba —
# только его пускает native host плагина.
set -euo pipefail
EXT_ID=pomekhchngaooffdadfjnghfkaeipoba
EXT_DIR=${EXT_DIR:-$HOME/.local/share/blitz-extension}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 1. Плагин (native host и PKCS#11 Рутокен/JaCarta) — deb с login.mos.ru
wget -qO "$tmp/BlitzScPlugin.deb" https://login.mos.ru/sps/public/assets/plugins/sc/deb/BlitzScPlugin.deb
dpkg-deb -I "$tmp/BlitzScPlugin.deb" >/dev/null
sudo apt-get install -y pcscd libccid "$tmp/BlitzScPlugin.deb"

# 2. postinst регистрирует host только для Google Chrome — копируем для Chromium и Яндекс Браузера
host=/etc/opt/chrome/native-messaging-hosts/ru.reaxoft.firewyrmhost.json
for dir in /etc/chromium/native-messaging-hosts /etc/opt/yandex/browser/native-messaging-hosts; do
  sudo install -D -m 644 "$host" "$dir/ru.reaxoft.firewyrmhost.json"
done

# 3. Расширение: CRX с сервера обновлений Google → распакованный каталог с ключом
wget -qO "$tmp/ext.crx" \
  "https://clients2.google.com/service/update2/crx?response=redirect&prodversion=140.0&acceptformat=crx3&x=id%3D${EXT_ID}%26uc"
rm -rf "$EXT_DIR"
python3 -I - "$tmp/ext.crx" "$EXT_DIR" "$EXT_ID" <<'PY'
import base64, hashlib, io, json, struct, sys, zipfile
crx, out, want = sys.argv[1:4]
b = open(crx, "rb").read()
assert b[:4] == b"Cr24", "не CRX"
hl = struct.unpack("<I", b[8:12])[0]
header = b[12:12 + hl]

def varint(s, i):
    r = sh = 0
    while True:
        c = s[i]; i += 1; r |= (c & 0x7F) << sh; sh += 7
        if c < 0x80:
            return r, i

def fields(s):
    i = 0
    while i < len(s):
        k, i = varint(s, i)
        if k & 7 == 2:
            n, i = varint(s, i); yield k >> 3, s[i:i + n]; i += n
        else:
            _, i = varint(s, i)

def ext_id(pk):
    return "".join(chr(97 + int(c, 16)) for c in hashlib.sha256(pk).hexdigest()[:32])

# CrxFileHeader.sha256_with_rsa (поле 2) → AsymmetricKeyProof.public_key (поле 1)
key = next(pk for f, v in fields(header) if f == 2 for pk in [dict(fields(v))[1]] if ext_id(pk) == want)
zipfile.ZipFile(io.BytesIO(b[12 + hl:])).extractall(out)
m = json.load(open(f"{out}/manifest.json"))
m["key"] = base64.b64encode(key).decode()
json.dump(m, open(f"{out}/manifest.json", "w"), ensure_ascii=False, indent=1)
print(m["name"], m["version"], "→", out)
PY
# Chrome не грузит распакованное с каталогами на «_», кроме _locales
rm -rf "$EXT_DIR/_metadata"

cat <<EOF
Готово. В браузере: chrome://extensions/ → «Режим разработчика» → «Загрузить распакованное расширение» → $EXT_DIR
ID должен быть $EXT_ID. Перезапустить браузер, вставить токен, войти на mos.ru → «Электронная подпись».
EOF
