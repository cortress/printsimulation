// Leistungs- und Zeittest mit vollständigen lokalen Dateien.
// Läuft nur mit BENCH_DIR=<Ordner mit entpackten plate_1.gcode-Dateien>, sonst übersprungen.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, it } from 'vitest';
import { parseGcode } from './gcode/parser';
import { limitsFromConfig, planMoves } from './sim/planner';
import { runCollisionCheck } from './sim/collision';
import { headModelFor } from './sim/headModel';
import { detectProfile } from './profiles';

const dir = process.env.BENCH_DIR;
const files = dir && existsSync(dir) ? readdirSync(dir).filter((f) => f.endsWith('.gcode')) : [];

describe.skipIf(!files.length)('Leistungstest mit vollen Dateien', () => {
  for (const f of files) {
    it(f, () => {
      const text = readFileSync(join(dir!, f), 'utf8');
      const t0 = performance.now();
      const r = parseGcode(text);
      const t1 = performance.now();
      const prepare = r.header.totalTime && r.header.modelTime ? r.header.totalTime - r.header.modelTime : 0;
      const plan = planMoves(r.moves, limitsFromConfig(r.config), { prepareSeconds: prepare, printStartMove: r.printStartMove });
      const t2 = performance.now();
      const profile = detectProfile(r.config['printer_model'] ?? '')!;
      const col = runCollisionCheck(r.moves, plan, headModelFor(profile, r.config), profile, { printStartMove: r.printStartMove });
      const t3 = performance.now();
      const model = plan.totalTime - plan.startTime;
      const err = r.header.modelTime ? ((model - r.header.modelTime) / r.header.modelTime) * 100 : NaN;
      process.stdout.write(
        `${f}: ${r.lineCount} Zeilen, ${r.moves.count} Bewegungen | Parser ${(t1 - t0).toFixed(0)} ms, Planer ${(t2 - t1).toFixed(0)} ms, Kollision ${(t3 - t2).toFixed(0)} ms | ` +
          `Druckzeit ${(model / 3600).toFixed(2)} h vs Bambu ${((r.header.modelTime ?? 0) / 3600).toFixed(2)} h (${err.toFixed(1)} %) | Ereignisse ${col.events.length}, geprüft ${col.checkedMoves}\n`,
      );
      for (const e of col.events.slice(0, 8)) process.stdout.write(`   ${e.kind} ${e.part} Zeile ${e.line} Tiefe ${e.depth.toFixed(2)} x${e.count}\n`);
    }, 120_000);
  }
});
