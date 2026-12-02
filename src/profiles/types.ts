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
  /** Standard-Düsendurchmesser (mm), falls die Datei keinen nennt */
  diameter?: number;
}

export interface PrinterProfile {
  id: 'a1' | 'x1c' | 'h2d' | 'x2d' | 'giga';
  /** Hersteller, für die Gruppierung in der Auswahl */
  vendor?: 'Bambu Lab' | 'Elegoo';
  name: string;
  /** Wert von `printer_model` im Config-Block */
  printerModel: string;
  /** Wert von `printer_model_id` in slice_info.config */
  modelId: string;
  /**
   * bedslinger: Bett fährt in Y (A1). corexy: Bett fährt in Z nach unten (X1C, H2D, X2D).
   * gantry: Bett steht still, Kopf fährt in X/Y, das Portal in Z (Elegoo Giga).
   */
  kinematics: 'bedslinger' | 'corexy' | 'gantry';
  /** Offenes Gestell ohne Gehäuse */
  open?: boolean;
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
