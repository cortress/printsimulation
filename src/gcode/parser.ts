import {
  A_BED,
  A_CHAMBER,
  A_DWELL,
  A_FILAMENT_CHANGE,
  A_HOTEND,
  A_NOZZLE_CHANGE,
  A_PREPARE,
  F_ACTION,
  F_EONLY,
  F_EXTRUDE,
  F_RETRACT,
  F_START,
  F_TRAVEL,
  featureId,
  type LayerInfo,
  type ParsedMoves,
  type ParseResult,
} from './types';

/** Wachsender Speicher für Bewegungen, damit große Dateien ohne Objekt-Overhead passen */
class MoveBuffer {
  cap: number;
  count = 0;
  pos: Float32Array;
  e: Float32Array;
  feed: Float32Array;
  accel: Float32Array;
  flags: Uint8Array;
  feature: Uint8Array;
  nozzle: Uint8Array;
  filament: Uint8Array;
  layer: Uint32Array;
  line: Uint32Array;
  width: Float32Array;
  height: Float32Array;
  action: Uint8Array;
  actionTime: Float32Array;

  constructor(cap: number) {
    this.cap = cap;
    this.pos = new Float32Array((cap + 1) * 3);
    this.e = new Float32Array(cap);
    this.feed = new Float32Array(cap);
    this.accel = new Float32Array(cap);
    this.flags = new Uint8Array(cap);
    this.feature = new Uint8Array(cap);
    this.nozzle = new Uint8Array(cap);
    this.filament = new Uint8Array(cap);
    this.layer = new Uint32Array(cap);
    this.line = new Uint32Array(cap);
    this.width = new Float32Array(cap);
    this.height = new Float32Array(cap);
    this.action = new Uint8Array(cap);
    this.actionTime = new Float32Array(cap);
  }

  private grow() {
    const cap = this.cap * 2;
    const g = <T extends Float32Array | Uint8Array | Uint32Array>(a: T, n: number): T => {
      const b = new (a.constructor as { new (n: number): T })(n);
      b.set(a);
      return b;
    };
    this.pos = g(this.pos, (cap + 1) * 3);
    this.e = g(this.e, cap);
    this.feed = g(this.feed, cap);
    this.accel = g(this.accel, cap);
    this.flags = g(this.flags, cap);
    this.feature = g(this.feature, cap);
    this.nozzle = g(this.nozzle, cap);
    this.filament = g(this.filament, cap);
    this.layer = g(this.layer, cap);
    this.line = g(this.line, cap);
    this.width = g(this.width, cap);
    this.height = g(this.height, cap);
    this.action = g(this.action, cap);
    this.actionTime = g(this.actionTime, cap);
    this.cap = cap;
  }

  /** Legt eine Bewegung an; der Endpunkt wird in pos[(i+1)*3] geschrieben */
  push(x: number, y: number, z: number): number {
    if (this.count >= this.cap) this.grow();
    const i = this.count++;
    const o = (i + 1) * 3;
    this.pos[o] = x;
    this.pos[o + 1] = y;
    this.pos[o + 2] = z;
    return i;
  }

  finish(): ParsedMoves {
    const n = this.count;
    return {
      count: n,
      pos: this.pos.slice(0, (n + 1) * 3),
      e: this.e.slice(0, n),
      feed: this.feed.slice(0, n),
      accel: this.accel.slice(0, n),
      flags: this.flags.slice(0, n),
      feature: this.feature.slice(0, n),
      nozzle: this.nozzle.slice(0, n),
      filament: this.filament.slice(0, n),
      layer: this.layer.slice(0, n),
      line: this.line.slice(0, n),
      width: this.width.slice(0, n),
      height: this.height.slice(0, n),
      action: this.action.slice(0, n),
      actionTime: this.actionTime.slice(0, n),
    };
  }
}

/** Liest „2h 38m 12s“ oder „1d 2h 3m 4s“ in Sekunden */
export function parseDuration(text: string): number | undefined {
  let total = 0;
  let found = false;
  const re = /(\d+(?:\.\d+)?)\s*([dhms])/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text))) {
    found = true;
    const v = Number(m[1]);
    total += m[2] === 'd' ? v * 86400 : m[2] === 'h' ? v * 3600 : m[2] === 'm' ? v * 60 : v;
  }
  return found ? total : undefined;
}

const NAN = Number.NaN;

