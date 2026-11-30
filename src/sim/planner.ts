import { A_PREPARE, F_ACTION, F_EONLY, F_EXTRUDE, type ParsedMoves } from '../gcode/types';

export interface MachineLimits {
  maxSpeedXY: number;
  maxSpeedZ: number;
  maxSpeedE: number;
  maxAccelXY: number;
  maxAccelZ: number;
  maxAccelE: number;
  maxAccelExtruding: number;
  maxAccelTravel: number;
  /** Ecken-Geschwindigkeit (Jerk / Square Corner Velocity) in mm/s */
  cornerVelocity: number;
}

export interface Plan {
  /** Startzeit jeder Bewegung, Länge count+1 (letzter Wert = Gesamtzeit) */
  t: Float64Array;
  vEntry: Float32Array;
  vCruise: Float32Array;
  vExit: Float32Array;
  /** wirksame Beschleunigung je Bewegung */
  acc: Float32Array;
  /** Länge im Raum (mm), bei reinen E-Bewegungen die E-Länge */
  len: Float32Array;
  totalTime: number;
  /** Zeit der Start-Sequenz (vor dem ersten Layer) */
  startTime: number;
}

export function limitsFromConfig(config: Record<string, string>): MachineLimits {
  const first = (k: string, d: number) => {
    const v = config[k];
    if (!v) return d;
    const n = Number(v.split(/[,;]/)[0]);
    return Number.isFinite(n) && n > 0 ? n : d;
  };
  return {
    maxSpeedXY: Math.min(first('machine_max_speed_x', 500), first('machine_max_speed_y', 500)),
    maxSpeedZ: first('machine_max_speed_z', 20),
    maxSpeedE: first('machine_max_speed_e', 30),
    maxAccelXY: Math.min(first('machine_max_acceleration_x', 20000), first('machine_max_acceleration_y', 20000)),
    maxAccelZ: first('machine_max_acceleration_z', 500),
    maxAccelE: first('machine_max_acceleration_e', 5000),
    maxAccelExtruding: first('machine_max_acceleration_extruding', 20000),
    maxAccelTravel: first('machine_max_acceleration_travel', 9000),
    cornerVelocity: first('machine_max_jerk_x', 9),
  };
}

/**
 * Bewegungsplaner ähnlich Marlin/Klipper: Trapez-Profil, Ecken-Geschwindigkeit über
 * Junction Deviation, Vorwärts-/Rückwärtsdurchlauf über alle Bewegungen.
 */
