# Multibox für Azeroth Survivors: Reborn – Downloads

Hier liegen nur die fertigen Dateien. Multibox und der Empfänger holen sich ihre Updates von hier.

**Aktuelle Version: 1.7.0**

Bis zu vier weitere PCs gleichzeitig steuern. Gehaltene Lauftasten kommen nach Zielwechsel und neuer Verbindung wieder an. Tasten werden nach einer Kameradrehung nicht mehr verzögert. Hinweis, wenn das Spiel auf dem anderen PC nicht vorne ist.

## Zum ersten Mal installieren

[Multibox-Setup.exe herunterladen](https://github.com/Badeschlappen/multibox-updates/raw/main/Multibox-Setup.exe) und ausführen.
Windows warnt bei nicht signierten Programmen: „Weitere Informationen“ → „Trotzdem ausführen“.

Prüfsumme der Setup-Datei (SHA-256), zum Vergleichen nach dem Herunterladen:

`fd504a9cfa75159948d736cb7bad1958f91f5f3ed24d39a2719bf621e4bb97c7`

In der PowerShell zeigt `Get-FileHash Multibox-Setup.exe` die Prüfsumme der heruntergeladenen Datei.

## Updates

Die Programme suchen bei jedem Start hier nach einer neuen Version und installieren sie.
Die Liste `version.json` ist vom Herausgeber unterschrieben (`version.json.sig`). Die Programme installieren nur,
was diese Unterschrift trägt, und vergleichen jede Datei vor dem Einspielen mit ihrer Prüfsumme aus der Liste.

Die Anleitung liegt als `Anleitung.html` dabei.
