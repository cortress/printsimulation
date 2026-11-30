import { FEATURES } from '../gcode/types';
import type { SimData } from '../worker/protocol';

export type ColorMode = 'feature' | 'filament' | 'nozzle' | 'speed' | 'layer' | 'collision' | 'zslope';

export const COLOR_MODES: { id: ColorMode; label: string }[] = [
  { id: 'feature', label: 'Bahntyp' },
  { id: 'filament', label: 'Filament' },
  { id: 'nozzle', label: 'Düse' },
  { id: 'speed', label: 'Geschwindigkeit' },
  { id: 'zslope', label: 'Z-Neigung (Non-Planar)' },
  { id: 'layer', label: 'Schicht' },
  { id: 'collision', label: 'Kollisionen' },
];

/** Farben je Bahntyp, angelehnt an Bambu Studio */
export const FEATURE_COLORS: Record<string, string> = {
  Unbekannt: '#9aa0a6',
  'Outer wall': '#ff8c1a',
  'Inner wall': '#ffd23f',
  'Overhang wall': '#3b6fe0',
  'Sparse infill': '#b3245a',
  'Internal solid infill': '#9a3bd1',
  'Top surface': '#ff4d4d',
  'Bottom surface': '#5dd39e',
  Bridge: '#4aa3df',
  'Gap infill': '#ffffff',
  Support: '#2ec27e',
  'Support interface': '#13804f',
  'Support transition': '#5f9e7a',
  Brim: '#00b2b2',
  Skirt: '#00b2b2',
  'Prime tower': '#a0a7b4',
  'Floating vertical shell': '#ff9fc8',
  Ironing: '#ffb3b3',
  Custom: '#6b7280',
};

const NOZZLE_COLORS = ['#00ae42', '#2f7df6'];

function hex(c: string): [number, number, number] {
  const v = parseInt(c.replace('#', '').slice(0, 6).padEnd(6, '0'), 16);
  return [(v >> 16) & 255, (v >> 8) & 255, v & 255];
}

/** Turbo-ähnlicher Farbverlauf 0..1 */
function ramp(t: number): [number, number, number] {
  t = Math.min(1, Math.max(0, t));
  const stops: [number, number, number][] = [
    [48, 18, 59],
    [70, 107, 227],
    [27, 207, 212],
    [97, 252, 108],
    [210, 233, 53],
    [254, 155, 45],
    [217, 56, 6],
  ];
  const f = t * (stops.length - 1);
  const i = Math.min(stops.length - 2, Math.floor(f));
  const u = f - i;
  const a = stops[i],
    b = stops[i + 1];
  return [a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u];
}

export interface Legend {
  title: string;
  items?: { color: string; label: string }[];
  ramp?: { min: string; max: string };
}

/** Berechnet die Farbe jeder Extrusions-Instanz für den gewählten Modus */
export function computeColors(d: SimData, mode: ColorMode, out: Uint8Array, filamentColors: string[]): Legend {
  const m = d.moves;
  const n = d.extMove.length;
  const put = (k: number, c: [number, number, number]) => {
    out[k * 3] = c[0];
    out[k * 3 + 1] = c[1];
    out[k * 3 + 2] = c[2];
  };
  if (mode === 'feature') {
    const pal = FEATURES.map((f) => hex(FEATURE_COLORS[f] ?? '#999999'));
    const used = new Set<number>();
    for (let k = 0; k < n; k++) {
      const f = m.feature[d.extMove[k]];
      used.add(f);
      put(k, pal[f]);
    }
    return {
      title: 'Bahntyp',
      items: [...used].sort((a, b) => a - b).map((f) => ({ color: FEATURE_COLORS[FEATURES[f]] ?? '#999', label: FEATURES[f] })),
    };
  }
  if (mode === 'filament') {
    const pal = filamentColors.map(hex);
    for (let k = 0; k < n; k++) put(k, pal[m.filament[d.extMove[k]]] ?? [150, 150, 150]);
    return {
      title: 'Filament',
      items: d.filaments.map((f, i) => ({ color: filamentColors[i] ?? f.color, label: `${i + 1}: ${f.type}` })),
    };
  }
  if (mode === 'nozzle') {
    const pal = NOZZLE_COLORS.map(hex);
    for (let k = 0; k < n; k++) put(k, pal[m.nozzle[d.extMove[k]]] ?? pal[0]);
    return {
      title: 'Düse',
      items: [
        { color: NOZZLE_COLORS[0], label: 'Düse 1 (links)' },
        { color: NOZZLE_COLORS[1], label: 'Düse 2 (rechts)' },
      ],
    };
  }
  if (mode === 'speed') {
    let max = 1;
    for (let k = 0; k < n; k++) max = Math.max(max, d.plan.vCruise[d.extMove[k]]);
    max = Math.min(max, 1000);
    for (let k = 0; k < n; k++) put(k, ramp(d.plan.vCruise[d.extMove[k]] / max));
    return { title: 'Geschwindigkeit (tatsächlich erreicht)', ramp: { min: '0 mm/s', max: `${max.toFixed(0)} mm/s` } };
  }
  if (mode === 'zslope') {
    // Neigung der Bahn: 0° = planar, 90° = senkrecht
    for (let k = 0; k < n; k++) {
      const o = k * 3;
      const dx = d.instEnd[o] - d.instStart[o],
        dy = d.instEnd[o + 1] - d.instStart[o + 1],
        dz = d.instEnd[o + 2] - d.instStart[o + 2];
      const ang = Math.atan2(Math.abs(dz), Math.hypot(dx, dy));
      put(k, Math.abs(dz) < 1e-4 ? [120, 124, 132] : ramp(0.1 + 0.9 * Math.min(1, ang / (Math.PI / 4))));
    }
    return { title: 'Z-Neigung der Bahn', ramp: { min: 'leicht geneigt (planar = grau)', max: '≥ 45°' } };
  }
  if (mode === 'layer') {
    const L = Math.max(1, d.layers.length);
    for (let k = 0; k < n; k++) put(k, ramp(d.instLayer[k] / L));
    return { title: 'Schicht', ramp: { min: '1', max: String(L) } };
  }
  // Kollisionen
  const sev = d.collisions.moveSeverity;
  const ok: [number, number, number] = [150, 156, 166];
  const warn: [number, number, number] = [255, 176, 32];
  const crit: [number, number, number] = [230, 40, 40];
  for (let k = 0; k < n; k++) {
    const s = sev[d.extMove[k]];
    put(k, s === 2 ? crit : s === 1 ? warn : ok);
  }
  return {
    title: 'Kollisionen',
    items: [
      { color: '#969ca6', label: 'ok' },
      { color: '#ffb020', label: 'Warnung' },
      { color: '#e62828', label: 'kritisch' },
    ],
  };
}