export function planMoves(
  m: ParsedMoves,
  lim: MachineLimits,
  opts: { prepareSeconds?: number; printStartMove?: number } = {},
): Plan {
  const n = m.count;
  const len = new Float32Array(n);
  const vMax = new Float32Array(n);
  const acc = new Float32Array(n);
  const vEntry = new Float32Array(n);
  const vExit = new Float32Array(n);
  const vCruise = new Float32Array(n);
  const ux = new Float32Array(n),
    uy = new Float32Array(n),
    uz = new Float32Array(n);
  const p = m.pos;

  for (let i = 0; i < n; i++) {
    const f = m.flags[i];
    if (f & F_ACTION) continue;
    const o = i * 3;
    const dx = p[o + 3] - p[o],
      dy = p[o + 4] - p[o + 1],
      dz = p[o + 5] - p[o + 2];
    let L = Math.sqrt(dx * dx + dy * dy + dz * dz);
    let v = Math.max(0.1, m.feed[i]);
    let a = Math.max(10, m.accel[i]);
    if (f & F_EONLY) {
      L = Math.abs(m.e[i]);
      v = Math.min(v, lim.maxSpeedE);
      a = Math.min(a, lim.maxAccelE);
    } else {
      const inv = 1 / L;
      ux[i] = dx * inv;
      uy[i] = dy * inv;
      uz[i] = dz * inv;
      // Achsgrenzen: Geschwindigkeit so begrenzen, dass keine Achse ihr Limit überschreitet
      const axy = Math.hypot(dx, dy) * inv;
      const az = Math.abs(dz) * inv;
      if (axy > 1e-6) v = Math.min(v, lim.maxSpeedXY / axy);
      if (az > 1e-6) {
        v = Math.min(v, lim.maxSpeedZ / az);
        a = Math.min(a, lim.maxAccelZ / az);
      }
      a = Math.min(a, lim.maxAccelXY, f & F_EXTRUDE ? lim.maxAccelExtruding : lim.maxAccelTravel);
    }
    len[i] = L;
    vMax[i] = v;
    acc[i] = a;
  }

  // Ecken: maximale Übergangsgeschwindigkeit zwischen i-1 und i
  const scv = lim.cornerVelocity;
  let prev = -1;
  for (let i = 0; i < n; i++) {
    if (len[i] <= 0 || m.flags[i] & (F_ACTION | F_EONLY)) {
      prev = -1;
      continue;
    }
    if (prev < 0) {
      vEntry[i] = 0;
    } else {
      const cos = -(ux[prev] * ux[i] + uy[prev] * uy[i] + uz[prev] * uz[i]);
      let vj: number;
      if (cos > 0.999999) vj = 0;
      else if (cos < -0.999999) vj = Math.min(vMax[prev], vMax[i]);
      else {
        const a = Math.min(acc[prev], acc[i]);
        const jd = (scv * scv * (Math.SQRT2 - 1)) / a;
        const sinHalf = Math.sqrt(0.5 * (1 - cos));
        vj = Math.sqrt((a * jd * sinHalf) / Math.max(1e-9, 1 - sinHalf));
        vj = Math.min(vj, vMax[prev], vMax[i]);
      }
      vEntry[i] = vj;
    }
    prev = i;
  }

  // Rückwärts: Ausgangsgeschwindigkeit = Eingang der nächsten, bremsbar über die Länge
  let nextEntry = 0;
  for (let i = n - 1; i >= 0; i--) {
    if (len[i] <= 0 || m.flags[i] & F_ACTION) {
      nextEntry = 0;
      continue;
    }
    if (m.flags[i] & F_EONLY) {
      vEntry[i] = 0;
      vExit[i] = 0;
      nextEntry = 0;
      continue;
    }
    vExit[i] = Math.min(nextEntry, vMax[i]);
    const maxEntry = Math.sqrt(vExit[i] * vExit[i] + 2 * acc[i] * len[i]);
    vEntry[i] = Math.min(vEntry[i], maxEntry);
    nextEntry = vEntry[i];
  }
  // Vorwärts: Eingang erreichbar aus der vorherigen
  for (let i = 0; i < n; i++) {
    if (len[i] <= 0 || m.flags[i] & (F_ACTION | F_EONLY)) continue;
    const maxExit = Math.sqrt(vEntry[i] * vEntry[i] + 2 * acc[i] * len[i]);
    vExit[i] = Math.min(vExit[i], maxExit);
    // nächste Bewegung darf nicht schneller starten als diese endet
    if (i + 1 < n) vEntry[i + 1] = Math.min(vEntry[i + 1], vExit[i]);
  }

  // Zeiten je Bewegung (Trapez oder Dreieck)
  const t = new Float64Array(n + 1);
  let now = 0;
  let startTime = 0;
  const printStart = opts.printStartMove ?? 0;
  for (let i = 0; i < n; i++) {
    if (i === printStart) startTime = now;
    t[i] = now;
    const f = m.flags[i];
    if (f & F_ACTION) {
      now += m.actionTime[i];
      continue;
    }
    const L = len[i];
    if (L <= 0) continue;
    const a = acc[i];
    const v0 = vEntry[i],
      v1 = vExit[i];
    let vc = vMax[i];
    const dAcc = (vc * vc - v0 * v0) / (2 * a);
    const dDec = (vc * vc - v1 * v1) / (2 * a);
    let time: number;
    if (dAcc + dDec <= L) {
      time = (vc - v0) / a + (vc - v1) / a + (L - dAcc - dDec) / vc;
    } else {
      // Spitzengeschwindigkeit wird nicht erreicht
      vc = Math.sqrt(Math.max(0, (2 * a * L + v0 * v0 + v1 * v1) / 2));
      vc = Math.max(vc, v0, v1);
      time = (vc - v0) / a + (vc - v1) / a;
      if (!(time > 0)) time = L / Math.max(vc, 0.1);
    }
    vCruise[i] = vc;
    now += time;
  }
  t[n] = now;
  if (printStart >= n) startTime = now;

  // Start-Sequenz an Bambus Vorbereitungszeit angleichen (Leveling, Heizen usw. macht die Firmware).
  // Der Parser legt dafür am Ende der Start-Sequenz eine leere Aktion A_PREPARE an.
  const k = printStart - 1;
  if (opts.prepareSeconds && opts.prepareSeconds > startTime && k >= 0 && m.action[k] === A_PREPARE) {
    const extra = opts.prepareSeconds - startTime;
    m.actionTime[k] += extra;
    for (let i = k + 1; i <= n; i++) t[i] += extra;
    startTime += extra;
    now += extra;
  }

  return { t, vEntry, vCruise, vExit, acc, len, totalTime: now, startTime };
}

