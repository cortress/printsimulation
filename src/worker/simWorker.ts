/// <reference lib="webworker" />
import { parseGcode } from '../gcode/parser';
import { A_FILAMENT_CHANGE, A_NOZZLE_CHANGE, F_EXTRUDE, F_TRAVEL, type ParseResult } from '../gcode/types';
import { isZip, listPlates, readPlate, type FilamentInfo } from '../loader/threemf';
import { detectProfile, profileById } from '../profiles';
import { runCollisionCheck } from '../sim/collision';
import { headModelFor, type HeadModel } from '../sim/headModel';
import { limitsFromConfig, planMoves, type Plan } from '../sim/planner';
import type { FromWorker, SimData, ToWorker } from './protocol';

declare const self: DedicatedWorkerGlobalScope;

let zipBytes: Uint8Array | null = null;
let fileName = '';
let text = '';
let lineStarts: Uint32Array | null = null;
let last: { parsed: ParseResult; plan: Plan; profileId: string } | null = null;

const post = (msg: FromWorker, transfer: Transferable[] = []) => self.postMessage(msg, transfer);
const progress = (stage: string, fraction: number) => post({ type: 'progress', stage, fraction });

function buildLineIndex() {
  const starts: number[] = [0];
  let p = text.indexOf('\n');
  while (p >= 0) {
    starts.push(p + 1);
    p = text.indexOf('\n', p + 1);
  }
  lineStarts = Uint32Array.from(starts);
}

function simulate(gcodeBytes: Uint8Array, filaments: FilamentInfo[], modelId?: string) {
  const timings: Record<string, number> = {};
  let t = performance.now();
  progress('Datei lesen', 0);
  text = new TextDecoder().decode(gcodeBytes);
  lineStarts = null;
  timings.decode = performance.now() - t;

  t = performance.now();
  const parsed = parseGcode(text, { onProgress: (f) => progress('G-Code lesen', f) });
  timings.parse = performance.now() - t;

  const profile =
    detectProfile(parsed.config['printer_model'] ?? '') ?? (modelId ? detectProfile(modelId) : undefined) ?? profileById('x1c')!;

  t = performance.now();
  progress('Bewegungen planen', 0);
  const prepare =
    parsed.header.totalTime && parsed.header.modelTime ? parsed.header.totalTime - parsed.header.modelTime : undefined;
  const plan = planMoves(parsed.moves, limitsFromConfig(parsed.config), {
    prepareSeconds: prepare,
    printStartMove: parsed.printStartMove,
  });
  timings.plan = performance.now() - t;

  t = performance.now();
  const head = headModelFor(profile, parsed.config);
  const collisions = runCollisionCheck(parsed.moves, plan, head, profile, {
    printStartMove: parsed.printStartMove,
    onProgress: (f) => progress('Kollisionen prüfen', f),
  });
  timings.collision = performance.now() - t;

  t = performance.now();
  progress('3D-Daten aufbereiten', 0);
  const m = parsed.moves;
  const n = m.count;
  let extCount = 0,
    travelCount = 0;
  for (let i = 0; i < n; i++) {
    if (m.flags[i] & F_EXTRUDE) extCount++;
    else if (m.flags[i] & F_TRAVEL) travelCount++;
  }
  const extMove = new Uint32Array(extCount);
  const extPrefix = new Uint32Array(n + 1);
  const instStart = new Float32Array(extCount * 3);
  const instEnd = new Float32Array(extCount * 3);
  const instSize = new Float32Array(extCount * 2);
  const instLayer = new Float32Array(extCount);
  const travelPos = new Float32Array(travelCount * 6);
  const travelPrefix = new Uint32Array(n + 1);
  const filamentFactor = Math.PI * (1.75 / 2) ** 2;
  const nf = Math.max(1, filaments.length, (parsed.config['filament_colour'] ?? '').split(';').length);
  const filamentPerFilament = new Array(nf).fill(0);
  let k = 0,
    tk = 0,
    extrudeLength = 0,
    travelLength = 0,
    nozzleChanges = 0,
    filamentChanges = 0;
  const p = m.pos;
  for (let i = 0; i < n; i++) {
    extPrefix[i] = k;
    travelPrefix[i] = tk;
    const f = m.flags[i];
    const o = i * 3;
    if (f & F_EXTRUDE) {
      extMove[k] = i;
      instStart[k * 3] = p[o];
      instStart[k * 3 + 1] = p[o + 1];
      instStart[k * 3 + 2] = p[o + 2];
      instEnd[k * 3] = p[o + 3];
      instEnd[k * 3 + 1] = p[o + 4];
      instEnd[k * 3 + 2] = p[o + 5];
      const L = plan.len[i];
      let w = m.width[i];
      const h = Math.max(0.05, m.height[i]);
      // Breite aus Extrusionsmenge, falls kein LINE_WIDTH-Kommentar vorhanden war
      if (!(w > 0) && L > 0) w = (m.e[i] * filamentFactor) / (L * h);
      instSize[k * 2] = Math.min(Math.max(w, 0.15), 3);
      instSize[k * 2 + 1] = h;
      instLayer[k] = m.layer[i];
      extrudeLength += L;
      if (m.filament[i] < nf) filamentPerFilament[m.filament[i]] += m.e[i];
      k++;
    } else if (f & F_TRAVEL) {
      travelPos.set(p.subarray(o, o + 6), tk * 6);
      travelLength += plan.len[i];
      tk++;
    }
    if (m.action[i] === A_NOZZLE_CHANGE) nozzleChanges++;
    if (m.action[i] === A_FILAMENT_CHANGE) filamentChanges++;
  }
  extPrefix[n] = k;
  travelPrefix[n] = tk;
  timings.buffers = performance.now() - t;

  last = { parsed, plan, profileId: profile.id };

  if (!filaments.length) {
    const colors = (parsed.config['filament_colour'] ?? '#888888').split(';');
    const types = (parsed.config['filament_type'] ?? '').split(';');
    colors.forEach((c, i) => filaments.push({ id: i + 1, color: c.trim() || '#888888', type: types[i] ?? '?' }));
  }

  const data: SimData = {
    name: fileName,
    profileId: profile.id,
    printerModel: parsed.config['printer_model'] ?? profile.name,
    header: parsed.header,
    config: parsed.config,
    layers: parsed.layers,
    printStartMove: parsed.printStartMove,
    moves: m,
    plan,
    collisions,
    head,
    filaments,
    unknown: parsed.unknown,
    lineCount: parsed.lineCount,
    extMove,
    extPrefix,
    instStart,
    instEnd,
    instSize,
    instLayer,
    travelPos,
    travelPrefix,
    timings,
    stats: { extrudeLength, travelLength, filamentPerFilament, nozzleChanges, filamentChanges },
  };
  // Bewegungsdaten werden kopiert statt übertragen, damit eine erneute Kollisionsprüfung möglich bleibt
  const transfer: Transferable[] = [
    extMove.buffer,
    extPrefix.buffer,
    instStart.buffer,
    instEnd.buffer,
    instSize.buffer,
    instLayer.buffer,
    travelPos.buffer,
    travelPrefix.buffer,
    collisions.moveSeverity.buffer,
  ];
  post({ type: 'result', data }, transfer);
}