/** Liest die Parameter einer G-Code-Zeile (Großbuchstabe + Zahl) in ein festes Array */
function readParams(code: string, start: number, out: Float64Array): void {
  out.fill(NAN);
  const n = code.length;
  let i = start;
  while (i < n) {
    const c = code.charCodeAt(i);
    if (c >= 65 && c <= 90) {
      // A–Z
      let j = i + 1;
      while (j < n && code.charCodeAt(j) === 32) j++;
      let k = j;
      while (k < n) {
        const d = code.charCodeAt(k);
        if ((d >= 48 && d <= 57) || d === 46 || d === 45 || d === 43 || d === 101) k++;
        else break;
      }
      out[c - 65] = k > j ? Number(code.slice(j, k)) : 0;
      i = k;
    } else i++;
  }
}

const P = (ch: string) => ch.charCodeAt(0) - 65;
const PX = P('X'),
  PY = P('Y'),
  PZ = P('Z'),
  PE = P('E'),
  PF = P('F'),
  PI = P('I'),
  PJ = P('J'),
  PS = P('S'),
  PT = P('T'),
  PP = P('P'),
  PR = P('R');

export interface ParseOptions {
  /** Wird regelmäßig mit dem Fortschritt 0..1 aufgerufen */
  onProgress?: (fraction: number) => void;
  /** Maximale Sehnenabweichung beim Zerlegen von Bögen (mm) */
  arcTolerance?: number;
}

/**
 * Zerlegt Bambu-Studio-G-Code in Bewegungen. Z darf sich innerhalb einer Schicht
 * beliebig ändern (Non-Planar); Schichten kommen nur aus `; CHANGE_LAYER`.
 * OrcaSlicer/ElegooSlicer schreiben für Nicht-Bambu-Drucker (z. B. Elegoo Giga, Klipper)
 * `;LAYER_CHANGE`, `;Z:`, `;HEIGHT:`, `;TYPE:` und `;WIDTH:`; die werden gleich behandelt.
 */