/** Zurückgelegte Strecke innerhalb einer Bewegung nach `dt` Sekunden */
export function distanceAt(plan: Plan, i: number, dt: number): number {
  const L = plan.len[i];
  const dur = plan.t[i + 1] - plan.t[i];
  if (dur <= 0 || L <= 0) return L;
  if (dt >= dur) return L;
  if (dt <= 0) return 0;
  const a = plan.acc[i],
    v0 = plan.vEntry[i],
    vc = plan.vCruise[i],
    v1 = plan.vExit[i];
  const tAcc = Math.max(0, (vc - v0) / a);
  const tDec = Math.max(0, (vc - v1) / a);
  const tCruise = Math.max(0, dur - tAcc - tDec);
  if (dt < tAcc) return v0 * dt + 0.5 * a * dt * dt;
  const dA = v0 * tAcc + 0.5 * a * tAcc * tAcc;
  if (dt < tAcc + tCruise) return dA + vc * (dt - tAcc);
  const td = dt - tAcc - tCruise;
  return Math.min(L, dA + vc * tCruise + vc * td - 0.5 * a * td * td);
}

/** Index der Bewegung, die zur Zeit `time` läuft (binäre Suche) */
export function moveAtTime(t: Float64Array, time: number): number {
  let lo = 0,
    hi = t.length - 2;
  if (hi < 0) return 0;
  if (time <= t[0]) return 0;
  if (time >= t[hi + 1]) return hi;
  while (lo < hi) {
    const mid = (lo + hi + 1) >> 1;
    if (t[mid] <= time) lo = mid;
    else hi = mid - 1;
  }
  return lo;
}

/** Momentane Geschwindigkeit (mm/s) innerhalb einer Bewegung nach `dt` Sekunden */
export function speedAt(plan: Plan, i: number, dt: number): number {
  const dur = plan.t[i + 1] - plan.t[i];
  if (dur <= 0 || plan.len[i] <= 0) return 0;
  const a = plan.acc[i],
    v0 = plan.vEntry[i],
    vc = plan.vCruise[i],
    v1 = plan.vExit[i];
  const tAcc = Math.max(0, (vc - v0) / a);
  const tDec = Math.max(0, (vc - v1) / a);
  const tCruise = Math.max(0, dur - tAcc - tDec);
  if (dt < tAcc) return v0 + a * dt;
  if (dt < tAcc + tCruise) return vc;
  return Math.max(v1, vc - a * (dt - tAcc - tCruise));
}
