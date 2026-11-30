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

**Web-App (TypeScript + Vite + Three.js)**, läuft komplett lokal im Browser.

Warum:
- Läuft auf Mac (Zuhause) und Windows (Arbeit) ohne Installation, später als PWA oder mit Tauri als Desktop-App verpackbar.
- Three.js/WebGL schafft Millionen Liniensegmente, wenn man mit Instancing und Layer-Batches arbeitet.
- Passt zum bestehenden Web-Projekt `cortress/filamentbestand`: Filamentfarben und -namen können später aus dem Bestand übernommen werden.
- Kein Upload nötig, Dateien bleiben auf dem Rechner (File-API, Drag & Drop).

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

### Phase 5 – Feinschliff
- Druckermodelle (vereinfachte 3D-Modelle), Kamera-Presets (Frontansicht wie Kammerkamera).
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

## 6. Offene Fragen an Fabian
1. Web-App im Browser okay, oder lieber reine Desktop-App?
2. Kannst du je Drucker eine kleine `.gcode.3mf` als Testdatei liefern (A1, X1C, H2D, X2D; mindestens eine mit AMS-Mehrfarbe und eine mit beiden Düsen)?
3. Soll die Anbindung an den Filamentbestand von Anfang an mitgedacht werden?
4. Elegoo Gigas gleich im MVP oder später?

## 7. Risiken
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
