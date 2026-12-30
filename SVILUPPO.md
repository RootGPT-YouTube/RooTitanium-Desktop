# RooTitanium Desktop — appunti di sviluppo

RooTitanium per Linux: interfaccia da telefono in una finestra ridimensionabile,
siti in versione desktop la prima volta, poi vale l'ultima scelta («Versione desktop» nel menù ⋮).

- `app/`: sorgenti, partiti da `smoke-test/` di RooTitanium SailfishOS 3.8-1 (commit b284503).
  In `main.cpp` il codice solo per il telefono sta dentro `RT_SAILFISH`.
- `compila.sh`: compila l'app contro il nostro motore, se c'è, o quello della distribuzione → `build/rootitanium-desktop`.
- `scratch/`: header Qt estratti dai pacchetti `-devel` (rigenerabile).
- Dati dell'utente: `~/.local/share/rootitanium-desktop`, cache in `~/.cache/rootitanium-desktop`.

**RPM: stessa Version del pacchetto SailfishOS** (`harbour-rootitanium.spec`, oggi 3.8), uguale ad `appVersion`
in `app/test.qml`. La Release cresce per conto suo a ogni correzione solo desktop (oggi 3.8-3): gli
aggiornamenti dall'app vedono solo un numero nuovo, quindi mai ripubblicare lo stesso.

**Aggiornamenti dall'app** (`RtUpdater` in `main.cpp`, `dati/aggiornamento/`): una volta al giorno legge l'ultima
release di `RootGPT-YouTube/RooTitanium-Desktop`; al tocco sulla notifica scarica l'RPM, ne controlla la firma e lo installa
con `pkexec`. Serve il repo pubblico, tag `v<Version>-<Release>` e RPM col nome originale. Prova: `RT_AGGIORNA_PROVA=<url json>`.
**Firma:** `firma.sh` (lo chiama `fai-rpm.sh`), in contenitore. Chiave privata in `~/.local/share/rootitanium-firma`,
mai nel progetto: persa quella, le copie già installate rifiutano gli aggiornamenti.

## Da fare
1. ✅ Avvio su x86_64 con il motore di Fedora.
2. ✅ Icona e voce di menù (`voce-menu.sh`, `voce-menu.sh togli`), clic sulle notifiche dei siti,
   secondo lancio che porta avanti la finestra, «Versione desktop» anche a finestra stretta (1080 px CSS).
   ✅ Scorciatoie da tastiera, «Apri con…» (portale OpenURI), Home a due colonne in versione desktop,
   scelta desktop/mobile e misura della finestra ricordate.
   ✅ Testi adattati al PC. RPM: `./fai-rpm.sh` → `RPMS/`.
   ⛔ Estensioni bloccate con il motore di Fedora: accenderne una fa cadere l'app (lo cura la patch 0313,
   che serve anche al filtro di uBlock Origin Lite). Si sbloccano da sole col nostro motore
   (`extensionsSupported()`). Gli zip li scompatta l'app: il motore di Fedora non li apre.
3. ✅ Motore nostro (`motore/`, QtWebEngine 6.140.1 con `patches/`) per x86_64 e aarch64, estensioni comprese.
4. ✅ Prova sul Mi Pad 4 (30 dic 2026, Fedora 45 KDE, Wayland, scala 1,5): installazione, sandbox, GPU (Adreno 512, WebGL),
   tocco, scorrimento a 60 fps, H.264/VP9, YouTube, estensioni dal Web Store, rotazione, tastiera a schermo.
   Corretto lì: tastiera che non si apriva nei campi delle pagine (`RtWaylandIm` in `main.cpp`: Qt 6.12.1 non manda `enable`
   se l'oggetto col fuoco non cambia); pannello delle estensioni largo quanto chiede l'estensione (440-800 px).
   Home in versione desktop rifatta: colonna centrata, infinito dorato (scelta dell'utente), cronologia su due colonne.
   Da provare con l'utente: audio, dita vere (pizzico), accesso a Proton Pass (casella «Cerca» misurata su una testata ricostruita).
5. Repository dnf nostro (Discover), con metadati AppStream; Flatpak; Web Push (spento, `RT_PUSH=1` per provarlo).
6. ✅ Senza bus di sessione D-Bus l'app parte lo stesso (il doppio avvio lo ferma `istanza.lock` nella cartella dati).
   Prova: `scratch/prova-bus.sh CARTELLA`. Negli RPM dal 30 dic 2026 mattina; quelli della notte sono in `scratch/rpm-notte/`.
7. ✅ Copia negli appunti (3.8-3): in QtWebEngine `navigator.clipboard.writeText()` chiede un permesso, a cui il pannello
   delle estensioni non rispondeva. Ora `javascriptCanAccessClipboard` è acceso in schede e pannello; per leggere serve ancora
   il permesso. Provato dall'utente con Proton Pass sul PC. Da fare: `readText()` dal pannello resta senza risposta.
8. ✅ Tastiera a schermo (3.8.1-1): non compariva passando fra pagina, barra degli indirizzi e pannello di un'estensione, perché Qt
   chiede di mostrarla prima di `disable`/`enable`. `RtWaylandIm` ripete la richiesta dopo, se c'è stato un tocco da meno di 1 s.
   Sul Mi Pad 4, 5 passaggi: 1 riuscito prima, 5 dopo. «Cerca» di Proton Pass vero confermato dall'utente sul tablet il 30 dic 2026.

## Rifare il motore e i pacchetti
`motore/estrai.sh`, poi in `motore/`: `costruisci.sh configura`, `J=9 MEM=25g ./notte.sh`, `costruisci.sh installa`,
`fai-bundle.sh`; infine `./fai-rpm.sh`. Per il tablet mettere `ARCH=aarch64` davanti a ogni comando e, prima
dell'RPM, `ARCH=aarch64 motore/costruisci.sh app`. Mai cambiare `dentro.sh` durante una build.
Dopo `estrai.sh`, con Python 3.15: sostituire i tre `six.py` di Chromium (`third_party/six/src`, `wpt_tools/wpt/tools/third_party/six`, `catapult/third_party/six`) con link a quello di sistema.
