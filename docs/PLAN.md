---
title: Plan – G-Code-Simulation für Bambu-Lab-Drucker
tags: [3d-druck, bambu, gcode, simulation, plan]
status: umgesetzt
erstellt: 2026-11-30
repo: cortress/printsimulation
---

# Plan: G-Code-Simulation für Bambu-Lab-Drucker

Ziel: Eine Software, die G-Code von **Bambu Lab A1, X1C, H2D und X2D** einliest und den Druck als **Animation** abspielt: Druckkopf fährt, Material wird Schicht für Schicht aufgebaut, Farbwechsel (AMS) und Düsenwechsel (H2D/X2D) sind sichtbar, Zeiten sind realistisch.

> Status (2026-11-30): Phasen 0 bis 4 umgesetzt und live unter https://cortress.github.io/printsimulation/. Werte mit ⚠️ sind Schätzungen und in der App unter „Kopfmodell“ änderbar.

---

## 1. Empfohlene Plattform

**Web-App (TypeScript + Vite + Three.js)**, läuft komplett lokal im Browser und wird über **GitHub Pages** veröffentlicht (Entscheidung Fabian, 2026-11-30).

Warum:
- Läuft auf Mac (Zuhause) und Windows (Arbeit) ohne Installation, später als PWA oder mit Tauri als Desktop-App verpackbar.
- Three.js/WebGL schafft Millionen Liniensegmente, wenn man mit Instancing und Layer-Batches arbeitet.
- Passt zum bestehenden Web-Projekt `cortress/filamentbestand`: Filamentfarben und -namen können später aus dem Bestand übernommen werden.
- Kein Upload nötig, Dateien bleiben auf dem Rechner (File-API, Drag & Drop).

### Deployment über GitHub Pages
- Rein statische Seite: kein Server, alle Dateien werden im Browser verarbeitet. Das passt zu Pages.
- GitHub-Actions-Workflow `.github/workflows/deploy.yml`: bei Push auf `main` `npm ci` → `npm test` → `vite build` → `actions/upload-pages-artifact` → `actions/deploy-pages`.
- In `vite.config.ts` `base: '/printsimulation/'` setzen, sonst fehlen auf Pages die Assets.
- Pages-Quelle in den Repo-Einstellungen auf „GitHub Actions“ stellen (einmalig, macht Fabian).
- URL: `https://cortress.github.io/printsimulation/`
- Grenzen: Seite max. 1 GB, Dateien < 100 MB → Druckermodelle komprimieren (Draco/Meshopt), Testdateien nicht in die Seite packen.
- Optional später: PWA (Service Worker), damit die App offline in der Werkstatt läuft.

Alternativen (verworfen fürs MVP): Python + PyVista (schnell prototypisiert, aber schlechter teilbar), Unity/Godot (zu schwer für den Zweck), Swift/Metal (nur Apple).

---

## 2. Bambu-spezifische Eingaben

### 2.1 Dateiformate
| Format | Inhalt | Umgang |
|---|---|---|
| `.gcode` | Reiner G-Code | direkt parsen |
| `.gcode.3mf` | ZIP aus Bambu Studio / OrcaSlicer („Export plate sliced file“) | mit JSZip entpacken |

Relevante Dateien im `.gcode.3mf` ⚠️ (an echten Exporten prüfen):
- `Metadata/plate_N.gcode` – G-Code je Platte (mehrere Platten möglich → Auswahl im UI)
- `Metadata/slice_info.config` – Druckermodell, Düsendurchmesser, Filamente (Farbe, Typ, Gewicht), geschätzte Zeit
- `Metadata/project_settings.config` – JSON mit allen Slicer-Einstellungen (`printer_model`, `filament_colour`, Beschleunigungen …)
- `Metadata/plate_N.png` – Vorschaubild
- `Metadata/plate_N.gcode.md5` – Prüfsumme

### 2.2 G-Code-Eigenheiten, die der Parser kennen muss
- **Bewegung:** `G0`/`G1`, **Bögen `G2`/`G3`** (Arc Fitting ist in Bambu Studio oft aktiv) → in kurze Segmente zerlegen.
- **Absolut/relativ:** `G90`/`G91`, `M82`/`M83` (Bambu extrudiert relativ), `G92` (E-Reset).
- **Kommentar-Marker** von Bambu Studio:
  - `; HEADER_BLOCK_START … END` (Gesamtlayer, geschätzte Zeit)
  - `; CONFIG_BLOCK_START … END` (Einstellungen, auch ohne 3MF lesbar)
  - `; CHANGE_LAYER`, `; Z_HEIGHT:`, `; LAYER_HEIGHT:`
  - `; FEATURE: Outer wall / Inner wall / Sparse infill / Support / Prime tower …`
  - `; LINE_WIDTH:`
