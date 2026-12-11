#!/usr/bin/env bash
set -euo pipefail
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
[[ $EUID -eq 0 ]] || { echo 'Run sudo bash scripts/install.sh inside the NEW Debian VM.'; exit 1; }
[[ -d /run/systemd/system ]] || { echo 'This installer requires systemd.'; exit 1; }
for path in /opt/fernbox /var/lib/fernbox-data /etc/systemd/system/fernbox.service; do
  [[ ! -e "$path" && ! -L "$path" ]] || { echo "Existing path: $path. Refusing fresh install."; exit 1; }
done
if getent passwd fernbox >/dev/null || getent group fernbox >/dev/null; then echo 'Existing fernbox account/group; refusing fresh install.'; exit 1; fi
/usr/bin/node --input-type=module -e "import {DatabaseSync} from 'node:sqlite';import {crc32} from 'node:zlib';if(typeof crc32!=='function')process.exit(1);const d=new DatabaseSync(':memory:');d.close()" || { echo 'Use a supported, updated Node.js 22 LTS with SQLite and crc32.'; exit 1; }
/usr/bin/python3 -I -c 'import PIL' || { echo 'Install python3-pil.'; exit 1; }
command -v curl >/dev/null
if ss -ltnH 'sport = :8766' | grep -q .; then echo 'Port 8766 is occupied. Stop and investigate.'; exit 1; fi
printf 'Fresh install creates /opt/fernbox, /var/lib/fernbox-data, a dedicated non-login account and a systemd service. It does NOT configure Tailscale or touch Windows.\n'
read -r -p 'Type INSTALL to continue: ' confirm
[[ $confirm == INSTALL ]] || exit 1
useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin fernbox
install -d -m 0750 -o root -g fernbox /opt/fernbox /opt/fernbox/app
for f in server.mjs app.js index.html style.css icon.svg sw.js setup.mjs; do
  install -m 0640 -o root -g fernbox "app/$f" "/opt/fernbox/app/$f"
done
/usr/bin/node /opt/fernbox/app/setup.mjs /var/lib/fernbox-data
chown root:fernbox /opt/fernbox/app/config.json
chmod 0640 /opt/fernbox/app/config.json
# The setup just created this directory; it is never an existing directory.
chown -R fernbox:fernbox /var/lib/fernbox-data
install -m 0644 -o root -g root scripts/fernbox.service /etc/systemd/system/fernbox.service
systemctl daemon-reload
systemctl enable --now fernbox.service
for i in {1..30}; do
  code=$(curl --max-time 2 -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8766/api/status || true)
  if [[ $code == 401 ]] && systemctl is-active --quiet fernbox.service; then
    echo 'Fernbox is running locally; unauthenticated API correctly returns 401.'; exit 0
  fi
  sleep 1
done
echo 'Startup not verified. Do not configure remote access. Check sudo journalctl -u fernbox -n 60 --no-pager.' >&2
exit 1
