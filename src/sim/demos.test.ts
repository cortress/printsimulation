import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { parseGcode } from '../gcode/parser';
import { detectProfile, profileById } from '../profiles';
import { runCollisionCheck } from './collision';
import { headModelFor } from './headModel';
import { limitsFromConfig, planMoves } from './planner';

function run(file: string, id: string) {
  const text = readFileSync(new URL(`../../public/examples/${file}`, import.meta.url), 'utf8');
  const profile = profileById(id)!;
  const r = parseGcode(text);
  const plan = planMoves(r.moves, limitsFromConfig(r.config), { printStartMove: r.printStartMove });
  const col = runCollisionCheck(r.moves, plan, headModelFor(profile, r.config), profile, { printStartMove: r.printStartMove });
  return { r, plan, col };
}

describe('Beispieldateien', () => {
  it('Welle: keine Kollision', () => {
    const { col } = run('nonplanar-welle-x1c.gcode', 'x1c');
    expect(col.events.filter((e) => e.kind === 'collision')).toHaveLength(0);
  });
  it('Steile Flanken: Heizblock trifft das Material', () => {
    const { col } = run('nonplanar-steil-x1c.gcode', 'x1c');
    expect(col.events.some((e) => e.kind === 'collision')).toBe(true);
  });
  it('Wand: Kopf trifft die Wand', () => {
    const { col } = run('kollision-wand-x1c.gcode', 'x1c');
    expect(col.events.some((e) => e.kind === 'collision')).toBe(true);
  });
  it('Zwei Düsen: Wechsel erkannt, keine Kollision', () => {
    const { r, col } = run('zwei-duesen-h2d.gcode', 'h2d');
    expect(r.nozzleCount).toBe(2);
    expect(col.events.filter((e) => e.kind === 'collision')).toHaveLength(0);
  });
  it('Giga: OrcaSlicer-Format erkannt, keine Kollision', () => {
    const { r, plan, col } = run('schale-giga.gcode', 'giga');
    expect(detectProfile(r.config['printer_model'] ?? '')?.id).toBe('giga');
    expect(r.layers.length).toBe(100);
    expect(r.layers[0].z).toBeCloseTo(0.3);
    expect(r.layers[99].z).toBeCloseTo(30);
    expect(r.header.slicerVersion).toContain('OrcaSlicer');
    expect(r.header.totalTime).toBe(3600);
    expect(r.unknown['SET_VELOCITY_LIMIT']).toBeUndefined();
    expect(r.unknown['EXCLUDE_OBJECT_START']).toBeUndefined();
    // Beschleunigung aus SET_VELOCITY_LIMIT, Breite aus ;WIDTH:
    const i = r.printStartMove + 5;
    expect(r.moves.accel[i]).toBe(4000);
    expect(r.moves.width[i]).toBeCloseTo(0.65);
    expect(plan.totalTime).toBeGreaterThan(0);
    expect(col.events.filter((e) => e.kind === 'collision')).toHaveLength(0);
  });
});
