#!/bin/sh
# Daily standalone SQLite snapshot via the backup API; deletes snapshots older than 30 days.
# Do not back up the deletion journal here: it must be stored separately and never rolled back with these snapshots.
set -eu
dir=/srv/human-pace-backups
stamp=$(date -u +%Y%m%dT%H%M%SZ)
tmp="$dir/.partial-$stamp"
sqlite3 /srv/human-pace/events.sqlite3 ".backup '$tmp'"
chmod 600 "$tmp"
mv "$tmp" "$dir/events-$stamp.sqlite3"
find "$dir" -name 'events-*.sqlite3' -mtime +30 -delete
find "$dir" -name '.partial-*' -mtime +1 -delete
