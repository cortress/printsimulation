import type { PrinterProfile } from './types';

/**
 * Druckerprofile. Werte mit `verified: true` stammen aus echten
 * Bambu-Studio-Dateien (siehe docs/PLAN.md, Abschnitt 2.7). Elegoo-Dateien kommen aus
 * OrcaSlicer bzw. ElegooSlicer (Klipper-G-Code ohne Bambu-Befehle).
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
  {
    id: 'giga',
    vendor: 'Elegoo',
    name: 'Elegoo OrangeStorm Giga',
    printerModel: 'Elegoo OrangeStorm Giga',
    modelId: 'Elegoo-OS-Giga',
    kinematics: 'gantry',
    open: true,
    // Druckbereich laut OrcaSlicer-Profil (printable_area 810×805, printable_height 1010);
    // Elegoo nennt offiziell 800 × 800 × 1000 mm.
    buildVolume: { x: 810, y: 805, z: 1010 },
    nozzles: [{ name: 'Düse', area: [0, 0, 810, 805], maxHeight: 1010, feed: 'direct', diameter: 0.6 }],
    maxSpeed: 300,
    maxAccel: 5000,
    excludeAreas: [],
    verified: false,
    notes:
      'Werte aus dem OrcaSlicer-Profil „Elegoo OrangeStorm Giga 0.6 nozzle“ (AGPL-3.0) und dem Elegoo-Datenblatt: ' +
      '300 mm/s, 5000 mm/s², 0,6-mm-Düse ab Werk, Klipper, vier Heizbett-Zonen (je 410 × 410 mm), Bett steht still. ' +
      'Noch keine echte Giga-Datei geprüft. Mehrere Druckköpfe (parallel_printheads) werden nicht simuliert.',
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
