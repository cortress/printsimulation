import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { parseGcode } from '../gcode/parser';
import { profileById } from '../profiles';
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
});
