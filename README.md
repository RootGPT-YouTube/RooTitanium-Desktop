# RooTitanium Desktop

A web browser for Linux with the comfortable interface of a phone, in a window you can resize as you like. It comes from [RooTitanium for Sailfish OS](https://github.com/RootGPT-YouTube/RooTitanium-SailfishOS) and works with mouse, keyboard and touch.

![RooTitanium's home page](immagini/home.png)

**[⬇ Download the latest version](https://github.com/RootGPT-YouTube/RooTitanium-Desktop/releases/latest)** · [English](#english) · [Italiano](#italiano)

---

## English

### What it does
- **Chrome extensions** (Manifest V3), installed straight from the Chrome Web Store.
- **Desktop or mobile sites**: the desktop version is the default, and your last choice is remembered.
- **Privacy**: rejects cookie banners and has private tabs; in Settings you can also hide the browser fingerprint, block third-party cookies and use secure DNS.
- **Page translation on your computer**: the text of the page never leaves it.
- **Reader mode**, tab groups, bookmarks, history, saving pages as PDF.
- **Touch friendly**: on-screen keyboard, selection handles, address bar at the top or bottom.
- **Updates from the app**: a notification tells you when a new version is out; tap it to install.

### Install
You need **Fedora 45**, on a 64-bit PC (`x86_64`) or an ARM device (`aarch64`).

1. Download the package for your computer from the [latest release](https://github.com/RootGPT-YouTube/RooTitanium-Desktop/releases/latest).
2. In the folder where you saved it:
   ```
   sudo dnf install ./rootitanium-desktop-*.rpm
   ```

Later versions arrive from the app. It asks GitHub once a day which version is the latest; you can turn this off in Settings › Updates.

Packages are signed. dnf doesn't check the signature of files you downloaded yourself; to check it, the second command must answer `digests signatures OK`:
```
sudo rpm --import https://raw.githubusercontent.com/RootGPT-YouTube/RooTitanium-Desktop/master/dati/aggiornamento/RPM-GPG-KEY-rootitanium-desktop
rpmkeys -K ./rootitanium-desktop-*.rpm
```

### Keyboard shortcuts
| Keys | Action |
|---|---|
| Ctrl+T / Ctrl+W | New tab / close tab |
| Ctrl+Shift+N | Private tab |
| Ctrl+Shift+T | Reopen the closed tab |
| Ctrl+Tab, Ctrl+1…9 | Switch tab |
| Ctrl+L | Address bar |
| Ctrl+F | Find in page |
| Ctrl+D / Ctrl+H / Ctrl+J | Bookmark / history / downloads |
| Ctrl++ / Ctrl+- / Ctrl+0 | Zoom |
| F11 | Full screen |

### Known limits
- Only uBlock Origin **Lite** works: Chromium no longer supports the classic version.
- Push notifications from sites are off.
- Tested on Fedora 45 with KDE Plasma on Wayland, on a PC and on an ARM tablet. Other desktops have not been tried.

### Engine
RooTitanium ships its own build of Qt WebEngine 6.140 (Chromium 140, with later security fixes backported), patched to run extensions; the rest of Qt comes from Fedora. Patches and build scripts are in [`motore/`](motore). The development notes, in Italian, are in [SVILUPPO.md](SVILUPPO.md).

### Problems and ideas
Open an [issue](https://github.com/RootGPT-YouTube/RooTitanium-Desktop/issues), telling us the version (menu ⋮ › Settings › About), your desktop environment and what you were doing.

### License
[GNU GPL v3 or later](LICENSE); third-party components are listed in [NOTICE.md](NOTICE.md). RooTitanium is developed by RootGPT with the help of artificial intelligence (Claude, by Anthropic). It comes without any warranty. It is not affiliated with Google, Fedora or The Qt Company.

---

## Italiano

### Cosa fa
- **Estensioni di Chrome** (Manifest V3), installate direttamente dal Chrome Web Store.
- **Siti in versione desktop o mobile**: si parte da quella desktop, poi vale la tua ultima scelta.
- **Privacy**: rifiuta i banner dei cookie e ha le schede anonime; dalle Impostazioni puoi anche nascondere l'impronta del browser, bloccare i cookie di terze parti e usare un DNS sicuro.
- **Traduzione delle pagine sul tuo computer**: il testo della pagina non esce mai da lì.
- **Modalità lettura**, gruppi di schede, segnalibri, cronologia, pagine salvate in PDF.
- **Comodo col tocco**: tastiera a schermo, pallini di selezione, barra degli indirizzi in alto o in basso.
- **Aggiornamenti dall'app**: una notifica ti avvisa quando esce una versione nuova; toccala per installarla.

### Installazione
Serve **Fedora 45**, su un PC a 64 bit (`x86_64`) o un dispositivo ARM (`aarch64`).

1. Scarica il pacchetto per il tuo computer dall'[ultima release](https://github.com/RootGPT-YouTube/RooTitanium-Desktop/releases/latest).
2. Nella cartella in cui l'hai salvato:
   ```
   sudo dnf install ./rootitanium-desktop-*.rpm
   ```

Le versioni successive arrivano dall'app, che una volta al giorno chiede a GitHub qual è l'ultima. Si spegne da Impostazioni › Aggiornamenti.

I pacchetti sono firmati. dnf non controlla la firma dei file scaricati a mano; per farlo tu, il secondo comando deve rispondere `digest firme OK`:
```
sudo rpm --import https://raw.githubusercontent.com/RootGPT-YouTube/RooTitanium-Desktop/master/dati/aggiornamento/RPM-GPG-KEY-rootitanium-desktop
rpmkeys -K ./rootitanium-desktop-*.rpm
```

### Scorciatoie da tastiera
| Tasti | Azione |
|---|---|
| Ctrl+T / Ctrl+W | Nuova scheda / chiudi scheda |
| Ctrl+Shift+N | Scheda anonima |
| Ctrl+Shift+T | Riapri la scheda chiusa |
| Ctrl+Tab, Ctrl+1…9 | Cambia scheda |
| Ctrl+L | Barra degli indirizzi |
| Ctrl+F | Cerca nella pagina |
| Ctrl+D / Ctrl+H / Ctrl+J | Segnalibro / cronologia / download |
| Ctrl++ / Ctrl+- / Ctrl+0 | Zoom |
| F11 | Schermo intero |

### Limiti noti
- Funziona solo uBlock Origin **Lite**: Chromium non supporta più la versione classica.
- Le notifiche push dei siti sono spente.
- Provato su Fedora 45 con KDE Plasma su Wayland, su un PC e su un tablet ARM. Altri ambienti desktop non sono stati provati.

### Motore
RooTitanium include una propria versione di Qt WebEngine 6.140 (Chromium 140, con le correzioni di sicurezza successive), modificata per far funzionare le estensioni; il resto di Qt è quello di Fedora. Patch e script di compilazione sono in [`motore/`](motore), gli appunti di sviluppo in [SVILUPPO.md](SVILUPPO.md).

### Problemi e idee
Apri una [segnalazione](https://github.com/RootGPT-YouTube/RooTitanium-Desktop/issues) indicando la versione (menù ⋮ › Impostazioni › Informazioni), l'ambiente desktop e cosa stavi facendo.

### Licenza
[GNU GPL v3 o successiva](LICENSE); i componenti di terze parti sono elencati in [NOTICE.md](NOTICE.md). RooTitanium è sviluppato da RootGPT con l'aiuto dell'intelligenza artificiale (Claude, di Anthropic). È fornito senza alcuna garanzia. Non è affiliato a Google, Fedora o The Qt Company.
