import { F_ACTION, F_EONLY, F_EXTRUDE, F_START, type ParsedMoves } from '../gcode/types';
import type { PrinterProfile } from '../profiles/types';
import { partBottomAt, partsForNozzle, type HeadModel } from './headModel';
import type { Plan } from './planner';

export type EventKind = 'collision' | 'plow' | 'bed' | 'area' | 'height';

export interface SimEvent {
  kind: EventKind;
  part: string;
  severity: 'warn' | 'crit';
  firstMove: number;
  lastMove: number;
  line: number;
  time: number;
  x: number;
  y: number;
  z: number;
  /** größte Eindringtiefe (mm) */
  depth: number;
  /** Anzahl betroffener Bewegungen */
  count: number;
}

export interface CollisionResult {
  events: SimEvent[];
  /** je Bewegung: 0 = ok, 1 = Warnung, 2 = kritisch */
  moveSeverity: Uint8Array;
  /** wie viele Bewegungen tatsächlich geprüft werden mussten */
  checkedMoves: number;
  samples: number;
}

interface Band {
  min: number;
  x0: number;
  x1: number;
  y0: number;
  y1: number;
  /** dx, dy, H, Teil-Index, flach in einem Array */
  cells: Float32Array;
  count: number;
}

interface Kernel {
  tip: Band;
  bands: Band[];
  parts: { name: string; severity: 'warn' | 'crit' }[];
}

const THRESHOLDS = [0, 0.3, 1, 2, 4, 8, 16, 32, 64, Infinity];

/** Rastert die Kopfteile in Bänder gleicher Mindesthöhe für die schnelle Prüfung */
function buildKernel(model: HeadModel, active: number): Kernel {
  const parts = partsForNozzle(model, active);
  const c = model.cellSize;
  let minX = 0,
    maxX = 0,
    minY = 0,
    maxY = 0;
  for (const p of parts) {
    if (p.kind === 'grid' && p.grid) {
      const g = p.grid;
      minX = Math.min(minX, p.cx + g.x0);
      maxX = Math.max(maxX, p.cx + g.x0 + (g.nx - 1) * g.cell);
      minY = Math.min(minY, p.cy + g.y0);
      maxY = Math.max(maxY, p.cy + g.y0 + (g.ny - 1) * g.cell);
      continue;
    }
    const hx = p.kind === 'box' ? p.sx / 2 : p.sx;
    const hy = p.kind === 'box' ? p.sy / 2 : p.sx;
    minX = Math.min(minX, p.cx - hx);
    maxX = Math.max(maxX, p.cx + hx);
    minY = Math.min(minY, p.cy - hy);
    maxY = Math.max(maxY, p.cy + hy);
  }
  const i0 = Math.floor(minX / c),
    i1 = Math.ceil(maxX / c),
    j0 = Math.floor(minY / c),
    j1 = Math.ceil(maxY / c);
  const lists: number[][] = THRESHOLDS.slice(0, -1).map(() => []);
  for (let j = j0; j <= j1; j++)
    for (let i = i0; i <= i1; i++) {
      let h = Infinity,
        best = -1;
      for (let k = 0; k < parts.length; k++) {
        const b = partBottomAt(parts[k], i * c, j * c);
        if (b < h) {
          h = b;
          best = k;
        }
      }
      if (best < 0) continue;
      let band = 0;
      while (h >= THRESHOLDS[band + 1]) band++;
      lists[band].push(i, j, h, best);
    }
  const mk = (arr: number[], min: number): Band => {
    const cells = new Float32Array(arr);
    let x0 = Infinity,
      x1 = -Infinity,
      y0 = Infinity,
      y1 = -Infinity,
      m = Infinity;
    for (let k = 0; k < cells.length; k += 4) {
      x0 = Math.min(x0, cells[k]);
      x1 = Math.max(x1, cells[k]);
      y0 = Math.min(y0, cells[k + 1]);
      y1 = Math.max(y1, cells[k + 1]);
      m = Math.min(m, cells[k + 2]);
    }
    return { min: Number.isFinite(m) ? m : min, x0, x1, y0, y1, cells, count: cells.length / 4 };
  };
  const bands = lists.map((l, k) => mk(l, THRESHOLDS[k]));
  return {
    tip: bands[0],
    bands: bands.slice(1).filter((b) => b.count > 0),
    parts: parts.map((p) => ({ name: p.name, severity: p.severity })),
  };
}

