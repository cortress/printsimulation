// Erzeugt kurze Test-Ausschnitte aus vollständigen Bambu-G-Code-Dateien.
// Aufruf: node scripts/make-fixtures.mjs <plate_1.gcode> <ziel.gcode>
// Übernommen werden: Header-Block, Config-Block, die ersten Layer (begrenzt)
// und der erste Düsenwechsel. Die Originaldateien bleiben lokal.
import { createReadStream, writeFileSync } from 'node:fs';
import { createInterface } from 'node:readline';

const [, , src, dest] = process.argv;
if (!src || !dest) {
  console.error('Aufruf: node scripts/make-fixtures.mjs <quelle.gcode> <ziel.gcode>');
  process.exit(1);
}

const MAX_LINES_PER_LAYER = 750;
const MAX_CHANGE_LINES = 400;
const out = [];
let inHeader = false;
let inConfig = false;
let layer = 0;
let layerLines = 0;
let changeTaken = false;
let changeLines = -1;

const rl = createInterface({ input: createReadStream(src), crlfDelay: Infinity });
for await (const line of rl) {
  if (line.startsWith('; HEADER_BLOCK_START')) inHeader = true;
  if (line.startsWith('; CONFIG_BLOCK_START')) inConfig = true;
  if (inHeader || inConfig) {
    // Rechtstext im Header weglassen, sonst alles übernehmen
    if (!line.startsWith('; Certain features') && !line.startsWith('; Legal and')) out.push(line);
    if (line.startsWith('; HEADER_BLOCK_END')) inHeader = false;
    if (line.startsWith('; CONFIG_BLOCK_END')) inConfig = false;
    continue;
  }
  if (line.startsWith('; CHANGE_LAYER')) {
    layer += 1;
    layerLines = 0;
    if (layer <= 2) out.push(`; --- Ausschnitt Layer ${layer} ---`);
  }
  if (layer >= 1 && layer <= 2 && layerLines < MAX_LINES_PER_LAYER) {
    out.push(line);
    layerLines += 1;
    continue;
  }
  // Düsen-/Filamentwechsel: mit Prime Tower (H2D) beginnt er mit „CP TOOLCHANGE START“,
  // ohne Prime Tower (X2D) mit dem Kommentar „filament end gcode“.
  const changeStart =
    line.startsWith('; CP TOOLCHANGE START') || line.trim() === '; filament end gcode';
  if (!changeTaken && changeLines < 0 && changeStart) {
    out.push('; --- Ausschnitt erster Düsenwechsel ---');
    changeLines = 0;
  }
  if (changeLines >= 0 && !changeTaken) {
    out.push(line);
    changeLines += 1;
    if (line.startsWith('M621 S') || changeLines >= MAX_CHANGE_LINES) changeTaken = true;
  }
}
writeFileSync(dest, out.join('\n') + '\n');
console.log(`${dest}: ${out.length} Zeilen`);
