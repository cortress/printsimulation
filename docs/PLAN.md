---
title: Plan – G-Code-Simulation für Bambu-Lab-Drucker
tags: [3d-druck, bambu, gcode, simulation, plan]
status: entwurf
erstellt: 2026-11-30
repo: cortress/printsimulation
---

# Plan: G-Code-Simulation für Bambu-Lab-Drucker

Ziel: Eine Software, die G-Code von **Bambu Lab A1, X1C, H2D und X2D** einliest und den Druck als **Animation** abspielt: Druckkopf fährt, Material wird Schicht für Schicht aufgebaut, Farbwechsel (AMS) und Düsenwechsel (H2D/X2D) sind sichtbar, Zeiten sind realistisch.

> Status: Planung, noch keine Umsetzung. Werte mit ⚠️ vor dem Bau mit echten Dateien bzw. offiziellen Datenblättern prüfen.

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
| **A1** | Bettschubser (Y-Bett bewegt sich) | 256 × 256 × 256 | 1 | AMS lite, offener Rahmen, Kopf bewegt X/Z |
| **X1C** | CoreXY, Bett fährt in Z | 256 × 256 × 256 | 1 | AMS, geschlossenes Gehäuse, Lidar |
| **H2D** | CoreXY, Bett fährt in Z | 350 × 320 × 325 (gesamt) ⚠️ | 2 (links/rechts) | Pro Düse kleinerer Bereich, beheizte Kammer, AMS 2 Pro / AMS HT |
| **X2D** | CoreXY, Bett fährt in Z | 256 × 256 × 260 (Hauptdüse), 235,5 × 256 × 256 (Zweitdüse) ⚠️ | 2 | Nachfolger-Linie X1C mit Doppeldüse |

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

Ablage: kleine Dateien (< 5 MB) in `test/fixtures/<drucker>/`, große nur lokal oder als Release-Asset, nicht in GitHub Pages.

### 2.6 Gefundene 3D-Modelle und Lizenzen
Fabian hat keine eigenen Modelle, daher werden frei lizenzierte genutzt. Die Seite ist öffentlich, also zählt nur, was die Lizenz zum Weitergeben erlaubt.

