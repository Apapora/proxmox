#!/usr/bin/env bash
# Release the media LXC's deleted space back to the shared thin pool, weekly.
#
# Deleting files inside LXC 104 frees space for that container only. The thin
# pool still counts the blocks as used until they are trimmed, so the other
# guests can't use them. An unprivileged LXC can't trim its own disks, so the
# timer runs on the Proxmox host.
#
# Run on the Proxmox host as root. Idempotent: safe to re-run after edits.

set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "must run as root on the Proxmox host"; exit 1; }

echo "==> Writing fstrim-media.service"
cat > /etc/systemd/system/fstrim-media.service <<'EOF'
[Unit]
Description=Release deleted space from the media container (LXC 104) to the thin pool

[Service]
Type=oneshot
ExecStart=/usr/sbin/pct fstrim 104
EOF

echo "==> Writing fstrim-media.timer"
cat > /etc/systemd/system/fstrim-media.timer <<'EOF'
[Unit]
Description=Weekly space release for the media container (LXC 104)

[Timer]
OnCalendar=Sun *-*-* 04:00:00
Persistent=true

[Install]
WantedBy=timers.target
EOF

echo "==> Enabling the timer"
systemctl daemon-reload
systemctl enable --now fstrim-media.timer

echo "==> Done. Next run:"
systemctl list-timers fstrim-media.timer --no-pager