- **Fortschritt:** `M73 P… R…` (Prozent, Restzeit) und `M73 L…` (Layer) → zum Abgleich der eigenen Zeitschätzung.
- **Layer-Meldung:** `M991 S0 P…` (Layer-Wechsel an die Firmware).
- **Filamentwechsel (AMS / AMS lite):** Block `M620 S[n]A` … `T[n]` … `M621 S[n]A`. Darin Abschneiden, Zurückziehen, Spülen (Purge/„Poop“-Auswurf) → als eigene Phase animieren.
- **Bedingte Blöcke:** `M622 J…` / `M623` (z. B. nur wenn Kalibrierung aktiv) → standardmäßig ausblenden, umschaltbar.
- **Start-Sequenz:** `G28`, `G29` (Bed Leveling), `M970/M974/M975` (Vibrationskompensation), `M1002 gcode_claim_action` (Statusmeldungen) → als „Vorbereitung“ zusammenfassen, Statustext anzeigen.
- **Beschleunigung/Geschwindigkeit:** `M204`, `M201`, `M205`, `F`-Werte, ggf. `M220` → für die Zeitsimulation.
- **Temperaturen:** `M104/M109`, `M140/M190`, Kammer `M141/M191` (X1C/H2D/X2D) → in einer Info-Leiste anzeigen.
- **Zwei Düsen (H2D, X2D):** Düsenwechsel über `T0`/`T1` bzw. eigene Bambu-Sequenzen innerhalb `M620/M621`; jede Düse hat einen eigenen Versatz ⚠️ (Marker und Offsets an echtem H2D-/X2D-G-Code ermitteln, z. B. Konfig-Werte `extruder_offset` / `nozzle_offset`).

### 2.3 Druckerprofile
Ein JSON-Profil je Drucker steuert Bauraum, Kinematik und Darstellung.

| Drucker | Kinematik | Bauraum (X×Y×Z mm) | Düsen | Besonderheiten |
|---|---|---|---|---|
| **A1** | Bettschubser (Y-Bett bewegt sich) | 256 × 256 × 256 ✅ | 1 | AMS lite, offener Rahmen, Kopf bewegt X/Z; max. Beschleunigung 12.000 mm/s² |
| **X1C** | CoreXY, Bett fährt in Z | 256 × 256 × 250 ✅ (`printable_height = 250`) | 1 | AMS, geschlossenes Gehäuse, Lidar; Sperrbereich 18 × 28 mm vorne links (Auswurf) |
| **H2D** | CoreXY, Bett fährt in Z | 350 × 320 × 325 ✅; Düse 1: X 0–325, Höhe 320; Düse 2: X 25–350, Höhe 325 | 2 (links/rechts) | beheizte Kammer, Prime Tower beim Düsenwechsel, AMS 2 Pro / AMS HT |
| **X2D** | CoreXY, Bett fährt in Z | 256 × 256 × 261 ✅; Düse 1 (Direct Drive): X 0–256, Höhe 261; Düse 2 (Bowden): X 20,5–256, Höhe 256 | 2 | Nachfolger-Linie X1C mit Doppeldüse, zweite Düse als Bowden |

Profil-Felder: `buildVolume`, `perNozzleVolume`, `nozzleOffsets`, `kinematics` (`bedslinger` | `corexy`), `maxAccel`, `maxSpeed`, `homePosition`, `purgePosition`, `cutterPosition`, `modelFile` (3D-Modell des Druckers, vereinfacht).

### 2.4 Realistische Druckerdarstellung
Ziel (Fabian): Drucker so originalgetreu wie möglich zeigen.

- **Modelle:** je Drucker ein glTF/GLB-Modell mit getrennt animierbaren Teilen: Rahmen/Gehäuse, Bett, X-Gantry, Druckkopf, Düse(n), beim H2D/X2D die Düsenmechanik, dazu AMS / AMS lite als Kulisse.
- **Herkunft der Modelle**, in dieser Reihenfolge:
  1. Offizielle CAD-/Ersatzteildaten von Bambu, falls frei verfügbar ⚠️ Lizenz prüfen.
  2. Community-Modelle (Printables, Thingiverse, Sketchfab) mit passender Lizenz (CC-BY o. ä., Quelle in `public/models/CREDITS.md`).
  3. Eigene Modelle nach Maßen und Fotos, in Blender oder SolidWorks (STEP → glTF), vereinfacht.
