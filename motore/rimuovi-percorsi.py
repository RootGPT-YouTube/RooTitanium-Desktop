#!/usr/bin/env python3
"""Sostituisce il percorso della cartella di build con uno neutro della STESSA
lunghezza, dentro le librerie: niente nomi utente nel pacchetto."""
import sys
a=sys.argv[1].encode(); b=(b'/'+b'rt-build/'*50)[:len(a)-1]+b'_'
for f in sys.argv[2:]:
    d=open(f,'rb').read(); n=d.count(a)
    if n: open(f,'r+b').write(d.replace(a,b)); print(n,f)
