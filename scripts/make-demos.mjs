// Erzeugt synthetische Beispiel-G-Codes für die öffentliche Seite (keine Kundendaten).
// Aufruf: node scripts/make-demos.mjs
import { mkdirSync, writeFileSync } from 'node:fs';

const OUT = new URL('../public/examples/', import.meta.url);
mkdirSync(OUT, { recursive: true });

const PRINTERS = {
  x1c: {
    printer_model: 'Bambu Lab X1 Carbon',
    printable_area: '0x0,256x0,256x256,0x256',
    printable_height: '250',
    nozzle_diameter: '0.4',
    nozzle_height: '4.2',
    extruder_clearance_height_to_rod: '34',
    extruder_clearance_dist_to_rod: '33',
    machine_max_speed_x: '500,200',
    machine_max_speed_y: '500,200',
    machine_max_acceleration_x: '20000,20000',
    machine_max_acceleration_y: '20000,20000',
    machine_max_acceleration_extruding: '20000,20000',
    machine_max_acceleration_travel: '9000,9000',
    machine_max_jerk_x: '9,9',
  },
  h2d: {
    printer_model: 'Bambu Lab H2D',
    printable_area: '0x0,350x0,350x320,0x320',
    printable_height: '325',
    extruder_printable_area: '0x0,325x0,325x320,0x320#25x0,350x0,350x320,25x320',
    extruder_printable_height: '320,325',
    nozzle_diameter: '0.4,0.4',
    nozzle_height: '4',
    extruder_clearance_height_to_rod: '47.4',
    extruder_clearance_dist_to_rod: '50',
    machine_max_speed_x: '1000,1000',
    machine_max_speed_y: '1000,1000',
    machine_max_acceleration_x: '20000,20000',
    machine_max_acceleration_y: '20000,20000',
    machine_max_acceleration_extruding: '20000,20000',
    machine_max_acceleration_travel: '9000,9000',
    machine_max_jerk_x: '9,9',
    machine_switch_extruder_time: '5.6',
    filament_map: '1,2',
  },
};

class G {
  constructor() {
    this.lines = [];
    this.x = 0;
    this.y = 0;
    this.z = 0;
    this.layers = 0;
  }
  push(...l) {
    this.lines.push(...l);
  }
  feature(name, width = 0.45) {
    this.push(`; FEATURE: ${name}`, `; LINE_WIDTH: ${width}`);
  }
  layer(z, h) {
    this.layers++;
    this.push('; CHANGE_LAYER', `; Z_HEIGHT: ${z.toFixed(3)}`, `; LAYER_HEIGHT: ${h.toFixed(3)}`);
  }
  travel(x, y, z = this.z, hop = 0.4) {
    if (hop > 0) this.push(`G1 Z${(Math.max(this.z, z) + hop).toFixed(3)} F1200`);
    this.push(`G1 X${x.toFixed(3)} Y${y.toFixed(3)} F30000`, `G1 Z${z.toFixed(3)} F1200`);
    this.x = x;
    this.y = y;
    this.z = z;
  }
  /** Extrusion mit passender E-Menge für Breite w und Höhe h */
  line(x, y, z = this.z, w = 0.45, h = 0.2, f = 6000) {
    const len = Math.hypot(x - this.x, y - this.y, z - this.z);
    const e = (len * w * h) / (Math.PI * 0.875 * 0.875);
    this.push(`G1 X${x.toFixed(3)} Y${y.toFixed(3)}${z !== this.z ? ` Z${z.toFixed(3)}` : ''} E${e.toFixed(5)} F${f}`);
    this.x = x;
    this.y = y;
    this.z = z;
  }
  rect(x0, y0, x1, y1, z, h) {
    this.travel(x0, y0, z);
    this.line(x1, y0, z, 0.45, h);
    this.line(x1, y1, z, 0.45, h);
    this.line(x0, y1, z, 0.45, h);
    this.line(x0, y0, z, 0.45, h);
  }
  zigzag(x0, y0, x1, y1, z, h, spacing = 0.45, alongX = true) {
    if (alongX) {
      let dir = 1;
      this.travel(x0, y0, z);
      for (let y = y0; y <= y1 + 1e-6; y += spacing) {
        this.line(this.x, y, z, 0.45, h);
        this.line(dir > 0 ? x1 : x0, y, z, 0.45, h);
        dir = -dir;
      }
    } else {
      let dir = 1;
      this.travel(x0, y0, z);
      for (let x = x0; x <= x1 + 1e-6; x += spacing) {
        this.line(x, this.y, z, 0.45, h);
        this.line(x, dir > 0 ? y1 : y0, z, 0.45, h);
        dir = -dir;
      }
    }
  }
}