- **Aufbereitung:** in Blender auf ein Web-taugliches Polygonbudget reduzieren (Ziel < 200 k Dreiecke pro Drucker), Teile benennen (`bed`, `gantry_x`, `toolhead`, `nozzle_l`, `nozzle_r`), Pivot in den Düsenspitzen bzw. Bettmitte, mit Draco oder Meshopt komprimieren.
- **Material und Licht:** PBR-Materialien (Metall, schwarzer Kunststoff, Glas der Tür/Haube beim X1C/H2D/X2D halbtransparent), Environment-Map (HDRI), weiche Schatten, Texturplatte (z. B. Textured PEI) als Bett-Textur.
- **Bewegung je Kinematik:**
  - A1: Bett fährt in Y, Gantry in Z, Kopf in X.
  - X1C/H2D/X2D (CoreXY): Kopf in X/Y, Bett senkt sich in Z.
  - H2D/X2D: Düsenwechsel sichtbar animiert (aktive Düse senkt sich ab bzw. wird angehoben ⚠️ Mechanik an Videos prüfen).
  - AMS-Wechsel: Schneidbewegung, Fahrt zum Auswurf, „Poop“ als kleines Objekt.
- **Kamera-Presets:** Frontansicht wie die Kammerkamera, Draufsicht, Nahaufnahme an der Düse (folgt dem Kopf), freie Orbit-Kamera.
- **Gefundene Modelle (Recherche 2026-11-30):** siehe Abschnitt 2.6.
- **Fallback:** Wenn ein Modell fehlt, einfache Platzhalter-Geometrie aus den Profilmaßen, damit die Simulation immer läuft.

### 2.5 Testdateien
Fabian liefert Testdateien. Gewünscht je Drucker:
- ein kleines Einfarb-Teil (z. B. Calibration Cube),
- ein Mehrfarbdruck mit AMS (mindestens 2 Farbwechsel),
- beim H2D/X2D ein Druck, der beide Düsen nutzt,
- optional ein großes Teil (> 50 MB G-Code) für den Leistungstest.

Ablage: Fabians Originaldateien kommen **nicht** ins öffentliche Repo (eigene Bauteile, 3,5–14 MB). Für die Tests werden daraus kurze Ausschnitte erzeugt (Header, Config-Block, ein Layer, ein Düsenwechsel) und als `test/fixtures/<drucker>/*.gcode` abgelegt. Die vollen Dateien bleiben lokal für Leistungstests.

### 2.6 Gefundene 3D-Modelle und Lizenzen
Fabian hat keine eigenen Modelle, daher werden frei lizenzierte genutzt. Die Seite ist öffentlich, also zählt nur, was die Lizenz zum Weitergeben erlaubt.

