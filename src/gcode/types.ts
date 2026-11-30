/** Bit-Flags je Bewegung */
export const F_EXTRUDE = 1; // Extrusion mit Bewegung
export const F_TRAVEL = 2; // Fahrt ohne Extrusion
export const F_RETRACT = 4; // E < 0 (Rückzug, auch während Wipe-Fahrten)
export const F_ACTION = 8; // Firmware-Aktion / Wartezeit ohne Bewegung
export const F_START = 16; // gehört zur Start-Sequenz (vor dem ersten Layer)
export const F_EONLY = 32; // nur Extruder bewegt sich (Rückzug/Vorschub)

/** Feature-Typen aus `; FEATURE:` */
export const FEATURES = [
  'Unbekannt',
  'Outer wall',
  'Inner wall',
  'Overhang wall',
  'Sparse infill',
  'Internal solid infill',
  'Top surface',
  'Bottom surface',
  'Bridge',
  'Gap infill',
  'Support',
  'Support interface',
  'Support transition',
  'Brim',
  'Skirt',
  'Prime tower',
  'Floating vertical shell',
  'Ironing',
  'Custom',
] as const;

export const FEATURE_DE: Record<string, string> = {
  Unbekannt: 'Unbekannt',
  'Outer wall': 'Außenwand',
  'Inner wall': 'Innenwand',
  'Overhang wall': 'Überhangwand',
  'Sparse infill': 'Füllung',
  'Internal solid infill': 'Massive Füllung',
  'Top surface': 'Oberfläche',
  'Bottom surface': 'Unterseite',
  Bridge: 'Brücke',
  'Gap infill': 'Lückenfüllung',
  Support: 'Stützen',
  'Support interface': 'Stützen-Schnittstelle',
  'Support transition': 'Stützen-Übergang',
  Brim: 'Brim',
  Skirt: 'Skirt',
  'Prime tower': 'Prime Tower',
  'Floating vertical shell': 'Schwebende Wand',
  Ironing: 'Bügeln',
  Custom: 'Start/Ende (Custom)',
};

export function featureId(name: string): number {
  const i = (FEATURES as readonly string[]).indexOf(name.trim());
  return i < 0 ? 0 : i;
}

/** Firmware-Aktionen, die als Wartezeit ohne Bewegung simuliert werden */
export const ACTIONS = [
  'Keine',
  'Warten (G4)',
  'Düse aufheizen',
  'Bett aufheizen',
  'Düsenwechsel',
  'Filamentwechsel',
  'Vorbereitung (Firmware)',
  'Kammer aufheizen',
] as const;

export const A_NONE = 0;
export const A_DWELL = 1;
export const A_HOTEND = 2;
export const A_BED = 3;
export const A_NOZZLE_CHANGE = 4;
export const A_FILAMENT_CHANGE = 5;
export const A_PREPARE = 6;
export const A_CHAMBER = 7;

/** Ergebnis des Parsers: eine Bewegung je Index i, Startpunkt = pos[i], Endpunkt = pos[i+1] */
export interface ParsedMoves {
  count: number;
  /** (count+1)*3: x,y,z der Punkte */
  pos: Float32Array;
  /** Extrudierte Länge Filament (mm) */
  e: Float32Array;
  /** Soll-Geschwindigkeit mm/s (inkl. M220) */
  feed: Float32Array;
  /** Beschleunigung mm/s² (M204) */
  accel: Float32Array;
  flags: Uint8Array;
  feature: Uint8Array;
  /** logische Düse (0/1) */
  nozzle: Uint8Array;
  /** Filament-Index (0-basiert) */
  filament: Uint8Array;
  layer: Uint32Array;
  line: Uint32Array;
  /** Linienbreite und Schichthöhe (mm) für die Darstellung */
  width: Float32Array;
  height: Float32Array;
  /** Aktion (A_*) und feste Dauer in s für Firmware-Aktionen */
  action: Uint8Array;
  actionTime: Float32Array;
}

export interface LayerInfo {
  /** Z-Höhe laut `; Z_HEIGHT:` */
  z: number;
  /** Index der ersten Bewegung im Layer */
  firstMove: number;
}

export interface ParseResult {
  moves: ParsedMoves;
  layers: LayerInfo[];
  /** Index der ersten Bewegung nach der Start-Sequenz */
  printStartMove: number;
  config: Record<string, string>;
  header: {
    slicerVersion?: string;
    modelTime?: number;
    totalTime?: number;
    totalLayers?: number;
  };
  /** Unbekannte Befehle und wie oft sie vorkamen */
  unknown: Record<string, number>;
  lineCount: number;
  nozzleCount: number;
}
