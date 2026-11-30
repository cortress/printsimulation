import { strFromU8, unzipSync } from 'fflate';

export interface PlateInfo {
  index: number;
  /** Platte hat G-Code (wurde gesliced) */
  sliced: boolean;
  /** Vorschaubild als PNG-Daten */
  thumbnail?: Uint8Array;
}

export interface FilamentInfo {
  id: number;
  type: string;
  color: string;
  usedG?: number;
  /** logische Düse laut slice_info (group_id) */
  nozzle?: number;
}

export interface PlateData {
  gcode: Uint8Array;
  sliceInfo?: string;
  plateJson?: string;
  filaments: FilamentInfo[];
  printerModelId?: string;
}

export function isZip(bytes: Uint8Array): boolean {
  return bytes.length > 4 && bytes[0] === 0x50 && bytes[1] === 0x4b;
}

/** Listet die Platten eines .gcode.3mf, ohne die großen G-Code-Dateien zu entpacken */
export function listPlates(bytes: Uint8Array): PlateInfo[] {
  const names: string[] = [];
  const thumbs = unzipSync(bytes, {
    filter: (f) => {
      names.push(f.name);
      return /^Metadata\/plate_\d+\.png$/.test(f.name);
    },
  });
  const plates = new Map<number, PlateInfo>();
  for (const name of names) {
    const m = /^Metadata\/plate_(\d+)\.(gcode|png)$/.exec(name);
    if (!m) continue;
    const idx = Number(m[1]);
    const p = plates.get(idx) ?? { index: idx, sliced: false };
    if (m[2] === 'gcode') p.sliced = true;
    else p.thumbnail = thumbs[name];
    plates.set(idx, p);
  }
  return [...plates.values()].sort((a, b) => a.index - b.index);
}

/** Liest Filamente aus slice_info.config */
export function parseSliceInfo(xml: string, plate: number): { filaments: FilamentInfo[]; printerModelId?: string } {
  // slice_info kann mehrere <plate>-Blöcke enthalten
  const blocks = xml.split('<plate>').slice(1);
  const block =
    blocks.find((b) => new RegExp(`key="index" value="${plate}"`).test(b)) ?? blocks[0] ?? xml;
  const filaments: FilamentInfo[] = [];
  const re = /<filament ([^>]*)\/>/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(block))) {
    const attr = (k: string) => new RegExp(`${k}="([^"]*)"`).exec(m![1])?.[1];
    filaments.push({
      id: Number(attr('id') ?? filaments.length + 1),
      type: attr('type') ?? '?',
      color: attr('color') ?? '#888888',
      usedG: attr('used_g') ? Number(attr('used_g')) : undefined,
      nozzle: attr('group_id') !== undefined ? Number(attr('group_id')) : undefined,
    });
  }
  const printerModelId = /key="printer_model_id" value="([^"]+)"/.exec(block)?.[1];
  return { filaments, printerModelId };
}

export function readPlate(bytes: Uint8Array, plate: number): PlateData {
  const want = new Set([`Metadata/plate_${plate}.gcode`, 'Metadata/slice_info.config', `Metadata/plate_${plate}.json`]);
  const files = unzipSync(bytes, { filter: (f) => want.has(f.name) });
  const gcode = files[`Metadata/plate_${plate}.gcode`];
  if (!gcode) throw new Error(`Platte ${plate} enthält keinen G-Code. Bitte in Bambu Studio slicen und als „.gcode.3mf“ exportieren.`);
  const sliceInfo = files['Metadata/slice_info.config'] ? strFromU8(files['Metadata/slice_info.config']) : undefined;
  const info = sliceInfo ? parseSliceInfo(sliceInfo, plate) : { filaments: [] };
  return {
    gcode,
    sliceInfo,
    plateJson: files[`Metadata/plate_${plate}.json`] ? strFromU8(files[`Metadata/plate_${plate}.json`]) : undefined,
    filaments: info.filaments,
    printerModelId: info.printerModelId,
  };
}
