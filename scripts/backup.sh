#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID -eq 0 ]] || { echo 'Run with sudo.'; exit 1; }
[[ $# -eq 1 ]] || { echo 'Usage: sudo bash scripts/backup.sh /mnt/dedicated-backup'; exit 1; }
dest=$(realpath -e -- "$1")
[[ -d $dest ]] && mountpoint -q -- "$dest" || { echo 'Destination must be a mounted dedicated backup filesystem.'; exit 1; }
[[ $dest != / && $dest != /var/lib/fernbox-data && $dest != /opt/fernbox ]] || exit 1
[[ $(stat -c %d "$dest") != $(stat -c %d /var/lib/fernbox-data) ]] || { echo 'Backup destination must be a different filesystem; verify it is on a different physical disk.'; exit 1; }
[[ $(stat -c %d "$dest") != $(stat -c %d /opt/fernbox/app) ]] || { echo 'Backup destination must not be the application filesystem.'; exit 1; }
[[ -f /opt/fernbox/app/config.json && -f /var/lib/fernbox-data/.fernbox ]] || { echo 'No installed Fernbox found.'; exit 1; }
required=$(du -sb /var/lib/fernbox-data /opt/fernbox/app/config.json | awk '{s+=$1} END{printf "%.0f",s+104857600}')
available=$(df -B1 --output=avail "$dest" | tail -1 | tr -d ' ')
(( available > required )) || { echo 'Not enough backup filesystem space.'; exit 1; }
read -r -p 'Finish ALL transfers first. Stop Fernbox temporarily and create a confidential backup? Type BACKUP: ' answer
[[ $answer == BACKUP ]] || exit 1
was_active=0
if systemctl is-active --quiet fernbox; then was_active=1; fi
restore_service(){ if [[ $was_active == 1 ]]; then systemctl start fernbox || echo 'WARNING: restart failed; inspect journal.' >&2; fi; }
trap restore_service EXIT
systemctl stop fernbox
if systemctl is-active --quiet fernbox; then echo 'Service did not stop'; exit 1; fi
name="fernbox-$(date -u +%Y%m%dT%H%M%SZ)-$(cat /proc/sys/kernel/random/uuid).tar.gz"
partial=$(mktemp --tmpdir="$dest" .fernbox-backup.XXXXXXXX)
tar -C / -czf "$partial" opt/fernbox/app/config.json var/lib/fernbox-data
# Test archive readability; full recovery still must be tested separately.
tar -tzf "$partial" >/dev/null
mv -n -- "$partial" "$dest/$name"
(cd "$dest"; sha256sum "$name" > "$name.sha256")
echo "Backup created: $dest/$name"
echo 'Protect the archive; it contains your private files and login/security material.'