/** Höhenkarte des gedruckten Materials mit Block-Maxima für schnelle Bereichsabfragen */
export class HeightMap {
  readonly c: number;
  readonly nx: number;
  readonly ny: number;
  readonly ox: number;
  readonly oy: number;
  readonly h: Float32Array;
  readonly owner: Int32Array;
  readonly b1: Float32Array; // 8×8 Zellen
  readonly b2: Float32Array; // 64×64 Zellen
  readonly n1x: number;
  readonly n1y: number;
  readonly n2x: number;
  readonly n2y: number;
  readonly rowMax: Float32Array;
  globalMax = 0;

  constructor(xMin: number, yMin: number, xMax: number, yMax: number, cell: number) {
    this.c = cell;
    this.ox = xMin;
    this.oy = yMin;
    this.nx = Math.ceil((xMax - xMin) / cell) + 1;
    this.ny = Math.ceil((yMax - yMin) / cell) + 1;
    this.h = new Float32Array(this.nx * this.ny);
    this.owner = new Int32Array(this.nx * this.ny).fill(-1);
    this.n1x = Math.ceil(this.nx / 8);
    this.n1y = Math.ceil(this.ny / 8);
    this.n2x = Math.ceil(this.n1x / 8);
    this.n2y = Math.ceil(this.n1y / 8);
    this.b1 = new Float32Array(this.n1x * this.n1y);
    this.b2 = new Float32Array(this.n2x * this.n2y);
    this.rowMax = new Float32Array(this.ny);
  }

  set(i: number, j: number, z: number, owner: number) {
    const k = j * this.nx + i;
    if (z <= this.h[k]) return;
    this.h[k] = z;
    this.owner[k] = owner;
    const k1 = (j >> 3) * this.n1x + (i >> 3);
    if (z > this.b1[k1]) this.b1[k1] = z;
    const k2 = (j >> 6) * this.n2x + (i >> 6);
    if (z > this.b2[k2]) this.b2[k2] = z;
    if (z > this.rowMax[j]) this.rowMax[j] = z;
    if (z > this.globalMax) this.globalMax = z;
  }

  /** Obere Schranke für das Maximum im Zellbereich (inklusive) */
  rectMax(i0: number, j0: number, i1: number, j1: number): number {
    if (i0 < 0) i0 = 0;
    if (j0 < 0) j0 = 0;
    if (i1 >= this.nx) i1 = this.nx - 1;
    if (j1 >= this.ny) j1 = this.ny - 1;
    if (i0 > i1 || j0 > j1) return 0;
    let m = 0;
    if (i1 - i0 > 96 || j1 - j0 > 96) {
      for (let j = j0 >> 6; j <= j1 >> 6; j++)
        for (let i = i0 >> 6; i <= i1 >> 6; i++) {
          const v = this.b2[j * this.n2x + i];
          if (v > m) m = v;
        }
    } else {
      for (let j = j0 >> 3; j <= j1 >> 3; j++)
        for (let i = i0 >> 3; i <= i1 >> 3; i++) {
          const v = this.b1[j * this.n1x + i];
          if (v > m) m = v;
        }
    }
    return m;
  }

  /** Bahn als Kapsel mit Breite w eintragen; Oberkante = Höhe der Düsenspitze */
  deposit(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number, w: number, owner: number) {
    const c = this.c;
    const r = w / 2;
    const ia = Math.max(0, Math.floor((Math.min(x0, x1) - r - this.ox) / c));
    const ib = Math.min(this.nx - 1, Math.ceil((Math.max(x0, x1) + r - this.ox) / c));
    const ja = Math.max(0, Math.floor((Math.min(y0, y1) - r - this.oy) / c));
    const jb = Math.min(this.ny - 1, Math.ceil((Math.max(y0, y1) + r - this.oy) / c));
    const dx = x1 - x0,
      dy = y1 - y0;
    const l2 = dx * dx + dy * dy;
    const rr = (r + c * 0.5) * (r + c * 0.5);
    for (let j = ja; j <= jb; j++) {
      const py = this.oy + j * c;
      for (let i = ia; i <= ib; i++) {
        const px = this.ox + i * c;
        let t = l2 > 0 ? ((px - x0) * dx + (py - y0) * dy) / l2 : 0;
        t = t < 0 ? 0 : t > 1 ? 1 : t;
        const qx = x0 + t * dx - px,
          qy = y0 + t * dy - py;
        if (qx * qx + qy * qy <= rr) this.set(i, j, z0 + t * (z1 - z0), owner);
      }
    }
  }
}