function wrap(printer, title, g, extra = {}) {
  const cfg = { ...PRINTERS[printer], ...extra };
  const head = [
    '; HEADER_BLOCK_START',
    `; BambuStudio Demo (synthetisch erzeugt: ${title})`,
    `; total layer number: ${g.layers}`,
    '; HEADER_BLOCK_END',
    '',
    '; CONFIG_BLOCK_START',
    ...Object.entries(cfg).map(([k, v]) => `; ${k} = ${v}`),
    '; CONFIG_BLOCK_END',
    '',
    'G90',
    'M83',
    'M204 S6000',
    'G1 X128 Y128 Z5 F30000',
  ];
  return [...head, ...g.lines, 'G1 Z' + (g.z + 10).toFixed(2) + ' F1200', 'G1 X10 Y250 F30000', ''].join('\n');
}

// 1) Non-Planar: Block mit welliger Oberfläche (X1C)
{
  const g = new G();
  const x0 = 98,
    x1 = 158,
    y0 = 98,
    y1 = 158;
  const h = 0.2;
  const base = 4;
  const surf = (x, y) => base + 2.2 * Math.sin((x - x0) / 9) * Math.cos((y - y0) / 11) + 2.2;
  // planare Schichten bis unter die Welle
  for (let z = h; z <= base + 1e-6; z += h) {
    g.layer(z, h);
    g.feature('Outer wall');
    g.rect(x0, y0, x1, y1, z, h);
    g.feature('Sparse infill');
    g.zigzag(x0 + 1, y0 + 1, x1 - 1, y1 - 1, z, h, 2.5, g.layers % 2 === 0);
  }
  // Nicht-planare Lagen: jede Lage liegt mindestens 0.25 mm über der vorigen,
  // die Welle wächst von Lage zu Lage, bis die letzte Lage der Oberfläche folgt.
  const layersNP = 12;
  const lh = 0.25;
  for (let k = 1; k <= layersNP; k++) {
    g.layer(base + k * lh, lh);
    g.feature(k === layersNP ? 'Top surface' : 'Internal solid infill');
    const frac = k / layersNP;
    const zAt = (x, y) => base + k * lh + (surf(x, y) - base) * frac;
    let dir = 1;
    let first = true;
    for (let y = y0 + 0.5; y <= y1 - 0.5 + 1e-6; y += k === layersNP ? 0.42 : 0.9) {
      const xs = dir > 0 ? [x0 + 0.5, x1 - 0.5] : [x1 - 0.5, x0 + 0.5];
      if (first) {
        g.travel(xs[0], y, zAt(xs[0], y));
        first = false;
      } else g.line(xs[0], y, zAt(xs[0], y), 0.45, lh);
      const steps = 60;
      for (let s = 1; s <= steps; s++) {
        const x = xs[0] + ((xs[1] - xs[0]) * s) / steps;
        g.line(x, y, zAt(x, y), 0.45, lh, 4800);
      }
      dir = -dir;
    }
  }
  writeFileSync(new URL('nonplanar-welle-x1c.gcode', OUT), wrap('x1c', 'Non-Planar Welle', g, { filament_colour: '#2f7df6', filament_type: 'PLA' }));
}

