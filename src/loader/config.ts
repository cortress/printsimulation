import type { Area } from '../profiles/types';

/**
 * Liest den `; CONFIG_BLOCK_START … ; CONFIG_BLOCK_END`-Block von
 * Bambu Studio als Schlüssel/Wert-Paare.
 */
export function parseConfigBlock(gcode: string): Map<string, string> {
  const config = new Map<string, string>();
  const start = gcode.indexOf('; CONFIG_BLOCK_START');
  if (start < 0) return config;
  const end = gcode.indexOf('; CONFIG_BLOCK_END', start);
  const block = gcode.slice(start, end < 0 ? undefined : end);
  for (const line of block.split('\n')) {
    const m = /^; ([A-Za-z0-9_]+) = ?(.*)$/.exec(line.trimEnd());
    if (m) config.set(m[1], m[2]);
  }
  return config;
}

/** Wandelt `0x0,256x0,256x256,0x256` in ein umschließendes Rechteck. */
export function parseArea(value: string): Area {
  const pts = value.split(',').map((p) => p.split('x').map(Number));
  const xs = pts.map((p) => p[0]);
  const ys = pts.map((p) => p[1]);
  return [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)];
}

/** `extruder_printable_area` enthält einen Bereich je Düse, getrennt mit `#`. */
export function parseNozzleAreas(value: string): Area[] {
  return value.split('#').filter(Boolean).map(parseArea);
}

export interface HeaderInfo {
  slicerVersion?: string;
  totalLayers?: number;
  estimatedTime?: string;
  maxZ?: number;
}

/** Liest die wichtigsten Angaben aus dem `HEADER_BLOCK`. */
export function parseHeader(gcode: string): HeaderInfo {
  const head = gcode.slice(0, 20000);
  const info: HeaderInfo = {};
  const version = /^; BambuStudio ([\d.]+)/m.exec(head);
  if (version) info.slicerVersion = version[1];
  const layers = /^; total layer number: (\d+)/m.exec(head);
  if (layers) info.totalLayers = Number(layers[1]);
  const time = /total estimated time: ([^\n;]+)/m.exec(head);
  if (time) info.estimatedTime = time[1].trim();
  const z = /^; max_z_height: ([\d.]+)/m.exec(head);
  if (z) info.maxZ = Number(z[1]);
  return info;
}
