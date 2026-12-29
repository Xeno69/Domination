# Operation Winterschatten (1983) — Global Mobilization MP SpecOps (CO02–12)

**Karte:** Weferlingen (Winter) (`gm_weferlingen_winter`)  
**Benötigtes DLC:** *Arma 3 Creator DLC: Global Mobilization – Cold War Germany* (keine weiteren Mods erforderlich!)  
**Spielerzahl:** 2 bis 12 Spieler (2 Trupps: *Marder 1* & *Marder 2*, skaliert dynamisch nach aktiver Spielerzahl)  
**Kompatibilität:** Hosted MP, Dedicated Server & JIP (Join-in-Progress)

---

## Installation & Start

1. Kopiere den kompletten Ordner `GM_co12_Winterschatten.gm_weferlingen_winter` in deinen Arma-3-Missionsordner:
   - Für Editor / Testen: `Dokumente\Arma 3\mpmissions\` (bzw. `Dokumente\Arma 3 - Other Profiles\<Profil>\mpmissions\`)
   - Für Dedicated Server: als `.pbo` packen und in `<Arma3Server>\mpmissions\` ablegen.
2. Starte Arma 3 mit aktiviertem **Global Mobilization** CDLC.
3. Öffne die Mission im **Multiplayer-Host** (oder im **Eden-Editor** auf *Weferlingen Winter*).

---

## Dynamische Skalierung (2–12 Spieler)

Vor **jeder der 4 Phasen** liest der Server die aktuell verbundene Spielerzahl neu aus (inkl. JIP-Nachzügler) und kombiniert sie mit dem wählbaren Lobby-Multiplikator (`75 % / 100 % / 130 % / 160 %`):

| Stufe | Spielerzahl (bei 100 %) | Phase 1 (Grenze) | Phase 2 (Dorf „Kranich“) | Phase 3 (NVA-Waldlager) | Phase 4 (Alarmstufe Rot / QRF) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Stufe 1** | **2–3 Spieler** | 2 Streifen (2 Mann) + 1 UAZ | 1 Trupp (4 Mann) + 2 Hauswachen | 4 Wachen, 2 Streifen, **1x unbemannte Schilka** (per Sprengladung) | 1 Fallschirmjäger-Trupp (4 Mann) |
| **Stufe 2** | **4–6 Spieler** | 3 Streifen (3 Mann) + 1 UAZ + 1 BRDM-2 | 2 Trupps (4 Mann) + 3 Hauswachen + UAZ | 6 Wachen, 3 Streifen, **1x aktive Schilka**, 1 BRDM-2 | 2 Fallschirmjäger-Trupps + **1x Mi-2 Luftlandung** |
| **Stufe 3** | **7–9 Spieler** | 4 Streifen (4 Mann) + 2 UAZ + 1 BRDM-2 | 3 Trupps (4 Mann) + 4 Hauswachen + BRDM-2 | 8 Wachen, 4 Streifen, **1x aktive Schilka**, 1 BMP-1 | 3 Fallschirmjäger-Trupps + **1x Mi-2** + gepanzerte Verfolgung |
| **Stufe 4** | **10–12 Spieler** | 5 Streifen (4 Mann) + 2 UAZ + 2 BRDM-2 | 3 Trupps (5 Mann) + 5 Hauswachen + BTR-60PB | 10 Wachen, 5 Streifen, **2x aktive Schilka**, BMP-1 + BRDM-2 | 4 Fallschirmjäger-Trupps + **2x Mi-2** + gepanzerte Verfolgung |

---

## Lobby-Parameter

- **Gegner-Skalierung:** Leicht (75 %), Automatisch/Standard (100 %), Hart (130 %), Brutal (160 %)
- **Einsatzzeit:** `03:30 Uhr` (Nacht/Morgengrauen), `06:30 Uhr`, `13:00 Uhr`, `22:00 Uhr`
- **Winterwetter:** Winternebel & leichter Schnee, Dichter Schneesturm, Klar & kalt
- **Navigation (1983-Realismus):** Kein GPS (Standard – nur Karte & Kompass) oder GPS erlaubt
- **Respawn-Regeln:** Standard (Basis + dynamische Wald-Checkpoints) oder Hardcore (nur Revive, bei Tod Zuschauer)

---

## Optionale Anpassung im Eden-Editor

Die Mission sucht sich auf `gm_weferlingen_winter` automatisch reale Grenzabschnitte, DDR-Grenzdörfer (z. B. *Döhren/Walbeck/Weferlingen*), abgelegene Waldlichtungen und eine freie Exfiltrations-Wiese.

Falls du einzelne Punkte im Eden-Editor selbst festlegen möchtest, platziere einfach leere Marker mit diesen exakten Namen:
- `ws_override_start` – Bereitstellungsraum (Westdeutschland)
- `ws_override_border` – Grenzabschnitt
- `ws_override_kranich` – DDR-Grenzdorf für Informant „Kranich“
- `ws_override_camp` – Geheimes NVA-Waldfeldlager
- `ws_override_lz` – Not-LZ für den CH-53G
