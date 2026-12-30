#!/bin/bash
# Compila con ripresa: se il compilatore viene ucciso (memoria) riparte con meno processi.
cd "$(dirname "$0")"; S=; [ "${ARCH:-x86_64}" = x86_64 ] || S=-$ARCH; rm -f log/esito$S
for j in ${GIRI:-9 7 5}; do
  sed -i -E "s#ninja -j[0-9]+ -C#ninja -j$j -C#g" build$S/build.ninja
  J=$j ./costruisci.sh compila; rc=$?
  cp log/compila$S.log log/compila$S-j$j.log
  [ $rc = 0 ] && break
  grep -qE 'Killed|terminated signal|signal terminated|Cannot allocate memory|out of memory' log/compila$S.log || [ $rc = 137 ] || break
done
echo "$rc" > log/esito$S; exit $rc
