#!/bin/bash
# Motore x86_64 nel contenitore Fedora 45, con guardia termica VRM.
#   ./costruisci.sh configura | compila | installa
# Regimi: J=16 SOGLIA_STOP=90 (concordato con l'utente). Oltre alla guardia
# di questo script resta attiva vrm-guardia.service, che agisce sull'intera CPU.
set -u
D=$(cd "$(dirname "$0")" && pwd)
J=${J:-16}; SOGLIA_STOP=${SOGLIA_STOP:-90}; SOGLIA_RIPRESA=${SOGLIA_RIPRESA:-60}
CORE_RIDOTTI=${CORE_RIDOTTI:-2}; MEM=${MEM:-26g}; INTERVALLO=10
A=${ARCH:-x86_64}; C=rt-motore-build; IMG=rt-motore:fc45; G=$D/log/guardia.log; SUF=
[ $A = x86_64 ] || { C=$C-$A; IMG=$IMG-$A; G=$D/log/guardia-$A.log; SUF=-$A; }
vrm(){ sensors it8689-isa-0a40 2>/dev/null | awk -F'[+.]' '/^VRM:/{print $2}'; }
nota(){ echo "$(date '+%F %T')  $*" | tee -a "$G"; }
fase=${1:?fase}; LOG=$D/log/$fase$SUF.log
[ -n "$(vrm)" ] || { nota "sensore VRM illeggibile: non parto"; exit 1; }
podman rm -f $C >/dev/null 2>&1
nota "=== $fase: -j$J, stop ${SOGLIA_STOP} °C, ripresa ${SOGLIA_RIPRESA} °C, memoria $MEM, VRM $(vrm) °C ==="
podman run --name $C --cpus "$J" --memory "$MEM" --pids-limit -1 --userns=keep-id --security-opt label=disable \
  -v "${D%/*}:${D%/*}" -w "$D" -e J="$J" -e HOME=/tmp -e ARCH="$A" $IMG bash "$D/dentro.sh" "$fase" > "$LOG" 2>&1 &
P=$!; ridotto=0; pause=0; max=0; ultimo=0
trap 'nota "interrotto"; podman kill $C >/dev/null 2>&1; exit 130' INT TERM
while kill -0 $P 2>/dev/null; do
  t=$(vrm)
  if [ -z "$t" ]; then nota "lettura VRM fallita"; else
    [ "$t" -gt "$max" ] && max=$t
    if [ $ridotto = 0 ] && [ "$t" -ge "$SOGLIA_STOP" ]; then
      podman update --cpus "$CORE_RIDOTTI" $C >/dev/null 2>>"$G" && ridotto=1 && pause=$((pause+1)) && nota "VRM $t °C: ridotto a $CORE_RIDOTTI core"
    elif [ $ridotto = 1 ] && [ "$t" -le "$SOGLIA_RIPRESA" ]; then
      podman update --cpus "$J" $C >/dev/null 2>>"$G" && ridotto=0 && nota "VRM $t °C: di nuovo $J core"
    fi
    ora=$(date +%s)
    if [ $((ora-ultimo)) -ge 600 ]; then
      nota "VRM $t °C (max $max), pause $pause, mem libera $(free -m | awk '/^Mem/{print $7}') MB, $(grep -oE '\[[0-9]+/[0-9]+\]' "$LOG" | tail -1)"; ultimo=$ora
    fi
  fi
  sleep $INTERVALLO
done
wait $P; rc=$?
nota "=== $fase finita, exit $rc, VRM max $max °C, pause $pause ==="
exit $rc