export interface CollisionOptions {
  printStartMove?: number;
  onProgress?: (f: number) => void;
}

/**
 * Prüft jede Bewegung gegen das bis dahin gedruckte Material.
 * Funktioniert für beliebige Z-Verläufe (Non-Planar), weil der Kopf immer von oben kommt:
 * Kollision, wenn Material an einer Stelle höher ist als die Unterkante des Kopfes dort.
 */
export function runCollisionCheck(
  m: ParsedMoves,
  plan: Plan,
  model: HeadModel,
  profile: PrinterProfile,
  opts: CollisionOptions = {},
): CollisionResult {
  const n = m.count;
  const p = m.pos;
  const c = model.cellSize;
  const margin = 40;
  const hm = new HeightMap(-margin, -margin, profile.buildVolume.x + margin, profile.buildVolume.y + margin, c);
  const kernels = [buildKernel(model, 0)];
  if (model.dual) kernels.push(buildKernel(model, 1));
  const sev = new Uint8Array(n);
  const events: SimEvent[] = [];
  const startMove = opts.printStartMove ?? 0;
  const tol = model.clearanceTolerance;
  const plowTol = model.plowTolerance;
  const g = model.gantry;
  const gj0 = Math.floor((g.dy - g.halfWidth) / c),
    gj1 = Math.ceil((g.dy + g.halfWidth) / c);
  const minBand = Math.min(plowTol, ...kernels.flatMap((k) => k.bands.map((b) => b.min - tol)));

  // eigene frische Bahn: Beginn des Fensters (Pfadlänge) hinter der aktuellen Bewegung
  let recentStart = 0;
  let pathSinceRecent = 0;

  let checked = 0;
  let samples = 0;
  let last: SimEvent | null = null;

  const report = (
    kind: EventKind,
    part: string,
    severity: 'warn' | 'crit',
    i: number,
    x: number,
    y: number,
    z: number,
    depth: number,
  ) => {
    const s = severity === 'crit' ? 2 : 1;
    if (s > sev[i]) sev[i] = s;
    if (last && last.kind === kind && last.part === part && i - last.lastMove <= 40) {
      if (i !== last.lastMove) last.count++;
      last.lastMove = i;
      if (depth > last.depth) last.depth = depth;
      return;
    }
    if (events.length >= 20000) return;
    last = { kind, part, severity, firstMove: i, lastMove: i, line: m.line[i], time: plan.t[i], x, y, z, depth, count: 1 };
    events.push(last);
  };

  const probe = (k: Kernel, i: number, px: number, py: number, pz: number): boolean => {
    const ci = Math.round((px - hm.ox) / c),
      cj = Math.round((py - hm.oy) / c);
    samples++;
    const gm = hm.globalMax;
    // Düsenspitze fährt durch vorhandenes Material
    if (gm > pz + plowTol) {
      const b = k.tip;
      for (let q = 0; q < b.cells.length; q += 4) {
        const ii = ci + b.cells[q],
          jj = cj + b.cells[q + 1];
        if (ii < 0 || jj < 0 || ii >= hm.nx || jj >= hm.ny) continue;
        const idx = jj * hm.nx + ii;
        const v = hm.h[idx];
        if (v > pz + plowTol && hm.owner[idx] < recentStart) {
          report('plow', 'Düsenspitze', 'warn', i, px, py, pz, v - pz);
          return true;
        }
      }
    }
    // Kopfteile von unten nach oben
    for (const b of k.bands) {
      const thr = pz + b.min - tol;
      if (gm <= thr) break;
      if (hm.rectMax(ci + b.x0, cj + b.y0, ci + b.x1, cj + b.y1) <= thr) continue;
      for (let q = 0; q < b.cells.length; q += 4) {
        const ii = ci + b.cells[q],
          jj = cj + b.cells[q + 1];
        if (ii < 0 || jj < 0 || ii >= hm.nx || jj >= hm.ny) continue;
        const idx = jj * hm.nx + ii;
        const H = b.cells[q + 2];
        const v = hm.h[idx];
        // Nahe der Spitze (Düsenkegel) gilt die Toleranz als erlaubte Berührung, darüber als Sicherheitsabstand.
        if (v > pz + H + (H < 2 ? tol : -tol)) {
          if (H < 2 && hm.owner[idx] >= recentStart) continue;
          const part = k.parts[b.cells[q + 3]];
          report('collision', part.name, part.severity, i, px, py, pz, v - (pz + H));
          return true;
        }
      }
    }
    // Gantry / X-Achse über die ganze Breite
    if (gm > pz + g.zBottom - tol) {
      for (let jj = cj + gj0; jj <= cj + gj1; jj++) {
        if (jj < 0 || jj >= hm.ny) continue;
        if (hm.rowMax[jj] > pz + g.zBottom - tol) {
          report('collision', 'Gantry / X-Achse', 'crit', i, px, py, pz, hm.rowMax[jj] - (pz + g.zBottom));
          return true;
        }
      }
    }
    return false;
  };

  const step = c;
  let nextProgress = 0;
  for (let i = 0; i < n; i++) {
    if (i >= nextProgress) {
      opts.onProgress?.(i / n);
      nextProgress = i + 200000;
    }
    const f = m.flags[i];
    if (f & (F_ACTION | F_EONLY)) continue;
    const o = i * 3;
    const x0 = p[o],
      y0 = p[o + 1],
      z0 = p[o + 2],
      x1 = p[o + 3],
      y1 = p[o + 4],
      z1 = p[o + 5];
    const extrude = (f & F_EXTRUDE) !== 0;

    // Fenster der eigenen frischen Bahn nachführen
    if (!extrude) {
      recentStart = i + 1;
      pathSinceRecent = 0;
    } else {
      pathSinceRecent += plan.len[i];
      while (recentStart < i && pathSinceRecent - plan.len[recentStart] > model.ownPathWindow) {
        pathSinceRecent -= m.flags[recentStart] & F_EXTRUDE ? plan.len[recentStart] : 0;
        recentStart++;
      }
    }

    if (!(f & F_START) && i >= startMove) {
      const zmin = Math.min(z0, z1);
      if (zmin < -0.05) report('bed', 'Bett', 'crit', i, x1, y1, zmin, -zmin);
      const nz = m.nozzle[i];
      if (extrude) {
        const area = profile.nozzles[Math.min(nz, profile.nozzles.length - 1)];
        if (area) {
          const [ax0, ay0, ax1, ay1] = area.area;
          if (x1 < ax0 - 0.5 || x1 > ax1 + 0.5 || y1 < ay0 - 0.5 || y1 > ay1 + 0.5)
            report('area', `Außerhalb Bereich Düse ${nz + 1}`, 'warn', i, x1, y1, z1, 0);
          if (z1 > area.maxHeight + 0.01) report('height', `Über max. Höhe Düse ${nz + 1}`, 'crit', i, x1, y1, z1, z1 - area.maxHeight);
        }
      }
      if (hm.globalMax > zmin + minBand) {
        checked++;
        const k = kernels[Math.min(nz, kernels.length - 1)];
        const L = Math.hypot(x1 - x0, y1 - y0, z1 - z0);
        const steps = Math.max(1, Math.ceil(L / step));
        for (let s = 1; s <= steps; s++) {
          const t = s / steps;
          if (probe(k, i, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, z0 + (z1 - z0) * t)) break;
        }
      }
    }
    // Start-Sequenz: Spüllinien außerhalb des Betts oder in der Luft (Bambu spült z. B. bei Z 5.8 vor dem Bett)
    // nicht als Bauteil eintragen, die Firmware bewegt dort den Kopf teils ohne G-Code.
    const onBed =
      !(f & F_START) ||
      (Math.max(z0, z1) <= 1 &&
        Math.min(x0, x1) >= 0 &&
        Math.min(y0, y1) >= 0 &&
        Math.max(x0, x1) <= profile.buildVolume.x &&
        Math.max(y0, y1) <= profile.buildVolume.y);
    if (extrude && onBed) hm.deposit(x0, y0, z0, x1, y1, z1, Math.max(0.2, m.width[i]), i);
  }
  opts.onProgress?.(1);
  return { events, moveSeverity: sev, checkedMoves: checked, samples };
}
