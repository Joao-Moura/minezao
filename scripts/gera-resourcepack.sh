#!/bin/sh
set -eu
mkdir -p dist
rm -f dist/textura-jombastica.zip
(cd resourcepack && zip -qr -X ../dist/textura-jombastica.zip .)
SHA1=$(sha1sum dist/textura-jombastica.zip | cut -d' ' -f1)
sed -i "s/RESOURCE_PACK_SHA1: .*/RESOURCE_PACK_SHA1: \"$SHA1\"/" docker-compose.yml
echo "RESOURCE_PACK_SHA1: $SHA1"
