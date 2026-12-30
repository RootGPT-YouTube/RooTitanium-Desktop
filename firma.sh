#!/bin/bash
# Firma gli RPM indicati (o quelli in RPMS/) e controlla il risultato con la chiave pubblica.
# Chiave privata: ~/.local/share/rootitanium-firma, mai nel progetto né su GitHub.
set -e
R=$(cd "$(dirname "$0")" && pwd); K=${FIRMA:-$HOME/.local/share/rootitanium-firma}; IMG=rt-firma:fc45
[ -d "$K" ] || { echo "manca la chiave di firma in $K"; exit 1; }
[ $# -gt 0 ] || set -- "$R"/RPMS/*.rpm
podman image exists $IMG || podman build --platform linux/amd64 -t $IMG -f "$R/pacchetto/Containerfile.firma" "$R/pacchetto"
T=$(mktemp -d "$R/scratch/firma.XXXX"); trap 'rm -rf "$T"' EXIT
cp "$@" "$T/"
podman run --rm --network=none --userns=keep-id --security-opt label=disable -v "$K:/chiave" -v "$T:/rpm" -e GNUPGHOME=/chiave -e HOME=/tmp $IMG \
  bash -c 'id=$(gpg --list-secret-keys --with-colons | awk -F: "/^fpr/{print \$10; exit}"); rpmsign --define "_openpgp_sign gpg" --define "_gpg_name $id" --resign /rpm/*.rpm; e=$?; gpgconf --kill all; exit $e'
rpmkeys --dbpath "$T/db" --import "$R/dati/aggiornamento/RPM-GPG-KEY-rootitanium-desktop"
for f in "$@"; do
  rpmkeys --dbpath "$T/db" --define '_pkgverify_level all' -K "$T/$(basename "$f")" || { echo "firma non valida: $f"; exit 1; }
  mv "$T/$(basename "$f")" "$f"
done
