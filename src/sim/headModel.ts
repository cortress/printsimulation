import type { PrinterProfile } from "../profiles/types";
import h2Bottom from "./hotend-h2-bottom.json";

/** Unterseite eines Bauteils als Raster: Höhe über der Düsenspitze je Zelle, -1 = kein Material */
export interface BottomGrid {
  cell: number;
  x0: number;
  y0: number;
  nx: number;
  ny: number;
  zTop: number;
  data: number[];
}

/**
 * Düse und Heizblock mit Socke von H2D, A1 und X2D, abgeleitet aus Fabians STEP-Modell (2026-11-30, cad/H2_Nozzle.step).
 * Nur die Unterseite als Höhenraster (0,25 mm), Text auf der Socke = vorne (-Y).
 */
export const H2_HOTEND = h2Bottom as BottomGrid;
/** Bis zu diesem Radius um die Düsenachse zählt das Raster als „Düse“, außerhalb als „Heizblock“ */
export const NOZZLE_REGION_R = 1.6;

/**
 * Kollisionskörper des Druckkopfs relativ zur aktiven Düsenspitze (mm).
 * x nach rechts, y nach hinten, z nach oben. `zBottom` ist die Unterkante über der Düsenspitze.
 */
export interface HeadPart {
  name: string;
  kind: "box" | "cyl" | "cone" | "grid";
  /** Mittelpunkt relativ zur Düsenspitze */
  cx: number;
  cy: number;
  /** Box: Kantenlängen; Zylinder/Kegel: sx = Radius */
  sx: number;
  sy: number;
  /** Kegel: Radius an der Unterkante (Spitze); Steigung 45° bis sx */
  r0?: number;
  /** Raster: gemessene Unterseite; zBottom wird als Versatz addiert */
  grid?: BottomGrid;
  /** Raster: nur der Düsenbereich oder nur der Block */
  region?: "nozzle" | "block";
  zBottom: number;
  /** Oberkante (nur für die Darstellung) */
  zTop: number;
  severity: "warn" | "crit";
}

export interface HeadModel {
  parts: HeadPart[];
  /** X-Achse/Gantry: Band über die ganze Breite, Mitte `dy` hinter der Düse */
  gantry: { dy: number; halfWidth: number; zBottom: number };
  /** Zweite, angehobene Düse (H2D/X2D): Versatz der rechten zur linken Düse in X */
  dual?: { spacing: number; lift: number };
  /** Rasterweite der Höhenkarte (mm) */
  cellSize: number;
  /** Material so viel über der Düsenspitze gilt als „Düse fährt durch Material“ (mm) */
  plowTolerance: number;
  /** Toleranz für Kopf-Kollisionen (mm) */
  clearanceTolerance: number;
  /** Eigene, gerade gedruckte Bahn so weit hinter der Düse ignorieren (mm Pfad) */
  ownPathWindow: number;
  /** Werte geschätzt (⚠️) oder gemessen */
  estimated: boolean;
}

const num = (config: Record<string, string>, k: string, d: number) => {
  const v = config[k];
  if (!v) return d;
  const n = Number(v.split(/[,;]/)[0]);
  return Number.isFinite(n) ? n : d;
};

/**
 * Hotend und Silikonsocke je Drucker.
 * Quellen (Stand 2026-11-30):
 * - Hotend-Länge laut Bambu-Shop: X1C 47,3 mm, A1 47,3 mm, H2/P2S/X2D 49,2 mm.
 * - `nozzle_height` (Düsenspitze bis Unterkante Socke), `extruder_clearance_*` aus den Bambu-Studio-Profilen in der Datei.
 * - X1-Socke ca. 20 × 13 × 11 mm (Maße von Ersatz-Socken im Handel, ⚠️ nicht offiziell).
 * - A1/H2D/X2D: H2D-Hotend basiert laut Bambu-Wiki auf dem A1-Hotend; rundlicher Heizblock mit Socke ca. Ø 16 × 12 mm ⚠️ nach Fotos.
 * - Düsenspitze: Ø 1,5 mm flach, Kegel 45° bis Ø 4 mm ⚠️ nach Fotos (Bambu nennt keine Maße).
 * Kopfgehäuse: ⚠️ grobe Schätzung nach Fotos, bitte nachmessen.
 */