**Offizielle Teile aus Bambu Studio (AGPL-3.0):** Das Open-Source-Repo [bambulab/BambuStudio](https://github.com/bambulab/BambuStudio) enthält unter `resources/profiles/BBL/` echte Geometrie von Bambu:
| Datei | Verwendet für |
|---|---|
| `bbl-3dp-X1.stl` | Bauplatte A1, X1C, X2D |
| `bbl-3dp-H2D.stl` | Bauplatte H2D |
| `bbl-3dp-hotend.stl` | Druckkopf/Hotend (ca. 640 KB) |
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

Druckererkennung: aus `printer_model` im Config-Block bzw. `slice_info.config`; Fallback: manuelle Auswahl.

---

## 3. Architektur

```
Datei (.gcode / .gcode.3mf)
   │
   ▼
[Loader]  ── JSZip, Plattenauswahl, Metadaten (Farben, Drucker)
   │
   ▼
[Parser]  (Web Worker, Streaming, zeilenweise)
   │  → Liste von Moves: {start, end, e, feedrate, tool, feature, layer, lineNo}
   ▼
[Motion-Planner]  Trapez-Profil mit Beschleunigung + Junction Deviation
   │  → Zeitstempel je Move (t0, t1), Gesamtdauer, Abgleich mit M73
   ▼
[Szene / Renderer] (Three.js)
   │  ├─ Druckermodell (Bett, Gantry, Kopf, Düsen)
   │  ├─ Extrusionen als Instanced Tubes/Ribbons, gebündelt pro Layer
   │  └─ Kopf-Position interpoliert zur aktuellen Zeit
   ▼
[Timeline / UI]  Play/Pause, Tempo 1×–1000×, Layer-Slider, Sprung zu Farbwechsel
```

### Module
1. **`loader/`** – Dateieingang, 3MF-Entpacken, Metadaten-Parser (XML + JSON).
2. **`parser/`** – G-Code-Tokenizer, Zustandsmaschine (Position, Modi, Werkzeug, Feature), Bogen-Zerlegung, Bambu-Marker.
3. **`planner/`** – Zeitberechnung je Move; Firmware-ähnlich (Beschleunigung, Geschwindigkeitslimits). Ziel: Abweichung < 5 % zur Bambu-Schätzung.
4. **`profiles/`** – JSON-Profile A1, X1C, H2D, X2D.
5. **`render/`** – Three.js-Szene, Instancing, LOD (ferne Layer als vereinfachte Mesh), Farbmodus umschaltbar: nach Filament, Feature, Geschwindigkeit, Linienbreite.
6. **`anim/`** – Zeitachse, Interpolation Kopfposition, Bettschubser-Logik (A1: Bett statt Kopf in Y), Z-Absenkung (CoreXY: Bett fährt runter).
7. **`ui/`** – Steuerung, Infopanel (Layer, Zeit, Temperaturen, Filament, Feature), G-Code-Zeile zur aktuellen Position.

### Performance-Ansatz
- Parsing und Planung im Web Worker, Ergebnis als `Float32Array` (Transferable).
- Geometrie pro Layer erzeugen, nur aktuell sichtbaren Bereich hochaufgelöst.
- Während der Animation den laufenden Layer segmentweise „wachsen“ lassen (Draw-Range), fertige Layer statisch.
- Ziel: 50-MB-G-Code (ca. 1–2 Mio. Moves) in < 10 s laden, 60 fps.

---

## 4. Umsetzungsphasen

### Phase 0 – Grundlagen (1–2 Abende)
- Repo-Setup: Vite + TypeScript + Three.js, ESLint, Vitest.
- GitHub-Actions-Workflow für Pages, damit von Anfang an jede Version online testbar ist.
- **Testdateien sammeln:** je Drucker ein kleines `.gcode.3mf` (Einfarbig, Mehrfarbig mit AMS, H2D/X2D mit beiden Düsen). Ohne echte Dateien keine sichere Marker-Erkennung.

### Phase 1 – MVP: statische Vorschau
- `.gcode` und `.gcode.3mf` laden, parsen, als Linien pro Layer anzeigen.
- Layer-Slider, Farbe nach Filament (aus Metadaten).
- Druckerauswahl mit Bauraum-Box.

### Phase 2 – Animation
- Motion-Planner mit Zeitstempeln.
- Animierter Druckkopf, Play/Pause, Tempo-Regler, Zeitanzeige vs. M73-Schätzung.
- Kinematik je Drucker: A1 Bett bewegt sich in Y, CoreXY-Bett fährt in Z.

### Phase 3 – Bambu-Spezialitäten
- AMS-Farbwechsel als eigene Sequenz (Schneiden, Spülen, Auswurf an der Rückseite), Zähler für Wechsel und Spülmenge.
- H2D/X2D: zwei Düsen, aktive Düse hervorgehoben, Versatz korrekt, Wechselzeiten.
- Start-Sequenz (Leveling, Vibrationstest) zusammenfassbar oder überspringbar.

### Phase 4 – Analyse-Funktionen
- Farbmodi: Feature, Geschwindigkeit, Volumenfluss (mm³/s, Warnung bei Überschreitung je Filament).
- Kollisions-/Bauraumprüfung, besonders pro Düse beim H2D/X2D.
- Statistik: Filamentverbrauch je Farbe, Spülabfall, Anteil Fahrten/Extrusion.
- Optional: Anbindung an `filamentbestand` (Ist genug Filament da?).

### Phase 5 – Realistische Drucker und Feinschliff
- Detaillierte Druckermodelle laut Abschnitt 2.4 (in Phase 2 zuerst Platzhalter-Geometrie), PBR-Licht, Kamera-Presets.
- Video-Export der Animation (MediaRecorder / WebCodecs).
- PWA / Tauri-Desktop-Build.

### Spätere Erweiterung
- **Elegoo Gigas** (Projektziel): eigenes Profil, Klipper/Marlin-Dialekt statt Bambu-Marker. Durch die Profil-Architektur ohne Umbau ergänzbar.

---

## 5. Repo-Struktur (Vorschlag)

```
printsimulation/
├─ docs/PLAN.md
├─ src/
│  ├─ loader/      (gcode, 3mf, metadata)
│  ├─ parser/      (tokenizer, state, arcs, bambu-markers)
│  ├─ planner/     (trapezoid, junction)
│  ├─ profiles/    (a1.json, x1c.json, h2d.json, x2d.json)
│  ├─ render/      (scene, extrusion, printer-models)
│  ├─ anim/        (timeline, kinematics)
│  ├─ ui/
│  └─ workers/
├─ test/fixtures/  (kleine echte Bambu-Dateien)
└─ public/models/  (Druckermodelle)
```

---

## 6. Entscheidungen und offene Fragen
Entschieden (2026-11-30):
- Web-App, Deployment über GitHub Pages.
- Drucker so realistisch wie möglich darstellen.
- Fabian liefert Testdateien.

- Keine eigenen Druckermodelle vorhanden, frei lizenzierte nutzen (Recherche in 2.6).

Offen:
1. Repo unter AGPL-3.0 stellen (nötig für die Bambu-Studio-Dateien)?
2. Soll die Anbindung an den Filamentbestand von Anfang an mitgedacht werden?
3. Elegoo Gigas gleich im MVP oder später?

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
