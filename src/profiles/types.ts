/** Rechteck in Bettkoordinaten (mm): [xMin, yMin, xMax, yMax] */
export type Area = [number, number, number, number];

export interface NozzleProfile {
  /** Anzeigename, z. B. „Links“ */
  name: string;
  /** Erreichbarer Bereich dieser Düse auf dem Bett */
  area: Area;
  /** Maximale Druckhöhe dieser Düse (mm) */
  maxHeight: number;
  /** Direct Drive oder Bowden */
  feed: 'direct' | 'bowden';
}

export interface PrinterProfile {
  id: 'a1' | 'x1c' | 'h2d' | 'x2d';
  name: string;
  /** Wert von `printer_model` im Config-Block */
  printerModel: string;
  /** Wert von `printer_model_id` in slice_info.config */
  modelId: string;
  kinematics: 'bedslinger' | 'corexy';
  /** Druckbereich gesamt (mm) */
  buildVolume: { x: number; y: number; z: number };
  nozzles: NozzleProfile[];
  maxSpeed: number;
  maxAccel: number;
  /** Bereiche, in denen nicht gedruckt werden darf (z. B. Auswurf) */
  excludeAreas: Area[];
  /** Wie sicher die Werte sind */
  verified: boolean;
  notes: string;
}