interface HotendSpec {
  sock: { kind: "box" | "cyl"; sx: number; sy: number; h: number };
  length: number;
  tipR: number;
  coneR: number;
}
const HOTEND: Record<PrinterProfile["id"], HotendSpec> = {
  a1: {
    sock: { kind: "cyl", sx: 8, sy: 8, h: 12 },
    length: 47.3,
    tipR: 0.75,
    coneR: 2,
  },
  x1c: {
    sock: { kind: "box", sx: 20, sy: 13, h: 11 },
    length: 47.3,
    tipR: 0.75,
    coneR: 2,
  },
  h2d: {
    sock: { kind: "cyl", sx: 8, sy: 8, h: 12 },
    length: 49.2,
    tipR: 0.75,
    coneR: 2,
  },
  x2d: {
    sock: { kind: "cyl", sx: 8, sy: 8, h: 12 },
    length: 49.2,
    tipR: 0.75,
    coneR: 2,
  },
};

/** Kopfgehäuse je Drucker (⚠️ geschätzt nach Fotos, bitte nachmessen) */
const BODY: Record<
  PrinterProfile["id"],
  { w: number; d: number; cy: number; above: number }
> = {
  a1: { w: 48, d: 46, cy: 4, above: 7 },
  x1c: { w: 56, d: 54, cy: 6, above: 6 },
  h2d: { w: 96, d: 62, cy: 6, above: 7 },
  x2d: { w: 74, d: 56, cy: 6, above: 7 },
};

/**
 * Baut das Kollisionsmodell. Gantry-Abstand und Düsenhöhe kommen aus der Datei
 * (`extruder_clearance_*`, `nozzle_height`), Hotend und Socke aus der Tabelle oben.
 */
export function headModelFor(
  profile: PrinterProfile,
  config: Record<string, string> = {},
): HeadModel {
  const nozzleHeight = num(
    config,
    "nozzle_height",
    profile.id === "a1" ? 4.76 : 4.2,
  );
  const rodHeight = num(
    config,
    "extruder_clearance_height_to_rod",
    profile.id === "a1" ? 25 : 34,
  );
  const rodDist = num(config, "extruder_clearance_dist_to_rod", 33);
  const body = BODY[profile.id];
  const he = HOTEND[profile.id];
  const measured = profile.id !== "x1c";
  const parts: HeadPart[] = measured
    ? [
        // Gemessene Geometrie aus Fabians STEP-Modell (H2D, A1, X2D)
        {
          name: "Düse",
          kind: "grid",
          grid: H2_HOTEND,
          region: "nozzle",
          cx: 0,
          cy: 0,
          sx: 0,
          sy: 0,
          zBottom: 0,
          zTop: H2_HOTEND.zTop,
          severity: "warn",
        },
        {
          name: "Heizblock mit Socke",
          kind: "grid",
          grid: H2_HOTEND,
          region: "block",
          cx: 0,
          cy: 0,
          sx: 0,
          sy: 0,
          zBottom: 0,
          zTop: H2_HOTEND.zTop,
          severity: "crit",
        },
      ]
    : [
        {
          name: "Düsenspitze",
          kind: "cyl",
          cx: 0,
          cy: 0,
          sx: he.tipR,
          sy: he.tipR,
          zBottom: 0,
          zTop: 0.05,
          severity: "warn",
        },
        {
          name: "Düse",
          kind: "cone",
          cx: 0,
          cy: 0,
          sx: he.coneR,
          sy: he.coneR,
          r0: he.tipR,
          zBottom: 0,
          zTop: nozzleHeight,
          severity: "warn",
        },
        {
          name: "Heizblock mit Socke",
          kind: he.sock.kind,
          cx: 0,
          cy: 0,
          sx: he.sock.sx,
          sy: he.sock.sy,
          zBottom: nozzleHeight,
          zTop: nozzleHeight + he.sock.h,
          severity: "crit",
        },
      ];
  parts.push({
    name: "Druckkopf",
    kind: "box",
    cx: 0,
    cy: body.cy,
    sx: body.w,
    sy: body.d,
    zBottom: nozzleHeight + body.above,
    zTop: Math.max(rodHeight + 20, nozzleHeight + 60),
    severity: "crit",
  });
  const model: HeadModel = {
    parts,
    gantry: { dy: rodDist, halfWidth: 10, zBottom: rodHeight },
    cellSize: 0.25,
    plowTolerance: 0.2,
    clearanceTolerance: 0.05,
    ownPathWindow: 4,
    estimated: true,
  };
  if (profile.nozzles.length > 1) {
    model.dual = {
      spacing: profile.nozzles[1].area[0] - profile.nozzles[0].area[0],
      lift: 4,
    };
  }
  return model;
}

