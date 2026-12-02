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
  /** Bis zu diesem Radius um die Düsenachse zählt das Raster als „Düse“ (Standard NOZZLE_REGION_R) */
  nozzleR?: number;
  /** Volles 3D-Modell für die Darstellung unter public/models (optional) */
  model?: string;
}

/**
 * Düse und Heizblock mit Socke von H2D, A1 und X2D, abgeleitet aus Fabians STEP-Modell (2026-11-30, cad/H2_Nozzle.step).
 * Nur die Unterseite als Höhenraster (0,25 mm), Text auf der Socke = vorne (-Y).
 */
export const H2_HOTEND: BottomGrid = {
  ...(h2Bottom as BottomGrid),
  model: "hotend-h2.stl",
};
/** Bis zu diesem Radius um die Düsenachse zählt das Raster als „Düse“, außerhalb als „Heizblock“ */
export const NOZZLE_REGION_R = 1.6;
export const nozzleRegionR = (g: BottomGrid) => g.nozzleR ?? NOZZLE_REGION_R;

/**
 * X1C/P1-Hotend (Stand 2026-12-01).
 * - Düse aus dem frei verfügbaren STEP-Modell von Jorge (@jorge_rui) auf Printables, Modell 533213,
 *   CC BY-ND 4.0. Nur abgelesene Maße, das Modell selbst ist nicht im Repo (ND erlaubt keine Bearbeitung):
 *   flache Spitze r 0,55, Kegel bis r 3,1 auf 3,6 mm Höhe, Kühlkörper-Unterkante 19 mm über der Spitze.
 * - Socke ⚠️ nach Produktfoto geschätzt (das Modell hat keine Socke): 14,5 mm breit, ca. 12 mm tief,
 *   Unterkante 2,4 mm über der Spitze, Oberkante ca. 17 mm, unten rundum 2 mm unter 45° gefast.
 */
export const X1_SPEC = {
  tipR: 0.55,
  coneR: 3.1,
  coneH: 3.6,
  sockW: 14.5,
  sockD: 12,
  sockBottom: 2.4,
  sockTop: 17,
  chamfer: 2,
};
/** Raster aus Kegel-Düse und rechteckiger Socke mit Fase (X1C, Giga) */
export type HotendSpec = typeof X1_SPEC;
function makeSpecGrid(s: HotendSpec): BottomGrid {
  const cell = 0.25;
  const hx = s.sockW / 2,
    hy = s.sockD / 2;
  const x0 = -Math.ceil(hx / cell) * cell,
    y0 = -Math.ceil(hy / cell) * cell;
  const nx = Math.round((-2 * x0) / cell) + 1,
    ny = Math.round((-2 * y0) / cell) + 1;
  const slope = s.coneH / (s.coneR - s.tipR);
  const data: number[] = [];
  for (let j = 0; j < ny; j++) {
    for (let i = 0; i < nx; i++) {
      const x = x0 + i * cell,
        y = y0 + j * cell;
      let v = Infinity;
      const r = Math.hypot(x, y);
      if (r <= s.tipR) v = 0;
      else if (r <= s.coneR) v = (r - s.tipR) * slope;
      const d = Math.min(hx - Math.abs(x), hy - Math.abs(y));
      if (d >= 0) v = Math.min(v, s.sockBottom + Math.max(0, s.chamfer - d));
      data.push(Number.isFinite(v) ? Math.round(v * 100) / 100 : -1);
    }
  }
  // Düsenbereich: so weit der Kegel unter der Socke herausschaut
  const nozzleR = s.tipR + s.sockBottom / slope + cell;
  return { cell, x0, y0, nx, ny, zTop: s.sockTop, data, nozzleR };
}
export const X1_HOTEND = makeSpecGrid(X1_SPEC);

/**
 * Elegoo OrangeStorm Giga, 0,6-mm-Messingdüse (Stand 2026-12-02).
 * ⚠️ Alles geschätzt nach Produktfotos, es gibt kein frei lizenziertes Modell des Giga-Hotends.
 * Fest: nozzle_height 4,76 mm aus dem OrcaSlicer-Profil (Abstand Spitze bis Heizblock).
 * Geschätzt: flache Spitze Ø 1,2 mm (0,6er Düse), Kegel bis r 3,5 auf 3 mm, Socke ca. 22 × 18 mm,
 * Unterkante 3,5 mm über der Spitze (Socke liegt etwas unter dem Block), Oberkante ca. 16 mm.
 */
export const GIGA_SPEC: HotendSpec = {
  tipR: 0.6,
  coneR: 3.5,
  coneH: 3,
  sockW: 22,
  sockD: 18,
  sockBottom: 3.5,
  sockTop: 16,
  chamfer: 2,
};
export const GIGA_HOTEND = makeSpecGrid(GIGA_SPEC);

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

/** Kopfgehäuse je Drucker (⚠️ geschätzt nach Fotos, bitte nachmessen) */
const BODY: Record<
  PrinterProfile["id"],
  { w: number; d: number; cy: number; above: number }
> = {
  a1: { w: 48, d: 46, cy: 4, above: 7 },
  x1c: { w: 56, d: 54, cy: 6, above: 6 },
  h2d: { w: 96, d: 62, cy: 6, above: 7 },
  x2d: { w: 74, d: 56, cy: 6, above: 7 },
  giga: { w: 80, d: 64, cy: 8, above: 7 },
};

/**
 * Baut das Kollisionsmodell. Gantry-Abstand und Düsenhöhe kommen aus der Datei
 * (`extruder_clearance_*`, `nozzle_height`), Düse und Socke aus den Rastern oben.
 */
export function headModelFor(
  profile: PrinterProfile,
  config: Record<string, string> = {},
): HeadModel {
  const nozzleHeight = num(
    config,
    "nozzle_height",
    profile.id === "a1" || profile.id === "giga" ? 4.76 : 4.2,
  );
  const rodHeight = num(
    config,
    "extruder_clearance_height_to_rod",
    profile.id === "a1" ? 25 : profile.id === "giga" ? 65 : 34,
  );
  const rodDist = num(config, "extruder_clearance_dist_to_rod", 33);
  const body = BODY[profile.id];
  const grid =
    profile.id === "x1c"
      ? X1_HOTEND
      : profile.id === "giga"
        ? GIGA_HOTEND
        : H2_HOTEND;
  const parts: HeadPart[] = [
    // Unterseite von Düse und Socke als Raster: H2D, A1, X2D aus Fabians STEP-Modell, X1C siehe X1_SPEC
    {
      name: "Düse",
      kind: "grid",
      grid,
      region: "nozzle",
      cx: 0,
      cy: 0,
      sx: 0,
      sy: 0,
      zBottom: 0,
      zTop: grid.zTop,
      severity: "warn",
    },
    {
      name: "Heizblock mit Socke",
      kind: "grid",
      grid,
      region: "block",
      cx: 0,
      cy: 0,
      sx: 0,
      sy: 0,
      zBottom: 0,
      zTop: grid.zTop,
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
    // Giga: 810 × 805 mm Bett, 0,5-mm-Raster hält die Höhenkarte bei ca. 20 MB (0,6er Düse)
    cellSize: profile.id === "giga" ? 0.5 : 0.25,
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
    const nr = nozzleRegionR(g);
    if (p.region === "nozzle" && r > nr) return Infinity;
    if (p.region === "block" && r <= nr) return Infinity;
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
