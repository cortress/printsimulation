import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { parseDuration, parseGcode } from '../gcode/parser';
import { A_NOZZLE_CHANGE, F_EXTRUDE, F_TRAVEL } from '../gcode/types';
import { profileById } from '../profiles';
import { runCollisionCheck } from './collision';
import { headModelFor } from './headModel';
import { distanceAt, limitsFromConfig, moveAtTime, planMoves } from './planner';

const fixture = (path: string) => readFileSync(new URL(`../../test/fixtures/${path}`, import.meta.url), 'utf8');
const x1c = profileById('x1c')!;

/** Kleiner Hilfsgenerator für synthetischen G-Code */
function wallThenTravel(wallHeight: number, travelZ: number, gap: number, xFrom = 100, xTo = 140): string {
  const out = ['G90', 'M83', '; CHANGE_LAYER', '; Z_HEIGHT: 0.2'];
  for (let z = 0.2; z <= wallHeight + 1e-6; z += 0.2) {
    out.push(`G1 X100 Y100 Z${z.toFixed(2)} F6000`, 'G1 X140 Y100 E2 F3000', 'G1 X100 Y100 E2');
  }
  // Fahrt neben der Wand vorbei in geringer Höhe
  out.push(`G1 Z${travelZ} F600`, `G1 X${xFrom} Y${100 - gap} F6000`, `G1 X${xTo} Y${100 - gap} E1 F3000`);
  return out.join('\n');
}

function simulate(text: string, profile = x1c) {
  const r = parseGcode(text);
  const plan = planMoves(r.moves, limitsFromConfig(r.config), { printStartMove: r.printStartMove });
  const col = runCollisionCheck(r.moves, plan, headModelFor(profile, r.config), profile, { printStartMove: r.printStartMove });
  return { r, plan, col };
}

describe('Parser', () => {
  it('liest Dauer-Angaben', () => {
    expect(parseDuration('2h 38m 12s')).toBe(9492);
    expect(parseDuration('1d 1s')).toBe(86401);
  });

  it('zerlegt Bögen und behält Endpunkt und Extrusion', () => {
    const r = parseGcode('G90\nM83\nG1 X10 Y0 F600\nG2 X0 Y10 I-10 J0 E5');
    const m = r.moves;
    const last = m.count;
    expect(m.pos[last * 3]).toBeCloseTo(0, 4);
    expect(m.pos[last * 3 + 1]).toBeCloseTo(10, 4);
    let e = 0;
    for (let i = 1; i < m.count; i++) e += m.e[i];
    expect(e).toBeCloseTo(5, 4);
    expect(m.count).toBeGreaterThan(10);
  });

  it('versteht Helix-Z-Hop mit P1 (volle Umdrehung)', () => {
    const r = parseGcode('G90\nG1 X10 Y10 Z0.2\nG17\nG2 Z0.6 I0.86 J0.86 P1 F60000');
    const m = r.moves;
    expect(m.pos[m.count * 3 + 2]).toBeCloseTo(0.6, 5);
    expect(m.count).toBeGreaterThan(4);
  });

  it('erlaubt Non-Planar-Z innerhalb einer Schicht', () => {
    const lines = ['G90', 'M83', '; CHANGE_LAYER', '; Z_HEIGHT: 1', 'G1 X0 Y0 Z1 F3000'];
    for (let i = 1; i <= 50; i++) lines.push(`G1 X${i} Y0 Z${(1 + Math.sin(i / 5)).toFixed(3)} E0.05`);
    const r = parseGcode(lines.join('\n'));
    expect(r.layers).toHaveLength(1);
    const zs = new Set<number>();
    for (let i = 0; i < r.moves.count; i++) if (r.moves.flags[i] & F_EXTRUDE) zs.add(Math.round(r.moves.pos[(i + 1) * 3 + 2] * 100));
    expect(zs.size).toBeGreaterThan(20);
  });

  it('erkennt Düsenwechsel beim H2D (T + filament_map)', () => {
    const r = parseGcode(fixture('h2d/schutzkappe-excerpt.gcode'));
    const changes = Array.from(r.moves.action).filter((a) => a === A_NOZZLE_CHANGE).length;
    expect(changes).toBeGreaterThanOrEqual(1);
    expect(new Set(r.moves.nozzle)).toEqual(new Set([0, 1]));
  });

  it('liest Header-Zeiten der Bambu-Dateien', () => {
    const r = parseGcode(fixture('x1c/pck2-excerpt.gcode'));
    expect(r.header.modelTime).toBe(2 * 3600 + 38 * 60 + 12);
    expect(r.header.totalTime).toBe(2 * 3600 + 44 * 60 + 54);
    expect(r.config['printer_model']).toBe('Bambu Lab X1 Carbon');
  });
});

