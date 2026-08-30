#!/bin/sh
set -eu

umask 077

mkdir -p backups navimesh patches tmp
ln -sfn /opt/kawari/resources resources
ln -sfn /opt/kawari/liboodle-network-shared.so liboodle-network-shared.so

if [ ! -r config.yaml ]; then
    echo "Kawari configuration is missing at /var/lib/kawari/config.yaml" >&2
    exit 1
fi

if [ ! -r /game/ffxivgame.ver ]; then
    echo "FFXIV game data is not readable at /game" >&2
    exit 1
fi

exec /opt/kawari/kawari-run
