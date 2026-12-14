# Deploying the collector (Hetzner CAX11, Ubuntu/Debian)

Draft, unverified on a live host. Host: `collector.humanpace.win` (DNS only, not proxied).
Read `docs/analytics/remote-operations.md` first. Nothing here sets `RELEASE`; the client stays
unable to upload until a reviewed collecting release fills it in.

```sh
# 1. packages and user
apt update && apt install -y python3 sqlite3 git caddy ufw
useradd --system --home /opt/human-pace --shell /usr/sbin/nologin pace

# 2. code (pin to a reviewed commit)
git clone https://github.com/apostelis/human-pace /opt/human-pace
git -C /opt/human-pace checkout <reviewed-commit>

# 3. private directories; journal lives apart from event data and backups
install -d -o pace -g pace -m 700 /srv/human-pace /srv/human-pace-deletions /srv/human-pace-backups
install -d -o root -g pace -m 750 /srv/human-pace-secrets
head -c 48 /dev/urandom > /srv/human-pace-secrets/collector.key
chown root:pace /srv/human-pace-secrets/collector.key && chmod 640 /srv/human-pace-secrets/collector.key
# Back the key up off-box NOW; losing it blocks deletion and registration recovery.

# 4. services
cp /opt/human-pace/deploy/*.service /opt/human-pace/deploy/*.timer /etc/systemd/system/
cp /opt/human-pace/deploy/Caddyfile /etc/caddy/Caddyfile
systemctl daemon-reload
systemctl enable --now human-pace-collector human-pace-maintenance.timer human-pace-backup.timer
systemctl reload caddy

# 5. host firewall (also keep the Hetzner firewall)
ufw allow 22/tcp && ufw allow 80/tcp && ufw allow 443/tcp && ufw enable
```

Verify:

```sh
systemctl status human-pace-collector
curl -si https://collector.humanpace.win/v1/events      # expect an auth/route error, not a TLS error
curl -si https://collector.humanpace.win/               # expect 404
```

Still to do by hand: copy the journal and checkpoint to separate storage you control; replace the
placeholder alert unit with real mail/webhook; run a restore drill; confirm Hetzner snapshots/backups
follow the 30-day policy; check the Caddy `log` and journald settings keep no payloads or
credentials; confirm Caddy's `X-Forwarded-For` handling against the `--trusted-proxy` behaviour.
