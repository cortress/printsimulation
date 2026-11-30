import type { LayerInfo, ParsedMoves, ParseResult } from '../gcode/types';
import type { FilamentInfo } from '../loader/threemf';
import type { CollisionResult } from '../sim/collision';
import type { HeadModel } from '../sim/headModel';
import type { Plan } from '../sim/planner';

export interface SimData {
  name: string;
  profileId: string;
  printerModel: string;
  header: ParseResult['header'];
  config: Record<string, string>;
  layers: LayerInfo[];
  printStartMove: number;
  moves: ParsedMoves;
  plan: Plan;
  collisions: CollisionResult;
  head: HeadModel;
  filaments: FilamentInfo[];
  unknown: Record<string, number>;
  lineCount: number;
  /** je Extrusions-Instanz: Index der Bewegung */
  extMove: Uint32Array;
  /** Anzahl Extrusionen vor Bewegung i (Länge count+1) */
  extPrefix: Uint32Array;
  /** Instanzdaten für die GPU: Start/Ende (je 3), Breite/Höhe (2), Layer (1) */
  instStart: Float32Array;
  instEnd: Float32Array;
  instSize: Float32Array;
  instLayer: Float32Array;
  /** Fahrwege als Liniensegmente (je 6 Floats) und Präfix-Zähler */
  travelPos: Float32Array;
  travelPrefix: Uint32Array;
  timings: Record<string, number>;
  stats: {
    extrudeLength: number;
    travelLength: number;
    filamentPerFilament: number[];
    nozzleChanges: number;
    filamentChanges: number;
  };
}

export type ToWorker =
  | { type: 'open'; buffer: ArrayBuffer; name: string }
  | { type: 'plate'; plate: number }
  | { type: 'lines'; id: number; from: number; to: number }
  | { type: 'recheck'; head: HeadModel; profileId?: string };

export type FromWorker =
  | { type: 'progress'; stage: string; fraction: number }
  | { type: 'plates'; plates: { index: number; sliced: boolean; thumbnail?: Uint8Array }[] }
  | { type: 'result'; data: SimData }
  | { type: 'collisions'; collisions: CollisionResult; head: HeadModel }
  | { type: 'lines'; id: number; from: number; lines: string[] }
  | { type: 'error'; message: string };