export function parseGcode(text: string, opts: ParseOptions = {}): ParseResult {
  const arcTol = opts.arcTolerance ?? 0.02;
  const buf = new MoveBuffer(Math.max(1024, Math.floor(text.length / 28)));
  const layers: LayerInfo[] = [];
  const config: Record<string, string> = {};
  const header: ParseResult['header'] = {};
  const unknown: Record<string, number> = {};
  const params = new Float64Array(26);

  // Maschinenzustand
  let x = 0,
    y = 0,
    z = 0;
  let absPos = true;
  let absE = false;
  let eAbs = 0;
  let feed = 50; // mm/s
  let speedFactor = 1;
  let accel = 10000;
  let feature = 0;
  let width = 0.45;
  let layerHeight = 0.2;
  let layer = 0;
  let filament = 0;
  let nozzle = 0;
  let inStart = true;
  let printStartMove = 0;
  let inConfig = false;
  let inHeader = false;
  const hotend = [25, 25];
  let bed = 25;
  let filamentMap: number[] = [];
  let heatRate = 2;
  let coolRate = 2;
  let switchTime = 5;
  let loadTime = 28;
  let unloadTime = 28;
  let configApplied = false;
  let lineNo = 0;

  const applyConfig = () => {
    configApplied = true;
    const num = (k: string, d: number) => {
      const v = config[k];
      if (v === undefined || v === '') return d;
      const n = Number(v.split(',')[0]);
      return Number.isFinite(n) ? n : d;
    };
    heatRate = num('hotend_heating_rate', 2);
    coolRate = num('hotend_cooling_rate', 2);
    switchTime = num('machine_switch_extruder_time', 5);
    loadTime = num('machine_load_filament_time', 28);
    unloadTime = num('machine_unload_filament_time', 28);
    const fm = config['filament_map'];
    if (fm) filamentMap = fm.split(/[,; ]+/).filter(Boolean).map(Number);
  };

  const pushAction = (action: number, seconds: number) => {
    const i = buf.push(x, y, z);
    buf.flags[i] = F_ACTION | (inStart ? F_START : 0);
    buf.action[i] = action;
    buf.actionTime[i] = Math.max(0, seconds);
    fillCommon(i);
  };

  const fillCommon = (i: number) => {
    buf.feed[i] = feed * speedFactor;
    buf.accel[i] = accel;
    buf.feature[i] = feature;
    buf.nozzle[i] = nozzle;
    buf.filament[i] = filament;
    buf.layer[i] = layer;
    buf.line[i] = lineNo;
    buf.width[i] = width;
    buf.height[i] = layerHeight;
  };

  const pushMove = (nx: number, ny: number, nz: number, de: number) => {
    const dx = nx - x,
      dy = ny - y,
      dz = nz - z;
    const len2 = dx * dx + dy * dy + dz * dz;
    if (len2 < 1e-12 && Math.abs(de) < 1e-9) return;
    const i = buf.push(nx, ny, nz);
    let flags = inStart ? F_START : 0;
    if (len2 < 1e-12) flags |= F_EONLY | (de < 0 ? F_RETRACT : 0);
    else if (de > 1e-9) flags |= F_EXTRUDE;
    else flags |= F_TRAVEL | (de < -1e-9 ? F_RETRACT : 0);
    buf.flags[i] = flags;
    buf.e[i] = de;
    fillCommon(i);
    x = nx;
    y = ny;
    z = nz;
  };

  const doArc = (cw: boolean, tx: number, ty: number, tz: number, de: number, ci: number, cj: number, turns: number) => {
    const cx = x + ci,
      cy = y + cj;
    const r = Math.hypot(ci, cj);
    if (r < 1e-6) {
      pushMove(tx, ty, tz, de);
      return;
    }
    const a0 = Math.atan2(y - cy, x - cx);
    const a1 = Math.atan2(ty - cy, tx - cx);
    let sweep = a1 - a0;
    if (cw) {
      if (sweep >= -1e-9) sweep -= 2 * Math.PI;
    } else if (sweep <= 1e-9) sweep += 2 * Math.PI;
    const closed = Math.abs(tx - x) < 1e-6 && Math.abs(ty - y) < 1e-6;
    if (closed) sweep = (cw ? -2 : 2) * Math.PI;
    if (turns > 1) sweep += (cw ? -2 : 2) * Math.PI * (turns - 1);
    const maxStep = 2 * Math.acos(Math.max(-1, 1 - arcTol / r));
    const minStep = 0.3 / r;
    const step = Math.max(minStep, Math.min(maxStep, Math.PI / 8));
    const segs = Math.min(720, Math.max(1, Math.ceil(Math.abs(sweep) / step)));
    const sz = z;
    for (let s = 1; s <= segs; s++) {
      const f = s / segs;
      const a = a0 + sweep * f;
      const px = s === segs ? tx : cx + r * Math.cos(a);
      const py = s === segs ? ty : cy + r * Math.sin(a);
      pushMove(px, py, sz + (tz - sz) * f, de / segs);
    }
  };

  const n = text.length;
  let pos = 0;
  let nextProgress = 0;
  while (pos < n) {
    let end = text.indexOf('\n', pos);
    if (end < 0) end = n;
    lineNo++;
    let line = text.slice(pos, end);
    pos = end + 1;
    if (pos > nextProgress) {
      opts.onProgress?.(pos / n);
      nextProgress = pos + 2_000_000;
    }
    if (line.length && line.charCodeAt(line.length - 1) === 13) line = line.slice(0, -1);

    // Kommentar abtrennen und Marker auswerten
    const sc = line.indexOf(';');
    if (sc >= 0) {
      const comment = line.slice(sc + 1).trim();
      line = line.slice(0, sc);
      if (comment.length) {
        if (inConfig) {
          if (comment.startsWith('CONFIG_BLOCK_END')) {
            inConfig = false;
            applyConfig();
          } else {
            const eq = comment.indexOf(' = ');
            if (eq > 0) config[comment.slice(0, eq)] = comment.slice(eq + 3);
            else if (comment.endsWith(' =')) config[comment.slice(0, -2)] = '';
          }
          continue;
        }
        if (inHeader) {
          if (comment.startsWith('HEADER_BLOCK_END')) inHeader = false;
          else if (comment.startsWith('BambuStudio')) header.slicerVersion = 'Bambu Studio ' + comment.slice(12).trim();
          else if (comment.startsWith('generated by ')) header.slicerVersion = comment.slice(13).replace(/ on .*$/, '').trim();
          else if (comment.startsWith('model printing time')) {
            const parts = comment.split(';');
            header.modelTime = parseDuration(parts[0].split(':')[1] ?? '');
            const tot = comment.match(/total estimated time:([^;]+)/);
            if (tot) header.totalTime = parseDuration(tot[1]);
          } else if (comment.startsWith('total estimated time')) {
            header.totalTime = parseDuration(comment.split(':')[1] ?? '');
          } else if (comment.startsWith('total layer number')) header.totalLayers = Number(comment.split(':')[1]);
          continue;
        }
        const c0 = comment.charCodeAt(0);
        if (c0 === 70 && comment.startsWith('FEATURE:')) feature = featureId(comment.slice(8));
        else if (c0 === 76 && comment.startsWith('LINE_WIDTH:')) width = Number(comment.slice(11)) || width;
        else if (c0 === 76 && comment.startsWith('LAYER_HEIGHT:')) layerHeight = Number(comment.slice(13)) || layerHeight;
        else if (
          (c0 === 67 && comment.startsWith('CHANGE_LAYER')) ||
          (c0 === 76 && comment === 'LAYER_CHANGE')
        ) {
          if (inStart) {
            // Platzhalter für die Vorbereitungszeit der Firmware (Planer füllt die Dauer)
            pushAction(A_PREPARE, 0);
            inStart = false;
            printStartMove = buf.count;
          }
          layer++;
          layers.push({ z, firstMove: buf.count });
        } else if (c0 === 90 && comment.startsWith('Z_HEIGHT:')) {
          if (layers.length) layers[layers.length - 1].z = Number(comment.slice(9));
        } else if (c0 === 90 && comment.startsWith('Z:')) {
          // OrcaSlicer (Nicht-Bambu): direkt nach ;LAYER_CHANGE
          if (layers.length) layers[layers.length - 1].z = Number(comment.slice(2));
        } else if (c0 === 84 && comment.startsWith('TYPE:')) feature = featureId(comment.slice(5).trim());
        else if (c0 === 87 && comment.startsWith('WIDTH:')) width = Number(comment.slice(6)) || width;
        else if (c0 === 72 && comment.startsWith('HEIGHT:')) layerHeight = Number(comment.slice(7)) || layerHeight;
        else if (c0 === 101 && comment.startsWith('estimated printing time (normal mode)')) {
          // OrcaSlicer: „; estimated printing time (normal mode) = 1d 2h 3m 4s“
          const v = comment.split('=')[1];
          if (v && header.totalTime === undefined) header.totalTime = parseDuration(v);
        } else if (c0 === 72 && comment.startsWith('HEADER_BLOCK_START')) inHeader = true;
        else if (c0 === 67 && comment.startsWith('CONFIG_BLOCK_START')) inConfig = true;
      }
    }

    // Befehl
    let s = 0;
    while (s < line.length && line.charCodeAt(s) === 32) s++;
    if (s >= line.length) continue;
    let e2 = s;
    while (e2 < line.length && line.charCodeAt(e2) !== 32) e2++;
    const cmd = line.slice(s, e2);
    const c = cmd.charCodeAt(0);

    if (c === 71) {
      // G
      if (cmd === 'G1' || cmd === 'G0') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PF])) feed = params[PF] / 60;
        const nx = Number.isNaN(params[PX]) ? x : absPos ? params[PX] : x + params[PX];
        const ny = Number.isNaN(params[PY]) ? y : absPos ? params[PY] : y + params[PY];
        const nz = Number.isNaN(params[PZ]) ? z : absPos ? params[PZ] : z + params[PZ];
        let de = 0;
        if (!Number.isNaN(params[PE])) {
          if (absE) {
            de = params[PE] - eAbs;
            eAbs = params[PE];
          } else de = params[PE];
        }
        pushMove(nx, ny, nz, de);
      } else if (cmd === 'G2' || cmd === 'G3') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PF])) feed = params[PF] / 60;
        const nx = Number.isNaN(params[PX]) ? x : absPos ? params[PX] : x + params[PX];
        const ny = Number.isNaN(params[PY]) ? y : absPos ? params[PY] : y + params[PY];
        const nz = Number.isNaN(params[PZ]) ? z : absPos ? params[PZ] : z + params[PZ];
        let de = 0;
        if (!Number.isNaN(params[PE])) {
          if (absE) {
            de = params[PE] - eAbs;
            eAbs = params[PE];
          } else de = params[PE];
        }
        let ci = params[PI],
          cj = params[PJ];
        if (Number.isNaN(ci) && Number.isNaN(cj) && !Number.isNaN(params[PR])) {
          // R-Form: Mittelpunkt aus Radius berechnen
          const r = params[PR];
          const dx = nx - x,
            dy = ny - y;
          const d = Math.hypot(dx, dy);
          const h = Math.sqrt(Math.max(0, r * r - (d * d) / 4));
          const sign = (cmd === 'G2') === r > 0 ? -1 : 1;
          ci = dx / 2 + (sign * -dy * h) / Math.max(d, 1e-9);
          cj = dy / 2 + (sign * dx * h) / Math.max(d, 1e-9);
        }
        const turns = Number.isNaN(params[PP]) ? 1 : Math.max(1, Math.round(params[PP]));
        doArc(cmd === 'G2', nx, ny, nz, de, Number.isNaN(ci) ? 0 : ci, Number.isNaN(cj) ? 0 : cj, turns);
      } else if (cmd === 'G90') absPos = true;
      else if (cmd === 'G91') absPos = false;
      else if (cmd === 'G92') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PE])) eAbs = params[PE];
        if (!Number.isNaN(params[PX])) x = params[PX];
        if (!Number.isNaN(params[PY])) y = params[PY];
        if (!Number.isNaN(params[PZ])) z = params[PZ];
      } else if (cmd === 'G4') {
        readParams(line, e2, params);
        const sec = !Number.isNaN(params[PS]) ? params[PS] : !Number.isNaN(params[PP]) ? params[PP] / 1000 : 0;
        if (sec > 0) pushAction(A_DWELL, sec);
      } else if (cmd === 'G28') {
        // Referenzfahrt: Position danach unbekannt, Bambu fährt zur Mitte
        readParams(line, e2, params);
        if (Number.isNaN(params[PX]) && Number.isNaN(params[PY])) {
          x = 128;
          y = 128;
        }
      } else if (cmd === 'G17' || cmd === 'G21') {
        // Ebene / Einheiten: nichts zu tun
      } else unknown[cmd] = (unknown[cmd] ?? 0) + 1;
    } else if (c === 77) {
      // M
      if (cmd === 'M82') absE = true;
      else if (cmd === 'M83') absE = false;
      else if (cmd === 'M204') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PS])) accel = params[PS];
      } else if (cmd === 'M220') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PS])) speedFactor = params[PS] / 100;
      } else if (cmd === 'M104' || cmd === 'M109') {
        readParams(line, e2, params);
        const t = Number.isNaN(params[PT]) ? nozzle : Math.min(1, params[PT]);
        if (!Number.isNaN(params[PS])) {
          const target = params[PS];
          if (cmd === 'M109') {
            const diff = target - hotend[t];
            const sec = diff > 0 ? diff / heatRate : -diff / coolRate;
            if (sec > 0.5) pushAction(A_HOTEND, Math.min(sec, 600));
          }
          hotend[t] = target;
        }
      } else if (cmd === 'M140' || cmd === 'M190') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PS])) {
          const target = params[PS];
          if (cmd === 'M190' && target > bed) pushAction(A_BED, Math.min((target - bed) / 1.0, 900));
          bed = target;
        }
      } else if (cmd === 'M191') {
        readParams(line, e2, params);
        if (!Number.isNaN(params[PS]) && params[PS] > 0) pushAction(A_CHAMBER, 0);
      } else if (
        cmd !== 'M73' &&
        cmd !== 'M400' &&
        cmd !== 'M106' &&
        cmd !== 'M107' &&
        cmd !== 'M1002' &&
        cmd !== 'M622' &&
        cmd !== 'M623' &&
        cmd !== 'M624' &&
        cmd !== 'M625' &&
        cmd !== 'M991'
      )
        unknown[cmd] = (unknown[cmd] ?? 0) + 1;
    } else if (c === 84) {
      // T – Werkzeug-/Filamentwahl. Bambu nutzt T255, T1000 usw. für Sonderfunktionen.
      let k = 1;
      while (k < cmd.length && cmd.charCodeAt(k) >= 48 && cmd.charCodeAt(k) <= 57) k++;
      const t = Number(cmd.slice(1, k));
      if (Number.isFinite(t) && t < 64) {
        if (!configApplied) applyConfig();
        const newNozzle = filamentMap.length > t ? Math.max(0, (filamentMap[t] || 1) - 1) : nozzle;
        const nozzleChange = newNozzle !== nozzle;
        const filamentChange = t !== filament;
        if (nozzleChange) {
          nozzle = newNozzle;
          pushAction(A_NOZZLE_CHANGE, switchTime);
        } else if (filamentChange && !inStart) pushAction(A_FILAMENT_CHANGE, loadTime + unloadTime);
        filament = t;
      } else unknown[cmd] = (unknown[cmd] ?? 0) + 1;
    } else if (cmd === 'SET_VELOCITY_LIMIT') {
      // Klipper (Elegoo Giga): Beschleunigung statt M204
      const m = /\bACCEL=([\d.]+)/i.exec(line);
      if (m) accel = Number(m[1]);
    } else if (cmd.startsWith('EXCLUDE_OBJECT')) {
      // Klipper-Objektmarker: für die Bewegung ohne Bedeutung
    } else if (cmd === 'SYNC') {
      // Bambu-Synchronisation nach Düsenwechsel
    } else unknown[cmd] = (unknown[cmd] ?? 0) + 1;
  }
  opts.onProgress?.(1);

  const nozzleCount = (config['nozzle_diameter'] ?? '0.4').split(',').length;
  return {
    moves: buf.finish(),
    layers,
    printStartMove: inStart ? 0 : printStartMove,
    config,
    header,
    unknown,
    lineCount: lineNo,
    nozzleCount,
  };
}

