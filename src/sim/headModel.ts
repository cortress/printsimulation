import type { PrinterProfile } from '../profiles/types';

/**
 * Kollisionskörper des Druckkopfs relativ zur aktiven Düsenspitze (mm).
 * x nach rechts, y nach hinten, z nach oben. `zBottom` ist die Unterkante über der Düsenspitze.
 */
export interface HeadPart {
  name: string;
  kind: 'box' | 'cyl' | 'cone';
  /** Mittelpunkt relativ zur Düsenspitze */
  cx: number;
  cy: number;
  /** Box: Kantenlängen; Zylinder/Kegel: sx = Radius */
  sx: number;
  sy: number;
  /** Kegel: Radius an der Unterkante (Spitze); Steigung 45° bis sx */
  r0?: number;
  zBottom: number;
  /** Oberkante (nur für die Darstellung) */
  zTop: number;
  severity: 'warn' | 'crit';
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

/** Grobe Kopfmaße je Drucker (⚠️ geschätzt nach Fotos, bitte nachmessen) */
const BODY: Record<PrinterProfile['id'], { w: number; d: number; cy: number; above: number; heater: [number, number] }> = {
  a1: { w: 48, d: 46, cy: 4, above: 7, heater: [20, 15] },
  x1c: { w: 56, d: 54, cy: 6, above: 6, heater: [22, 16] },
  h2d: { w: 96, d: 62, cy: 6, above: 7, heater: [22, 16] },
  x2d: { w: 74, d: 56, cy: 6, above: 7, heater: [22, 16] },
};

/**
 * Baut das Kollisionsmodell. Gantry-Abstand und Düsenhöhe kommen aus der Datei
 * (`extruder_clearance_*`, `nozzle_height`), der Rest sind Schätzwerte.
 */
export function headModelFor(profile: PrinterProfile, config: Record<string, string> = {}): HeadModel {
  const nozzleHeight = num(config, 'nozzle_height', 4.2);
  const rodHeight = num(config, 'extruder_clearance_height_to_rod', profile.id === 'a1' ? 25 : 34);
  const rodDist = num(config, 'extruder_clearance_dist_to_rod', 33);
  const body = BODY[profile.id];
  const parts: HeadPart[] = [
    { name: 'Düsenspitze', kind: 'cyl', cx: 0, cy: 0, sx: 0.75, sy: 0.75, zBottom: 0, zTop: 0.05, severity: 'warn' },
    { name: 'Düse', kind: 'cone', cx: 0, cy: 0, sx: 2.0, sy: 2.0, r0: 0.75, zBottom: 0, zTop: nozzleHeight, severity: 'warn' },
    {
      name: 'Heizblock',
      kind: 'box',
      cx: 0,
      cy: 0,
      sx: body.heater[0],
      sy: body.heater[1],
      zBottom: nozzleHeight,
      zTop: nozzleHeight + 12,
      severity: 'crit',
    },
    {
      name: 'Druckkopf',
      kind: 'box',
      cx: 0,
      cy: body.cy,
      sx: body.w,
      sy: body.d,
      zBottom: nozzleHeight + body.above,
      zTop: Math.max(rodHeight + 20, nozzleHeight + 60),
      severity: 'crit',
    },
  ];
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
    model.dual = { spacing: profile.nozzles[1].area[0] - profile.nozzles[0].area[0], lift: 4 };
  }
  return model;
}

/** Teile für eine bestimmte aktive Düse, inkl. der angehobenen zweiten Düse */
export function partsForNozzle(model: HeadModel, active: number): HeadPart[] {
  const parts = model.parts.map((p) => ({ ...p }));
  if (model.dual) {
    const s = model.dual.spacing;
    // Kopfkörper sitzt mittig zwischen beiden Düsen
    for (const p of parts) if (p.name === 'Druckkopf') p.cx = active === 0 ? s / 2 : -s / 2;
    const dx = active === 0 ? s : -s;
    const lift = model.dual.lift;
    const nozzle = model.parts.find((p) => p.name === 'Düse');
    const heater = model.parts.find((p) => p.name === 'Heizblock');
    parts.push({
      name: 'Inaktive Düse',
      kind: 'cyl',
      cx: dx,
      cy: 0,
      sx: 2,
      sy: 2,
      zBottom: lift,
      zTop: lift + (nozzle?.zTop ?? 4),
      severity: 'crit',
    });
    if (heater)
      parts.push({ ...heater, name: 'Inaktiver Heizblock', cx: dx, zBottom: heater.zBottom + lift, zTop: heater.zTop + lift });
  }
  return parts;
}

/** Unterkante eines Teils an der Stelle (dx, dy) relativ zur Düse, Infinity = nicht betroffen */
export function partBottomAt(p: HeadPart, dx: number, dy: number): number {
  const x = dx - p.cx,
    y = dy - p.cy;
  if (p.kind === 'box') {
    return Math.abs(x) <= p.sx / 2 && Math.abs(y) <= p.sy / 2 ? p.zBottom : Infinity;
  }
  const r = Math.hypot(x, y);
  if (p.kind === 'cyl') return r <= p.sx ? p.zBottom : Infinity;
  // Kegel: an der Spitze r0, 45° nach außen bis Radius sx
  const r0 = p.r0 ?? 0;
  if (r > p.sx) return Infinity;
  return p.zBottom + Math.max(0, r - r0);
}