/** Teile für eine bestimmte aktive Düse, inkl. der angehobenen zweiten Düse */
export function partsForNozzle(model: HeadModel, active: number): HeadPart[] {
  const parts = model.parts.map((p) => ({ ...p }));
  if (model.dual) {
    const s = model.dual.spacing;
    // Kopfkörper sitzt mittig zwischen beiden Düsen
    for (const p of parts)
      if (p.name === "Druckkopf") p.cx = active === 0 ? s / 2 : -s / 2;
    const dx = active === 0 ? s : -s;
    const lift = model.dual.lift;
    const nozzle = model.parts.find((p) => p.name === "Düse");
    const heater = model.parts.find((p) => p.name.startsWith("Heizblock"));
    if (nozzle?.kind === "grid")
      parts.push({
        ...nozzle,
        name: "Inaktive Düse",
        cx: dx,
        zBottom: nozzle.zBottom + lift,
        severity: "crit",
      });
    else
      parts.push({
        name: "Inaktive Düse",
        kind: "cyl",
        cx: dx,
        cy: 0,
        sx: 2,
        sy: 2,
        zBottom: lift,
        zTop: lift + (nozzle?.zTop ?? 4),
        severity: "crit",
      });
    if (heater)
      parts.push({
        ...heater,
        name: "Inaktiver Heizblock",
        cx: dx,
        zBottom: heater.zBottom + lift,
        zTop: heater.zTop + lift,
      });
  }
  return parts;
}

/** Unterkante eines Teils an der Stelle (dx, dy) relativ zur Düse, Infinity = nicht betroffen */
export function partBottomAt(p: HeadPart, dx: number, dy: number): number {
  const x = dx - p.cx,
    y = dy - p.cy;
  if (p.kind === "grid" && p.grid) {
    const g = p.grid;
    const r = Math.hypot(x, y);
    if (p.region === "nozzle" && r > NOZZLE_REGION_R) return Infinity;
    if (p.region === "block" && r <= NOZZLE_REGION_R) return Infinity;
    const i = Math.round((x - g.x0) / g.cell),
      j = Math.round((y - g.y0) / g.cell);
    if (i < 0 || j < 0 || i >= g.nx || j >= g.ny) return Infinity;
    const v = g.data[j * g.nx + i];
    return v < 0 ? Infinity : p.zBottom + v;
  }
  if (p.kind === "box") {
    return Math.abs(x) <= p.sx / 2 && Math.abs(y) <= p.sy / 2
      ? p.zBottom
      : Infinity;
  }
  const r = Math.hypot(x, y);
  if (p.kind === "cyl") return r <= p.sx ? p.zBottom : Infinity;
  // Kegel: an der Spitze r0, 45° nach außen bis Radius sx
  const r0 = p.r0 ?? 0;
  if (r > p.sx) return Infinity;
  return p.zBottom + Math.max(0, r - r0);
}