**Offizielle Teile aus Bambu Studio (AGPL-3.0):** Das Open-Source-Repo [bambulab/BambuStudio](https://github.com/bambulab/BambuStudio) enthält unter `resources/profiles/BBL/` echte Geometrie von Bambu:
| Datei | Verwendet für |
|---|---|
| `bbl-3dp-X1.stl` | Bauplatte A1, X1C, X2D |
| `bbl-3dp-H2D.stl` | Bauplatte H2D |
| `bbl-3dp-logo.svg` | Bett-Textur |

Dazu liefern die Profile unter `resources/profiles/BBL/machine/` die Modell-IDs für die Druckererkennung: A1 = `N2S`, X1C = `BL-P001`, H2D = `O1D`, X2D = `N6`.
Folge: Wer AGPL-Dateien mit ausliefert, sollte das Repo selbst unter **AGPL-3.0** stellen (passt, da ohnehin öffentlich und nicht kommerziell).

**Gehäuse und Mechanik (Community):**
| Drucker | Modell | Lizenz | Bewertung |
|---|---|---|---|
| A1 | [Bambu Lab A1 model (Sketchfab, Rqdcu02)](https://sketchfab.com/3d-models/bambu-lab-a1-model-perfect-for-printing-637f0f07858049f3adc78ed4ab5aa3cd) | CC BY | ✅ nutzbar, aber einfach (ca. 4.200 Dreiecke) → als Basis, Details selbst ergänzen |
| A1 | [Bambulab A1 CAD step model (MakerWorld, vajojajo)](https://makerworld.com/en/models/770920-bambulab-a1-cad-step-model) | Standard Digital File License | ❌ sehr detailliert (±0,2 mm, alle Endlagen), darf aber nicht weitergegeben werden. Nur als Maßreferenz oder Autor um Erlaubnis fragen |
| A1 | [Bambu Lab A1 Full-Scale Printer (MakerWorld)](https://makerworld.com/en/models/149135) | eigene Bedingungen, Weitergabe verboten | ❌ |
| X1C | [X1C CAD Model with AMS (MakerWorld, Kehali Woldemichael)](https://makerworld.com/en/models/1046061-x1c-cad-model-with-ams) | CC BY | ✅ maßstabsgetreu, Außenhülle und Rahmen detailliert, Innenraum lückenhaft, mit AMS. ⚠️ Baut auf einem GrabCAD-Modell auf, dessen Bedingungen vorher prüfen |
| H2D | [H2C/D/S CAD Model (MakerWorld, Martin Rayleigh)](https://makerworld.com/en/models/2296542-h2c-d-s-cad-step-model) | CC BY-NC-SA | ⚠️ nur Gehäuse (Scheiben, Display, Rückwand), keine Mechanik, kein AMS. Nicht kommerziell erlaubt, Ableitungen müssen gleiche Lizenz tragen |
| X2D | kein brauchbares Modell gefunden (Drucker ist neu) | – | Aus dem X1C-Modell ableiten (gleiche Bettgröße und gleiches Bett-STL) und nach Fotos und Maßen anpassen |

Bambu selbst bietet keine offiziellen CAD-Modelle der Drucker an ([Forum-Thread](https://forum.bambulab.com/t/3d-cad-model-of-the-h2d-available/155678)).

**Empfohlener Weg:**
1. Bett und Hotend aus Bambu Studio übernehmen. Das sind die genauesten Teile und sie sind während der Simulation am meisten zu sehen.
2. X1C: Community-Modell (CC BY) in Blender säubern, Teile trennen, als GLB exportieren. X2D davon ableiten.
3. A1: einfaches CC-BY-Modell als Basis und Gantry, Z-Achse und Kopf selbst nach den Maßen nachbauen. Die Maße stammen aus dem Bauraum und eigenen Messungen, nicht aus der Datei mit Standardlizenz.
4. H2D: Gehäuse aus dem CC-BY-NC-SA-Modell (die Seite bleibt nicht kommerziell), Innenmechanik selbst modellieren.
5. Alle Quellen und Lizenzen in `public/models/CREDITS.md` eintragen.

Druckererkennung: aus `printer_model` im Config-Block bzw. `printer_model_id` in `slice_info.config`; Fallback: manuelle Auswahl.

### 2.7 Erkenntnisse aus Fabians Testdateien (2026-11-30)
Ausgewertet: X1C (`PCK2`, Bambu Studio 01.10, 12 MB G-Code, 472 k Zeilen), H2D (`Schutzkappe`, Studio 02.09, PLA + TPU, 31 MB, 1,3 Mio. Zeilen), X2D (`ML_2590 Dichtung`, Studio 02.07, TPU + PVA-Stützmaterial, 48 MB, 1,9 Mio. Zeilen). Dazu kam die A1-Datei (`Objektivhalterung Sony E-Mount`, Studio 02.08, PETG-CF, 16 MB, 563 k Zeilen). Sie enthält drei Platten, von denen nur Platte 1 gesliced ist (`plate_1.gcode`, aber `plate_1/2/3.png`). Die Plattenauswahl muss also mit fehlenden G-Codes umgehen.

**Metadaten im `.gcode.3mf`** (alle bestätigt):
- `slice_info.config`: `printer_model_id` (BL-P001 / O1D / N6), Filamente mit Typ, Farbe, Gramm und `group_id` (welche Düse), `<nozzle>`-Einträge, `layer_filament_lists` (welche Filamente in welchen Layern), `prediction` in Sekunden (X1C 9.894 s, H2D 37.762 s, X2D 66.815 s → Referenzwerte für unsere Zeitberechnung).
- `filament_sequence.json` (nur Doppeldüse): `nozzle_sequence` und `sequence` aller Wechsel in Reihenfolge → ideal für eine Wechsel-Zeitleiste.
- `plate_1.json`: Bounding-Boxen je Objekt, `filament_colors`, `bed_type`.
- Vorschaubilder `plate_1.png`, `top_1.png`, `pick_1.png` → als Vorschau vor dem Laden.

**Config-Block im G-Code:** `printer_model`, `printable_area`, `printable_height`, `extruder_printable_area` (Bereich je Düse, getrennt mit `#`), `extruder_printable_height`, `extruder_type` (X2D: `Direct Drive,Bowden`), `physical_extruder_map = 1,0`, `master_extruder_id`, `machine_max_speed_x` (X1C 500, H2D/X2D 1000 mm/s), `machine_max_acceleration_x` (20.000), `default_acceleration`, `wipe_tower_x/y`, `filament_colour`. Damit lassen sich die Druckerprofile größtenteils direkt aus der Datei füllen.

**Düsenwechsel (H2D und X2D):**
- `extruder_offset = 0x0,0x0`: Die Koordinaten im G-Code sind schon auf das gemeinsame Koordinatensystem umgerechnet, den Versatz gleicht die Firmware aus. Für die Simulation heißt das: Bahnen direkt zeichnen, den Versatz nur im 3D-Modell der Düsen darstellen.
- Marker: `; CP TOOLCHANGE START`, `; toolchange #n`, `; material : TPU -> PLA`, `; NOZZLE_CHANGE_START OF1 NF0 ON1 NN0` (alter/neuer Filament-Index, alte/neue Düse), `; NOZZLE_CHANGE_END`.
- Ablauf: `M620 S{n}A` … `T{n} H-1` … `SYNC T{n}` … `M621 S{n}A`. Die eigentliche Wechselbewegung macht die Firmware intern. Sie steht nicht im G-Code und muss deshalb als feste Animation mit geschätzter Dauer nachgebaut werden (`total_load_time` in `slice_info` gibt einen Anhaltspunkt).
- Vorheizen/Abkühlen der wartenden Düse: `M104 T0 S200 N0 C` → Temperaturanzeige je Düse.
- H2D nutzt einen Prime Tower (`; FEATURE: Prime tower`, `WIPE_TOWER_START/END`), die X2D-Datei nicht.
- ⚠️ Welche logische Düse links oder rechts sitzt, über `physical_extruder_map` und `extruder_printable_area` klären (Düse 1 erreicht X 0–325, also vermutlich links).

**Weitere Befunde:**
- Bögen sind häufig: X1C-Datei mit ca. 62.000 `G2/G3`. Die Bogen-Zerlegung ist Pflicht.
- Objektmarker: `M624`/`M625` und `; start printing object, unique label id` → Objekte einzeln ein- und ausblendbar.
- Layer: `; CHANGE_LAYER`, `; Z_HEIGHT:`, `; LAYER_HEIGHT:`, `M991`, `; SKIPPABLE_START/END`.
- Viele undokumentierte Firmware-Befehle (`M620.10`, `M620.11`, `M620.15`, `M620.22`, `M983.3`, `M1015.x`, `M9711`, `M993`, `G150.x`, `G383`, `SYNC`) → als „Firmware-Aktion“ mit geschätzter Dauer behandeln, unbekannte loggen.
- Drei verschiedene Bambu-Studio-Versionen (01.10, 02.07, 02.09) mit unterschiedlichem Wechsel-G-Code → der Parser orientiert sich an den Kommentar-Markern und `T`-Befehlen, nicht an festen Befehlsfolgen.
- **AMS:** Fabian nutzt das AMS nicht für Farbwechsel, sondern nur zum automatischen Nachfüllen desselben Filaments. Das Nachfüllen macht die Firmware und steht nicht im G-Code. AMS-Farbwechsel rücken deshalb in der Priorität nach hinten; in den Dateien gibt es nur das erste Laden zu Druckbeginn (`M620 S0A … T0 … M621 S0A`).
- Dateigrößen bis 48 MB und 1,9 Mio. Zeilen bestätigen: Streaming-Parser im Web Worker ist nötig.

### 2.8 Elegoo OrangeStorm Giga (2026-12-02)
Quellen: Elegoo-Datenblatt (us.elegoo.com/products/orangestorm-giga) und das OrcaSlicer-Profil `resources/profiles/Elegoo/machine/EOSGIGA/` (AGPL-3.0).
- Druckbereich laut Slicer 810 × 805 × 1010 mm (offiziell 800 × 800 × 1000), vier Heizzonen je 410 × 410 mm.
- 300 mm/s, 5000 mm/s², Klipper (`gcode_flavor = klipper`), 0,6-mm-Düse ab Werk (0,4/0,8/1,0 optional), Direct Drive.
- `nozzle_height` 4,76, `extruder_clearance_height_to_rod` 65, `extruder_clearance_radius` 65.
- Kinematik: Bett steht still, Kopf fährt X/Y, Portal fährt in Z (`kinematics: 'gantry'`).
- G-Code aus OrcaSlicer/ElegooSlicer: `;LAYER_CHANGE`, `;Z:`, `;HEIGHT:`, `;TYPE:`, `;WIDTH:`, Konfiguration am Dateiende, `SET_VELOCITY_LIMIT ACCEL=` statt M204, `M140 Tn` für die Bettzonen. Der Parser versteht beides.
- Bettkontur aus OrcaSlicer (`public/models/elegoo-orangestorm-giga-bed.stl`). Gestell, Hotend (0,6er Düse, Socke) und Kopf ⚠️ geschätzt, es gibt kein frei lizenziertes Modell.
- Höhenkarte im 0,5-mm-Raster (sonst ca. 90 MB bei 810 × 805 mm).
- Demo `public/examples/schale-giga.gcode` ist synthetisch, noch keine echte Giga-Datei geprüft.


---

## 3. Architektur (umgesetzt)

```
Datei (.gcode / .gcode.3mf)
   │
   ▼
[Web Worker]  src/worker/simWorker.ts
   │  loader/threemf.ts   fflate, Plattenauswahl mit Vorschaubild, slice_info (Filamente, Druckermodell)
   │  gcode/parser.ts     G0–G3 (Bögen, Helix), G90/91/92, M82/83, M204, M220, T/M620, Heizzeiten, Bambu-Marker
   │  sim/planner.ts      Trapez-Profil, Junction Deviation, Achs- und Beschleunigungslimits aus der Datei
   │  sim/collision.ts    Höhenkarte + Kopfmodell, prüft jede Bewegung
   │  → Typed Arrays (Transferable): Positionen, Zeiten, Bahnen, Kollisionsereignisse
   ▼
[Hauptthread]  src/main.ts
   ├─ render/machine.ts  Drucker (Rahmen, Bett, Gantry, Kopf, Düsen, Kollisionskörper), Kinematik je Drucker
   ├─ render/beads.ts    alle Bahnen als eine Instanced-Mesh, Fortschritt per Shader-Uniform (kein Neuaufbau beim Abspielen)
   ├─ render/colors.ts   Farbe nach Bahntyp, Filament, Düse, Tempo, Z-Neigung, Schicht, Kollision
   └─ UI                 Positionsanzeige wie an einer CNC, Zeitleiste mit Ereignissen, G-Code-Zeile, Kamera folgt der Düse
```

### Messwerte mit Fabians Dateien
| Datei | Zeilen | Bewegungen | Lesen + Planen + Prüfen | Zeit vs. Bambu Studio |
|---|---|---|---|---|
| A1 | 0,56 Mio. | 0,82 Mio. | ca. 1,3 s | −0,8 % |
| X1C | 0,47 Mio. | 0,39 Mio. | ca. 1,0 s | −1,5 % |
| H2D (2 Düsen) | 1,3 Mio. | 1,0 Mio. | ca. 1,6 s | −0,5 % |
| X2D (2 Düsen) | 1,9 Mio. | 1,6 Mio. | ca. 2,0 s | −0,9 % |

### Kollisionsprüfung (Kern für Non-Planar)
- **Höhenkarte** des abgelegten Materials (Raster 0,25 mm): jede Extrusion trägt ihre Oberkante als Kapsel ein. Das ist für Non-Planar korrekt, weil Material nur von oben erreicht wird.
- **Kopfmodell** relativ zur Düsenspitze. Bei H2D/X2D zusätzlich die angehobene inaktive Düse.

| Teil | A1 | X1C | H2D | X2D | Quelle |
|---|---|---|---|---|---|
| Düsenspitze bis Unterkante Socke (`nozzle_height`) | 4,76 mm | 4,2 mm | 4,0 mm | 4,0 mm | Bambu-Studio-Profil in der Datei |
| Gantry-Unterkante (`extruder_clearance_height_to_rod`) | 25 mm | 34 mm | 47,4 mm | 32,8 mm | Bambu-Studio-Profil in der Datei |
| Hotend-Länge | 47,3 mm | 47,3 mm | 49,2 mm | 49,2 mm | Bambu-Shop |
| Heizblock mit Silikonsocke | Ø 16 × 12 mm ⚠️ | 20 × 13 × 11 mm ⚠️ | Ø 16 × 12 mm ⚠️ | Ø 16 × 12 mm ⚠️ | X1: Maße von Ersatz-Socken im Handel; A1/H2/X2D nach Fotos (H2D-Hotend basiert laut Bambu-Wiki auf dem A1-Hotend) |
| Düsenspitze / Kegel | Ø 1,5 mm flach, 45° bis Ø 4 mm ⚠️ | gleich | gleich | gleich | nach Fotos, Bambu nennt keine Maße |
| Kopfgehäuse | ⚠️ | ⚠️ | ⚠️ | ⚠️ | grobe Schätzung nach Fotos |

Bambu veröffentlicht keine Maßzeichnungen von Hotend und Socke. Die ⚠️-Werte bitte mit dem Messschieber prüfen und im Reiter „Kopf“ eintragen.

**Update 2026-11-30: gemessene Düse für A1, H2D und X2D.** Fabian hat ein STEP-Modell von Düse und Heizblock mit Socke geliefert (Text auf der Socke = vorne). Daraus wird die Unterseite als Höhenraster (0,25 mm) abgeleitet, `src/sim/hotend-h2-bottom.json`; das STEP-Modell liegt mit Fabians Freigabe unter `cad/H2_Nozzle.step`, die Darstellung nutzt das volle Modell als `public/models/hotend-h2.stl` (Druckkoordinaten, Spitze im Ursprung; Umrechnung X = −z, Y = x, Z = 12,5 − y). Ergebnis: flache Spitze Ø ca. 0,9 mm, Kegel deutlich steiler als 45° (ca. 57°), Düse ragt 2,5 mm unter den Block, Block 14,5 × 15,2 mm mit Fasen (vorne steil, hinten flach auslaufend, seitlich 45°). Kollisionsprüfung und Darstellung nutzen dieses Raster direkt. Der X1C nutzt weiter die Schätzwerte.

**Update 2026-12-01: X1C-Hotend.** Für den X1C (gilt auch für P1P/P1S) stammen die Düsenmaße aus dem STEP-Modell von Jorge (@jorge_rui) auf Printables (Modell 533213, CC BY-ND 4.0). Weil die Lizenz keine Bearbeitungen erlaubt, liegt das Modell nicht im Repo; übernommen sind nur abgelesene Maße: flache Spitze r 0,55 mm, Kegel bis r 3,1 mm auf 3,6 mm Höhe (Flanke ca. 55°), Kühlkörper-Unterkante 19 mm über der Spitze. Die Socke fehlt im Modell und ist ⚠️ nach Produktfoto geschätzt: 14,5 mm breit, ca. 12 mm tief, Unterkante 2,4 mm über der Spitze, unten 2 mm gefast. Das Raster wird im Code aus diesen Werten erzeugt (`X1_SPEC` in `src/sim/headModel.ts`).

- Das Kopfmodell wird in Höhenbänder gerastert. Je Bewegung wird alle 0,25 mm geprüft, ob Material über der Unterkante eines Kopfteils liegt. Grobe Blockmaxima überspringen leere Bereiche, deshalb kostet ein planarer Druck fast nichts.
- **Ereignisarten:** Kopfteil trifft Material (kritisch je nach Teil), Düse fährt durch Material (Warnung, mehr als 0,2 mm), Düse unter dem Bett, außerhalb des Bereichs der Düse, über der Maximalhöhe.
- **Eigene frische Bahn** (die letzten 4 mm) wird für Spitze und Kegel ignoriert, sonst würde jede Bahn mit sich selbst kollidieren.
- Toleranzen, Raster und alle Kopfmaße sind in der App änderbar, die Prüfung läuft dann neu.
- Grenzen: Material wird als starre Oberkante behandelt (kein Verformen, kein Schrumpfen). Kopfmaße außer Düsenhöhe und Gantry sind geschätzt, bitte am echten Drucker nachmessen.

### Darstellung der Bahnen
- Jede Extrusion wird als runde, gedrückte Bahn mit Kuppel-Enden gezeichnet, genau entlang des G-Code-Pfads (auch Non-Planar). Schichtrillen werden schattiert, Standardfarbe ist die echte Filamentfarbe.
- Kuppel-Enden statt verlängerter Röhren: aufeinanderfolgende Bahnen haben keine deckungsgleichen Flächen mehr, das hat das Flackern verursacht. Zusätzlich passt sich die Nahebene der Kamera dem Abstand an.
- Voxel wurden verworfen: bei 0,1 mm Auflösung wären es für ein 250-mm-Teil Milliarden Zellen, und Non-Planar-Oberflächen würden treppig.
- Detailstufe „automatisch“: bis 600.000 Bahnen detailliert (10 Ecken), darüber schnell (4 Ecken). Gezeichnet wird nur bei Änderungen, bei langsamer Grafik sinkt die Auflösung automatisch.

### Beispieldateien
`scripts/make-demos.mjs` erzeugt synthetische Dateien für die öffentliche Seite (keine Kundendaten): Non-Planar-Welle (keine Kollision), zu steile Non-Planar-Flanken (Heizblock trifft), Teil neben hoher Wand (Kopf trifft), H2D mit Düsenwechsel je Schicht. `src/sim/demos.test.ts` prüft diese Erwartungen.

---

## 4. Umsetzungsphasen

### Phase 0 – Grundlagen ✅
Vite + TypeScript + Three.js, ESLint, Vitest, Pages-Workflow, Testausschnitte aus Fabians Dateien.

### Phase 1 – Laden und Vorschau ✅
`.gcode` und `.gcode.3mf`, Plattenauswahl, Schichtbereich, Z-Schnitt, Farbmodi.

### Phase 2 – Animation ✅
Bewegungsplaner mit Zeitstempeln, Kopf und Bett bewegen sich wie am echten Drucker (A1: Bett in Y; CoreXY: Bett in Z), Tempo 0,25× bis 10000×, Einzelschritt je Bewegung oder Schicht, Positionsanzeige, aktuelle G-Code-Zeile.

### Phase 3 – Bambu-Spezialitäten ✅
Zwei Düsen bei H2D/X2D mit Wechselzeit, inaktive Düse angehoben, Bereich je Düse, Prime Tower, Vorbereitungszeit aus dem Header. AMS-Farbwechsel nur als Zeit, da nicht genutzt.

### Phase 4 – Analyse ✅
Kollisionsprüfung mit Kopfmodell (siehe oben), Ereignisliste mit Sprung zur Stelle, Markierungen im Modell und in der Zeitleiste, Statistik je Filament.

### Phase 5 – Feinschliff (offen)
- Echte Maße des Druckkopfs je Drucker nachmessen und als Standard eintragen.
- Detailliertere Kopfmodelle (heute vereinfachte Körper plus freies Hotend-Modell).
- Video-Export, Volumenfluss-Warnung je Filament.
- ~~Elegoo Gigas als eigenes Profil.~~ ✅ 2026-12-02: Elegoo OrangeStorm Giga (siehe 2.8).
- Giga: echte Datei aus OrcaSlicer/ElegooSlicer prüfen, Hotend und Kopf nachmessen, mehrere Druckköpfe (parallel_printheads) simulieren.

---

## 5. Repo-Struktur

```
printsimulation/
├─ docs/PLAN.md
├─ scripts/        (make-fixtures.mjs, make-demos.mjs)
├─ src/
│  ├─ gcode/       (parser, types)
│  ├─ loader/      (config, threemf)
│  ├─ profiles/    (A1, X1C, H2D, X2D, Elegoo Giga)
│  ├─ sim/         (planner, headModel, collision, Tests)
│  ├─ render/      (machine, beads, colors)
│  ├─ worker/      (simWorker, protocol)
│  └─ main.ts
├─ test/fixtures/  (kurze Ausschnitte aus echten Dateien)
└─ public/         (models/, examples/)
```

---

## 6. Entscheidungen und offene Fragen
Entschieden (2026-11-30):
- Web-App, Deployment über GitHub Pages.
- Drucker so realistisch wie möglich darstellen.
- Fabian liefert Testdateien.
- Keine eigenen Druckermodelle vorhanden, frei lizenzierte nutzen (Recherche in 2.6).
- Repo steht unter AGPL-3.0 (Fabian, 2026-11-30).
- Testdateien für A1, X1C, H2D und X2D geliefert (Auswertung in 2.7).
- AMS nur zum Nachfüllen desselben Filaments, keine Farbwechsel (Fabian, 2026-11-30).

Offen:
1. Soll die Anbindung an den Filamentbestand von Anfang an mitgedacht werden?
2. ~~Elegoo Gigas gleich im MVP oder später?~~ Erledigt: Giga-Profil mit 0,6-mm-Düse (Fabian, 2026-12-02).

## 7. Risiken
- **Modell-Lizenzen:** realistische Druckermodelle sind oft nicht frei nutzbar; öffentliche Pages-Seite → nur Modelle mit passender Lizenz.
- **Undokumentierte Marker:** Bambu ändert G-Code-Sequenzen mit Firmware/Studio-Versionen → Parser tolerant bauen, Unbekanntes ignorieren und loggen.
- **Zeitgenauigkeit:** Firmware-Details (Input Shaping, Druckvorschub) sind nicht öffentlich → Abgleich gegen `M73`.
- **H2D/X2D-Offsets:** Werte nur aus echten Dateien sicher ableitbar.
- **Große Dateien:** Mehrfarbdrucke mit vielen Wechseln sind schnell > 100 MB → Streaming-Parser Pflicht.

## Quellen
- [Bambu Lab H2D (offizielle Seite)](https://bambulab.com/en-eu/h2d)
- [Bambu Lab Launches H2D (Blog)](https://blog.bambulab.com/bambu-lab-launches-h2d-to-rethink-personal-manufacturing)
- [3D Printing Industry: X2D Launch](https://3dprintingindustry.com/news/bambu-lab-launches-x2d-dual-nozzle-3d-printer-targeting-reduced-post-processing-and-material-waste-251005/)
- [Goodprints3D: X2D Bauraum](https://www.goodprints3d.com/blogs/3d/bambu-lab-x2d-build-plate-size-and-build-volume-what-you-actually-get)
- [Bambu-Forum: H2D 350 mm nur mit beiden Düsen?](https://forum.bambulab.com/t/does-one-need-to-use-both-nozzles-in-the-new-h2d-to-get-350mm/157531)