// 2) Kollision: hohe Wand zuerst, dann ein flaches Teil direkt daneben (X1C)
{
  const g = new G();
  const h = 0.2;
  for (let z = h; z <= 30 + 1e-6; z += h) {
    g.layer(z, h);
    g.feature('Outer wall');
    g.rect(110, 120, 150, 124, z, h);
  }
  // „sequenziell“ gedrucktes zweites Teil vor der Wand, viel zu nah
  for (let z = h; z <= 1.0 + 1e-6; z += h) {
    g.layer(z, h);
    g.feature('Outer wall');
    g.rect(105, 105, 155, 114, z, h);
    g.feature('Sparse infill');
    g.zigzag(106, 106, 154, 113, z, h, 1.5);
  }
  writeFileSync(new URL('kollision-wand-x1c.gcode', OUT), wrap('x1c', 'Kollision neben hoher Wand', g, { filament_colour: '#ff8c1a', filament_type: 'PETG' }));
}

// 3) Non-Planar zu steil: Rampe mit 50° Neigung über einer planaren Basis (X1C)
{
  const g = new G();
  const h = 0.2;
  for (let z = h; z <= 2 + 1e-6; z += h) {
    g.layer(z, h);
    g.feature('Outer wall');
    g.rect(100, 100, 160, 140, z, h);
    g.feature('Internal solid infill');
    g.zigzag(101, 101, 159, 139, z, h, 0.45);
  }
  // nicht-planare Lagen: Dach mit steilen Flanken (bis 50°)
  for (let k = 1; k <= 6; k++) {
    g.layer(2 + k * 0.3, 0.3);
    g.feature('Top surface');
    const roof = (x) => 2 + k * 0.3 + Math.max(0, 12 - Math.abs(x - 130) * 1.2) * (k / 6);
    for (let y = 102; y <= 138; y += 0.45) {
      g.travel(102, y, roof(102), 0.6);
      for (let x = 102.5; x <= 158; x += 0.5) g.line(x, y, roof(x), 0.45, 0.3, 3000);
    }
  }
  writeFileSync(new URL('nonplanar-steil-x1c.gcode', OUT), wrap('x1c', 'Non-Planar zu steil', g, { filament_colour: '#9a3bd1', filament_type: 'PLA' }));
}

// 4) Zwei Düsen: zweifarbiger Würfel mit Düsenwechsel je Schicht (H2D)
{
  const g = new G();
  const h = 0.2;
  let tool = 0;
  g.push('T0');
  for (let z = h; z <= 12 + 1e-6; z += h) {
    g.layer(z, h);
    for (const t of [0, 1]) {
      if (t !== tool) {
        g.push('; CP TOOLCHANGE START', `; NOZZLE_CHANGE_START OF${tool} NF${t} ON${tool} NN${t}`, `; NOZZLE_CHANGE_END`, `M620 S${t}A`, `T${t}`, `M621 S${t}A`);
        tool = t;
      }
      g.feature(t === 0 ? 'Outer wall' : 'Inner wall');
      if (t === 0) g.rect(150, 140, 190, 180, z, h);
      else {
        g.rect(152, 142, 188, 178, z, h);
        g.feature('Sparse infill');
        g.zigzag(153, 143, 187, 177, z, h, 3, Math.round(z / h) % 2 === 0);
      }
    }
  }
  writeFileSync(
    new URL('zwei-duesen-h2d.gcode', OUT),
    wrap('h2d', 'Zwei Düsen', g, { filament_colour: '#ff8c1a;#2f7df6', filament_type: 'PLA;PLA', nozzle_diameter: '0.4,0.4' }),
  );
}

writeFileSync(
  new URL('index.json', OUT),
  JSON.stringify(
    [
      { file: 'nonplanar-welle-x1c.gcode', title: 'Non-Planar: wellige Oberfläche (X1C)' },
      { file: 'nonplanar-steil-x1c.gcode', title: 'Non-Planar: zu steile Flanken (X1C)' },
      { file: 'kollision-wand-x1c.gcode', title: 'Kollision: Teil neben hoher Wand (X1C)' },
      { file: 'zwei-duesen-h2d.gcode', title: 'Zwei Düsen mit Wechsel (H2D)' },
    ],
    null,
    2,
  ),
);
console.log('Beispiele erzeugt');