describe('Planer', () => {
  it('rechnet eine einzelne Bewegung als Trapez', () => {
    const r = parseGcode('M204 S1000\nG1 X100 F6000');
    const lim = { ...limitsFromConfig({}), maxAccelTravel: 1000 };
    const plan = planMoves(r.moves, lim);
    // 100 mm, v = 100 mm/s, a = 1000: 0,1 s hoch, 0,1 s runter (je 5 mm), 90 mm mit 100 mm/s
    expect(plan.totalTime).toBeCloseTo(0.2 + 0.9, 3);
    expect(distanceAt(plan, 0, 0.1)).toBeCloseTo(5, 3);
    expect(distanceAt(plan, 0, plan.totalTime)).toBeCloseTo(100, 3);
    expect(moveAtTime(plan.t, 0.5)).toBe(0);
  });

  it('wird bei Geradeaus-Fahrten nicht langsamer', () => {
    const r = parseGcode('M204 S1000\nG1 X50 F6000\nG1 X100');
    const plan = planMoves(r.moves, { ...limitsFromConfig({}), maxAccelTravel: 1000 });
    expect(plan.totalTime).toBeCloseTo(1.1, 2);
  });
});

describe('Kollisionsprüfung', () => {
  it('meldet keine Kollisionen bei normalem planaren Druck', () => {
    for (const f of ['x1c/pck2-excerpt.gcode', 'h2d/schutzkappe-excerpt.gcode', 'x2d/dichtung-excerpt.gcode', 'a1/objektivhalter-excerpt.gcode']) {
      const text = fixture(f);
      const r = parseGcode(text);
      const id = f.split('/')[0];
      const { col } = simulate(text, profileById(id)!);
      expect(col.events.filter((e) => e.kind === 'collision'), f).toEqual([]);
      expect(r.moves.count).toBeGreaterThan(100);
    }
  });

  it('findet den Heizblock, wenn neben einer hohen Wand tief gefahren wird', () => {
    const { col } = simulate(wallThenTravel(20, 0.4, 6));
    const hit = col.events.find((e) => e.kind === 'collision');
    expect(hit?.part).toBe('Heizblock mit Socke');
    expect(hit!.depth).toBeGreaterThan(10);
  });

  it('findet den Druckkopf bei größerem Abstand', () => {
    const { col } = simulate(wallThenTravel(30, 0.4, 20));
    expect(col.events.some((e) => e.part === 'Druckkopf')).toBe(true);
  });

  it('findet die Gantry über die ganze Breite', () => {
    // Wand 40 mm hoch, danach seitlich daneben und 33 mm weiter vorne tief fahren:
    // der Kopf berührt die Wand nicht, die X-Achse (hinter der Düse, ganze Breite) schon
    const { col } = simulate(wallThenTravel(40, 0.4, 33, 175, 210));
    expect(col.events.some((e) => e.part === 'Gantry / X-Achse')).toBe(true);
  });

  it('bleibt ruhig, wenn der Abstand reicht', () => {
    const { col } = simulate(wallThenTravel(3, 0.4, 60));
    expect(col.events.filter((e) => e.kind === 'collision')).toEqual([]);
  });

  it('meldet, wenn die Düse bei Non-Planar-Bahnen durch Material fährt', () => {
    // flache Platte 2 mm hoch, danach eine Bahn, die bis 1 mm hineintaucht
    const out = ['G90', 'M83', '; CHANGE_LAYER'];
    for (let z = 0.2; z <= 2.0001; z += 0.2) {
      out.push(`G1 X100 Y100 Z${z.toFixed(2)} F6000`);
      for (let y = 100; y <= 110; y += 0.4) out.push(`G1 X120 Y${y.toFixed(2)} E0.5`, `G1 X100 Y${(y + 0.2).toFixed(2)} E0.5`);
    }
    out.push('G1 X90 Y105 Z2.2 F6000', 'G1 X110 Y105 Z1.0 E1', 'G1 X130 Y105 Z2.2 E1');
    const { col } = simulate(out.join('\n'));
    expect(col.events.some((e) => e.kind === 'plow')).toBe(true);
  });

  it('meldet keine Fehlalarme bei sanfter Non-Planar-Oberfläche entlang der eigenen Bahn', () => {
    const out = ['G90', 'M83', '; CHANGE_LAYER', 'G1 X50 Y100 Z1 F6000'];
    for (let x = 50; x <= 150; x += 0.5) out.push(`G1 X${x} Y100 Z${(1 + 0.3 * Math.sin(x / 8)).toFixed(3)} E0.02`);
    const { col } = simulate(out.join('\n'));
    expect(col.events).toEqual([]);
  });

  it('erkennt Fahrten unter das Bett', () => {
    const { col } = simulate('G90\nM83\n; CHANGE_LAYER\nG1 X10 Y10 Z0.2 F600\nG1 X20 Z-0.5');
    expect(col.events.some((e) => e.kind === 'bed')).toBe(true);
  });

  it('markiert Extrusion außerhalb des Düsenbereichs beim H2D', () => {
    const h2d = profileById('h2d')!;
    const { col } = simulate('G90\nM83\n; CHANGE_LAYER\nG1 X340 Y10 Z0.2 F600\nG1 X345 Y10 E1', h2d);
    expect(col.events.some((e) => e.kind === 'area')).toBe(true);
  });

  it('flags gesetzt: Fahrten und Extrusionen', () => {
    const r = parseGcode('G90\nM83\nG1 X10 F600\nG1 X20 E1');
    expect(r.moves.flags[0] & F_TRAVEL).toBeTruthy();
    expect(r.moves.flags[1] & F_EXTRUDE).toBeTruthy();
  });
});
