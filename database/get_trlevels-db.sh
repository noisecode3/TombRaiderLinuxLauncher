#!/bin/bash
set -e
cd "$(dirname "$0")"

wget -c \
  "https://github.com/noisecode3/trlevels-db/releases/download/0.9.0/tombll.db"

if echo '1242a20d7e92fd9dbc0d68fcace67b912c3c87fd9c7d0277575a69185fd9d609  tombll.db' | sha256sum --check; then
  echo "Download and checksum verification complete."
else
  echo "SHA-256 verification failed; deleting tombll.db." >&2
  rm -f tombll.db
  exit 1
fi
