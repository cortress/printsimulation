import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { detectProfile } from '../profiles';
import { parseArea, parseConfigBlock, parseHeader, parseNozzleAreas } from './config';

const fixture = (path: string) => readFileSync(new URL(`../../test/fixtures/${path}`, import.meta.url), 'utf8');

const cases = [
  { file: 'a1/objektivhalter-excerpt.gcode', id: 'a1', layers: 75, nozzles: 1 },
  { file: 'x1c/pck2-excerpt.gcode', id: 'x1c', layers: 841, nozzles: 1 },
  { file: 'h2d/schutzkappe-excerpt.gcode', id: 'h2d', layers: 57, nozzles: 2 },
  { file: 'x2d/dichtung-excerpt.gcode', id: 'x2d', layers: 326, nozzles: 2 },
] as const;

describe('Config-Block aus echten Bambu-Dateien', () => {
  for (const c of cases) {
    it(`erkennt ${c.id} und stimmt mit dem Profil überein`, () => {
      const gcode = fixture(c.file);
      const config = parseConfigBlock(gcode);
      const profile = detectProfile(config.get('printer_model') ?? '');
      expect(profile?.id).toBe(c.id);
      if (!profile) return;

      const area = parseArea(config.get('printable_area') ?? '');
      expect(area).toEqual([0, 0, profile.buildVolume.x, profile.buildVolume.y]);
      expect(Number(config.get('printable_height'))).toBe(profile.buildVolume.z);

      // Einzeldüsen-Drucker haben keinen oder einen leeren Eintrag
      const perNozzle = config.get('extruder_printable_area')?.trim();
      const nozzleAreas = perNozzle ? parseNozzleAreas(perNozzle) : [area];
      expect(nozzleAreas).toHaveLength(c.nozzles);
      expect(nozzleAreas).toEqual(profile.nozzles.map((n) => n.area));

      expect(parseHeader(gcode).totalLayers).toBe(c.layers);
    });
  }
});

describe('parseArea', () => {
  it('liest Polygon-Schreibweise', () => {
    expect(parseArea('25x0,350x0,350x320,25x320')).toEqual([25, 0, 350, 320]);
  });
});

describe('slice_info.config', () => {
  it('enthält die Modell-ID passend zum Profil', () => {
    for (const c of cases) {
      const xml = fixture(`${c.id}/slice_info.config`);
      const id = /key="printer_model_id" value="([^"]+)"/.exec(xml)?.[1] ?? '';
      expect(detectProfile(id)?.id).toBe(c.id);
    }
  });
});