function openPlate(plate: number) {
  if (!zipBytes) return;
  progress('Platte entpacken', 0);
  const pd = readPlate(zipBytes, plate);
  simulate(pd.gcode, pd.filaments, pd.printerModelId);
}

self.onmessage = (ev: MessageEvent<ToWorker>) => {
  const msg = ev.data;
  try {
    if (msg.type === 'open') {
      fileName = msg.name;
      const bytes = new Uint8Array(msg.buffer);
      if (isZip(bytes)) {
        zipBytes = bytes;
        progress('3MF öffnen', 0);
        const plates = listPlates(bytes);
        const sliced = plates.filter((p) => p.sliced);
        if (!sliced.length) throw new Error('Die 3MF-Datei enthält keinen G-Code. Bitte als „.gcode.3mf“ exportieren.');
        if (sliced.length === 1) openPlate(sliced[0].index);
        else post({ type: 'plates', plates });
      } else {
        zipBytes = null;
        simulate(bytes, []);
      }
    } else if (msg.type === 'plate') openPlate(msg.plate);
    else if (msg.type === 'lines') {
      if (!lineStarts) buildLineIndex();
      const ls = lineStarts!;
      const from = Math.max(1, msg.from);
      const to = Math.min(ls.length, msg.to);
      const lines: string[] = [];
      for (let l = from; l <= to; l++) {
        const s = ls[l - 1];
        const e = l < ls.length ? ls[l] - 1 : text.length;
        lines.push(text.slice(s, e).replace(/\r$/, ''));
      }
      post({ type: 'lines', id: msg.id, from, lines });
    } else if (msg.type === 'recheck') {
      if (!last) return;
      const profile = profileById(msg.profileId ?? last.profileId)!;
      const head: HeadModel = msg.head;
      const collisions = runCollisionCheck(last.parsed.moves, last.plan, head, profile, {
        printStartMove: last.parsed.printStartMove,
        onProgress: (f) => progress('Kollisionen prüfen', f),
      });
      post({ type: 'collisions', collisions, head }, [collisions.moveSeverity.buffer]);
    }
  } catch (e) {
    post({ type: 'error', message: e instanceof Error ? e.message : String(e) });
  }
};
