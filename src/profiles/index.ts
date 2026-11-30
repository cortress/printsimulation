import type { PrinterProfile } from './types';

/**
 * Druckerprofile. Werte mit `verified: true` stammen aus echten
 * Bambu-Studio-Dateien (siehe docs/PLAN.md, Abschnitt 2.7).
 */
export const PROFILES: PrinterProfile[] = [
  {
    id: 'a1',
    name: 'Bambu Lab A1',
    printerModel: 'Bambu Lab A1',
    modelId: 'N2S',
    kinematics: 'bedslinger',
    buildVolume: { x: 256, y: 256, z: 256 },
    nozzles: [{ name: 'Düse', area: [0, 0, 256, 256], maxHeight: 256, feed: 'direct' }],
    maxSpeed: 500,
    maxAccel: 12000,
    excludeAreas: [],
    verified: true,
    notes: 'Aus Objektivhalterung Sony E-Mount.gcode.3mf (Bambu Studio 02.08). Bett bewegt sich in Y.',
  },
  {
    id: 'x1c',
    name: 'Bambu Lab X1 Carbon',
    printerModel: 'Bambu Lab X1 Carbon',
    modelId: 'BL-P001',
    kinematics: 'corexy',
    buildVolume: { x: 256, y: 256, z: 250 },
    nozzles: [{ name: 'Düse', area: [0, 0, 256, 256], maxHeight: 250, feed: 'direct' }],
    maxSpeed: 500,
    maxAccel: 20000,
    excludeAreas: [[0, 0, 18, 28]],
    verified: true,
    notes: 'Aus PCK2.gcode.3mf (Bambu Studio 01.10).',
  },
  {
    id: 'h2d',
    name: 'Bambu Lab H2D',
    printerModel: 'Bambu Lab H2D',
    modelId: 'O1D',
    kinematics: 'corexy',
    buildVolume: { x: 350, y: 320, z: 325 },
    nozzles: [
      { name: 'Links', area: [0, 0, 325, 320], maxHeight: 320, feed: 'direct' },
      { name: 'Rechts', area: [25, 0, 350, 320], maxHeight: 325, feed: 'direct' },
    ],
    maxSpeed: 1000,
    maxAccel: 20000,
    excludeAreas: [],
    verified: true,
    notes: 'Aus Schutzkappe.gcode.3mf (Bambu Studio 02.09). Links/rechts noch zu bestätigen.',
  },
  {
    id: 'x2d',
    name: 'Bambu Lab X2D',
    printerModel: 'Bambu Lab X2D',
    modelId: 'N6',
    kinematics: 'corexy',
    buildVolume: { x: 256, y: 256, z: 261 },
    nozzles: [
      { name: 'Haupt (Direct Drive)', area: [0, 0, 256, 256], maxHeight: 261, feed: 'direct' },
      { name: 'Zweit (Bowden)', area: [20.5, 0, 256, 256], maxHeight: 256, feed: 'bowden' },
    ],
    maxSpeed: 1000,
    maxAccel: 20000,
    excludeAreas: [],
    verified: true,
    notes: 'Aus ML_2590 Dichtung.gcode.3mf (Bambu Studio 02.07).',
  },
];

export function profileById(id: string): PrinterProfile | undefined {
  return PROFILES.find((p) => p.id === id);
}

/** Findet das Profil anhand von `printer_model` oder `printer_model_id`. */
export function detectProfile(printerModelOrId: string): PrinterProfile | undefined {
  const key = printerModelOrId.trim();
  return PROFILES.find((p) => p.printerModel === key || p.modelId === key);
}
