import './style.css';
import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { ACTIONS, F_ACTION, F_EXTRUDE, FEATURE_DE, FEATURES } from './gcode/types';
import { PROFILES, profileById } from './profiles';
import type { PrinterProfile } from './profiles/types';
import { BeadMesh, type BeadQuality } from './render/beads';
import { COLOR_MODES, computeColors, type ColorMode, type Legend } from './render/colors';
import { Machine } from './render/machine';
import type { SimEvent } from './sim/collision';
import { headModelFor, type HeadModel } from './sim/headModel';
import { distanceAt, moveAtTime, speedAt } from './sim/planner';
import type { FromWorker, SimData, ToWorker } from './worker/protocol';

const BASE = import.meta.env.BASE_URL;
const $ = <T extends HTMLElement = HTMLElement>(sel: string) => document.querySelector<T>(sel)!;

// ---------- Three.js-Grundgerüst ----------
const viewport = $('#viewport');
const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.toneMapping = THREE.ACESFilmicToneMapping;
viewport.appendChild(renderer.domElement);
const scene = new THREE.Scene();
const pmrem = new THREE.PMREMGenerator(renderer);
scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
const camera = new THREE.PerspectiveCamera(38, 1, 1, 20000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.dampingFactor = 0.12;
scene.add(new THREE.HemisphereLight(0xffffff, 0x3a3f47, 0.9));
const sun = new THREE.DirectionalLight(0xffffff, 1.4);
sun.position.set(300, 600, 400);
scene.add(sun);
// Hell/dunkel: Standard dunkel, Wahl wird gemerkt
const isLight = () => document.documentElement.dataset.theme === 'light';
const applyBg = () => {
  scene.background = new THREE.Color(isLight() ? 0xf6f6f6 : 0x121214);
  document.querySelector('meta[name="theme-color"]')?.setAttribute('content', isLight() ? '#ececec' : '#0b0b0c');
};
applyBg();
document.getElementById('theme')!.onclick = () => {
  const next = isLight() ? 'dark' : 'light';
  document.documentElement.dataset.theme = next;
  try {
    localStorage.setItem('theme', next);
  } catch {
    /* ohne Speicher einfach nicht merken */
  }
  applyBg();
  drawTimeline();
};

// ---------- Zustand ----------
let profile: PrinterProfile = profileById('x1c')!;
let machine: Machine | null = null;
let sim: SimData | null = null;
let beads: BeadMesh | null = null;
let travel: THREE.LineSegments | null = null;
let markers: THREE.InstancedMesh | null = null;
let volume: THREE.Group | null = null;
let cumE: Float32Array | null = null;
let filamentColors: string[] = [];
let colorMode: ColorMode = 'filament';
// Nur zeichnen, wenn sich etwas ändert: spart GPU und hält die Bedienung flüssig
let dirty = true;
for (const ev of ['input', 'change', 'click', 'keydown']) document.addEventListener(ev, () => (dirty = true), true);
let time = 0;
let playing = false;
let speed = 10;
let currentMove = 0;
let activeNozzle = 0;
let layerMin = 0;
let layerMax = 1e9;
let lastUi = 0;
let follow = false;
const nozzleWorld = new THREE.Vector3();

// Vorschau der nächsten Bahnen (dynamischer Puffer)
const PREVIEW = 600;
const previewGeo = new THREE.BufferGeometry();
previewGeo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(PREVIEW * 6), 3).setUsage(THREE.DynamicDrawUsage));
previewGeo.setAttribute('color', new THREE.BufferAttribute(new Float32Array(PREVIEW * 6), 3).setUsage(THREE.DynamicDrawUsage));
const preview = new THREE.LineSegments(
  previewGeo,
  new THREE.LineBasicMaterial({ vertexColors: true, transparent: true, opacity: 0.9, depthTest: true }),
);
preview.frustumCulled = false;

// ---------- Worker ----------
const worker = new Worker(new URL('./worker/simWorker.ts', import.meta.url), { type: 'module' });
const send = (msg: ToWorker, transfer: Transferable[] = []) => worker.postMessage(msg, transfer);
let lineReq = 0;
worker.onmessage = (ev: MessageEvent<FromWorker>) => {
  const msg = ev.data;
  if (msg.type === 'progress') showBusy(msg.stage, msg.fraction);
  else if (msg.type === 'plates') showPlates(msg.plates);
  else if (msg.type === 'result') onResult(msg.data);
  else if (msg.type === 'collisions') onCollisions(msg.collisions, msg.head);
  else if (msg.type === 'lines') {
    if (msg.id === lineReq) renderGcode(msg.from, msg.lines);
  } else if (msg.type === 'error') {
    hideBusy();
    setStatus(`Fehler: ${msg.message}`);
    alertBox(msg.message);
  }
};

function alertBox(text: string) {
  const ov = $('#overview');
  ov.innerHTML = `<p style="color:var(--crit)"><strong>Fehler:</strong> ${escapeHtml(text)}</p>`;
}

const escapeHtml = (s: string) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]!);

function setStatus(s: string) {
  $('#status').textContent = s;
}
function showBusy(stage: string, f: number) {
  $('#busy').hidden = false;
  $('#busy-stage').textContent = `${stage} … ${Math.round(f * 100)} %`;
  $('#busy-bar').style.width = `${Math.round(f * 100)}%`;
}
function hideBusy() {
  $('#busy').hidden = true;
}

function openBuffer(buffer: ArrayBuffer, name: string) {
  playing = false;
  updatePlayButton();
  $('#drop').hidden = true;
  setStatus(name);
  showBusy('Datei senden', 0);
  send({ type: 'open', buffer, name }, [buffer]);
}

function showPlates(plates: { index: number; sliced: boolean; thumbnail?: Uint8Array }[]) {
  hideBusy();
  const list = $('#plate-list');
  list.innerHTML = '';
  for (const p of plates) {
    const b = document.createElement('button');
    b.disabled = !p.sliced;
    const img = p.thumbnail ? `<img alt="" src="${URL.createObjectURL(new Blob([p.thumbnail.slice()], { type: 'image/png' }))}">` : '';
    b.innerHTML = `${img}<span>Platte ${p.index}${p.sliced ? '' : ' (nicht gesliced)'}</span>`;
    b.onclick = () => {
      $('#plates').hidden = true;
      send({ type: 'plate', plate: p.index });
    };
    list.appendChild(b);
  }
  $('#plates').hidden = false;
}

// ---------- Maschine und Szene ----------
function buildMachine(p: PrinterProfile, head: HeadModel) {
  if (machine) scene.remove(machine.root);
  machine = new Machine(p, head);
  scene.add(machine.root);
  machine.bedCarrier.add(preview);
  machine.enclosure.visible = $<HTMLInputElement>('#show-enclosure').checked;
  machine.envelope.visible = $<HTMLInputElement>('#show-envelope').checked;
  for (const g of [machine.frame, machine.gantry, machine.toolhead]) g.visible = $<HTMLInputElement>('#show-machine').checked;
  if (volume) volume.removeFromParent();
  volume = buildVolume(p);
  machine.bedCarrier.add(volume);
  if (beads) machine.bedCarrier.add(beads.mesh);
  if (travel) machine.bedCarrier.add(travel);
  if (markers) machine.bedCarrier.add(markers);
  machine.update(p.buildVolume.x / 2, p.buildVolume.y / 2, 20, 0);
}

/** Bauraum und Düsenbereiche als Linien (Druckkoordinaten) */
function buildVolume(p: PrinterProfile): THREE.Group {
  const g = new THREE.Group();
  const colors = [0x00ae42, 0x2f7df6];
  const addBox = (x0: number, y0: number, x1: number, y1: number, h: number, color: number, opacity: number) => {
    const geo = new THREE.EdgesGeometry(new THREE.BoxGeometry(x1 - x0, y1 - y0, h));
    const l = new THREE.LineSegments(geo, new THREE.LineBasicMaterial({ color, transparent: true, opacity }));
    l.position.set((x0 + x1) / 2, (y0 + y1) / 2, h / 2);
    g.add(l);
  };
  addBox(0, 0, p.buildVolume.x, p.buildVolume.y, p.buildVolume.z, 0x8a93a3, 0.35);
  if (p.nozzles.length > 1)
    p.nozzles.forEach((n, i) => {
      const [x0, y0, x1, y1] = n.area;
      const plane = new THREE.Mesh(
        new THREE.PlaneGeometry(x1 - x0, y1 - y0),
        new THREE.MeshBasicMaterial({ color: colors[i], transparent: true, opacity: 0.07, depthWrite: false }),
      );
      plane.position.set((x0 + x1) / 2, (y0 + y1) / 2, 0.05 + i * 0.02);
      g.add(plane);
    });
  for (const [x0, y0, x1, y1] of p.excludeAreas) {
    const m = new THREE.Mesh(
      new THREE.PlaneGeometry(x1 - x0, y1 - y0),
      new THREE.MeshBasicMaterial({ color: 0xd64545, transparent: true, opacity: 0.35, depthWrite: false }),
    );
    m.position.set((x0 + x1) / 2, (y0 + y1) / 2, 0.08);
    g.add(m);
  }
  return g;
}

// ---------- Ergebnis übernehmen ----------
/** Detailstufe: bis 600.000 Bahnen detailliert, darüber schnell (umschaltbar) */
function beadQuality(): BeadQuality {
  const v = $<HTMLSelectElement>('#bead-quality').value;
  if (v === 'high' || v === 'fast') return v;
  return (sim?.instLayer.length ?? 0) <= 600000 ? 'high' : 'fast';
}
function createBeads(keepState = false) {
  if (!sim) return;
  const d = sim;
  const old = beads;
  if (old && !keepState) {
    old.mesh.removeFromParent();
    old.dispose();
  }
  beads = new BeadMesh(d.instStart, d.instEnd, d.instSize, d.instLayer, beadQuality());
  if (old && keepState) {
    beads.setLayerRange(old.material.uniforms.uMinLayer.value, old.material.uniforms.uMaxLayer.value);
    beads.material.uniforms.uZClip.value = old.material.uniforms.uZClip.value;
    beads.mesh.parent?.remove(beads.mesh);
    old.mesh.parent?.add(beads.mesh);
    old.mesh.removeFromParent();
    beads.setColors(old.color.array as Uint8Array);
    beads.setProgress(old.material.uniforms.uCut.value, old.material.uniforms.uFrac.value);
    old.dispose();
  }
}

function onResult(d: SimData) {
  hideBusy();
  sim = d;
  profile = profileById(d.profileId) ?? profile;
  $<HTMLSelectElement>('#printer').value = profile.id;
  filamentColors = d.filaments.map((f) => f.color);

  createBeads();
  if (travel) {
    travel.geometry.dispose();
    travel = null;
  }
  const tg = new THREE.BufferGeometry();
  tg.setAttribute('position', new THREE.BufferAttribute(d.travelPos, 3));
  travel = new THREE.LineSegments(tg, new THREE.LineBasicMaterial({ color: 0x3fa9f5, transparent: true, opacity: 0.35 }));
  travel.frustumCulled = false;
  travel.visible = $<HTMLInputElement>('#show-travel').checked;

  // kumulierte Extrusion für die Anzeige
  cumE = new Float32Array(d.moves.count + 1);
  let acc = 0;
  for (let i = 0; i < d.moves.count; i++) {
    cumE[i] = acc;
    if (d.moves.e[i] > 0) acc += d.moves.e[i];
  }
  cumE[d.moves.count] = acc;

  buildMarkers();
  buildMachine(profile, d.head);
  applyColors();
  layerMin = 0;
  layerMax = d.layers.length;
  $<HTMLInputElement>('#layer-min').value = '0';
  $<HTMLInputElement>('#layer-max').value = String(layerMax);
  $<HTMLInputElement>('#layer-min').max = String(layerMax);
  $<HTMLInputElement>('#layer-max').max = String(layerMax);
  beads!.setLayerRange(layerMin, layerMax);
  const zmax = Math.max(1, ...d.layers.map((l) => l.z), profile.buildVolume.z);
  const zc = $<HTMLInputElement>('#zclip');
  zc.max = String(Math.ceil(zmax + 1));
  zc.value = zc.max;
  beads!.material.uniforms.uZClip.value = 1e9;
  $('#zclip-value').textContent = 'aus';

  renderOverview();
  renderEvents();
  renderHeadPanel();
  buildTimelineStatic();
  setCamera('iso');
  // Startzeitpunkt: Beginn des eigentlichen Drucks
  setTime(d.plan.t[d.printStartMove] ?? 0);
  setStatus(`${d.name} · ${d.printerModel}`);
  $('#dro').hidden = false;
  $('#legend').hidden = false;
}

function onCollisions(c: SimData['collisions'], head: HeadModel) {
  if (!sim) return;
  sim.collisions = c;
  sim.head = head;
  machine?.setHead(head, activeNozzle);
  buildMarkers();
  applyColors();
  renderEvents();
  buildTimelineStatic();
  hideBusy();
  renderOverview();
}

function applyColors() {
  if (!sim || !beads) return;
  const out = new Uint8Array(sim.extMove.length * 3);
  const legend = computeColors(sim, colorMode, out, filamentColors);
  beads.setColors(out);
  renderLegend(legend);
}

function renderLegend(l: Legend) {
  const el = $('#legend');
  let html = `<strong>${escapeHtml(l.title)}</strong>`;
  if (l.items)
    html += l.items
      .map((i) => `<div class="row"><span class="sw" style="background:${i.color}"></span>${escapeHtml(FEATURE_DE[i.label] ?? i.label)}</div>`)
      .join('');
  if (l.ramp) html += `<div class="ramp"></div><div class="row" style="justify-content:space-between"><span>${l.ramp.min}</span><span>${l.ramp.max}</span></div>`;
  el.innerHTML = html;
}

function buildMarkers() {
  if (markers) {
    markers.removeFromParent();
    markers.geometry.dispose();
  }
  if (!sim) return;
  const ev = sim.collisions.events;
  const geo = new THREE.SphereGeometry(0.5, 10, 6);
  const mat = new THREE.MeshBasicMaterial({ color: 0xffffff, depthTest: false, transparent: true, opacity: 0.75 });
  markers = new THREE.InstancedMesh(geo, mat, Math.max(1, ev.length));
  markers.count = ev.length;
  markers.renderOrder = 10;
  const m4 = new THREE.Matrix4();
  const crit = new THREE.Color(0xff2d2d),
    warn = new THREE.Color(0xffb020);
  ev.forEach((e, i) => {
    m4.makeTranslation(e.x, e.y, e.z);
    markers!.setMatrixAt(i, m4);
    markers!.setColorAt(i, e.severity === 'crit' ? crit : warn);
  });
  markers.frustumCulled = false;
  markers.visible = $<HTMLInputElement>('#show-markers').checked;
  machine?.bedCarrier.add(markers);
}

// ---------- Simulationszeit ----------
function setTime(t: number) {
  if (!sim) return;
  const total = sim.plan.totalTime;
  time = Math.min(Math.max(0, t), total);
  updateSim();
}

const tmpPos = { x: 0, y: 0, z: 0 };
function positionAt(i: number, t: number) {
  const d = sim!;
  const p = d.moves.pos;
  const o = i * 3;
  if (d.moves.flags[i] & F_ACTION || d.plan.len[i] <= 0) {
    tmpPos.x = p[o + 3];
    tmpPos.y = p[o + 4];
    tmpPos.z = p[o + 5];
    return 1;
  }
  const dist = distanceAt(d.plan, i, t - d.plan.t[i]);
  const f = Math.min(1, Math.max(0, dist / d.plan.len[i]));
  tmpPos.x = p[o] + (p[o + 3] - p[o]) * f;
  tmpPos.y = p[o + 1] + (p[o + 4] - p[o + 1]) * f;
  tmpPos.z = p[o + 2] + (p[o + 5] - p[o + 2]) * f;
  return f;
}

function updateSim() {
  dirty = true;
  if (!sim || !beads || !machine) return;
  const d = sim;
  const i = moveAtTime(d.plan.t, time);
  currentMove = i;
  const frac = positionAt(i, time);
  const extruding = (d.moves.flags[i] & F_EXTRUDE) !== 0;
  const cut = d.extPrefix[i];
  if (extruding) beads.setProgress(cut, frac);
  else beads.setProgress(cut - 1, 1);
  if (time >= d.plan.totalTime - 1e-6) beads.setProgress(beads.count - 1, 1);
  activeNozzle = d.moves.nozzle[i];
  machine.update(tmpPos.x, tmpPos.y, tmpPos.z, activeNozzle);
  if (travel) travel.geometry.setDrawRange(0, d.travelPrefix[i] * 2);
  // Kollisionsstellen erscheinen, sobald die Simulation sie erreicht (Ereignisse sind zeitlich sortiert)
  if (markers) {
    const ev = d.collisions.events;
    let lo = 0,
      hi = ev.length;
    while (lo < hi) {
      const mid = (lo + hi) >> 1;
      if (ev[mid].firstMove <= i) lo = mid + 1;
      else hi = mid;
    }
    markers.count = lo;
  }
  updatePreview(i);
  if (follow) {
    machine.nozzleWorld(nozzleWorld);
    const delta = nozzleWorld.clone().sub(controls.target);
    controls.target.add(delta);
    camera.position.add(delta);
  }
  const now = performance.now();
  if (now - lastUi > 150 || !playing) {
    lastUi = now;
    updateDro(i);
    drawTimeline();
    updateGcodePanel(i);
  }
}

function updatePreview(i: number) {
  const d = sim!;
  const show = $<HTMLInputElement>('#show-preview').checked;
  preview.visible = show;
  if (!show) return;
  const pos = previewGeo.attributes.position.array as Float32Array;
  const col = previewGeo.attributes.color.array as Float32Array;
  const p = d.moves.pos;
  let k = 0;
  // Rest der aktuellen Bewegung
  const push = (x0: number, y0: number, z0: number, x1: number, y1: number, z1: number, ext: boolean, fade: number) => {
    pos.set([x0, y0, z0 + 0.05, x1, y1, z1 + 0.05], k * 6);
    const c = ext ? [1, 0.85, 0.2] : [0.25, 0.75, 1];
    const a = 1 - fade * 0.8;
    col.set([c[0] * a, c[1] * a, c[2] * a, c[0] * a, c[1] * a, c[2] * a], k * 6);
    k++;
  };
  const o = i * 3;
  push(tmpPos.x, tmpPos.y, tmpPos.z, p[o + 3], p[o + 4], p[o + 5], (d.moves.flags[i] & F_EXTRUDE) !== 0, 0);
  for (let j = i + 1; j < d.moves.count && k < PREVIEW; j++) {
    if (d.moves.flags[j] & F_ACTION) continue;
    const q = j * 3;
    push(p[q], p[q + 1], p[q + 2], p[q + 3], p[q + 4], p[q + 5], (d.moves.flags[j] & F_EXTRUDE) !== 0, k / PREVIEW);
  }
  previewGeo.setDrawRange(0, k * 2);
  previewGeo.attributes.position.needsUpdate = true;
  previewGeo.attributes.color.needsUpdate = true;
}

const fmtTime = (s: number) => {
  s = Math.max(0, Math.round(s));
  const h = Math.floor(s / 3600),
    m = Math.floor((s % 3600) / 60),
    sec = s % 60;
  return `${h}:${String(m).padStart(2, '0')}:${String(sec).padStart(2, '0')}`;
};

function eventAtMove(i: number): SimEvent | undefined {
  if (!sim) return;
  const ev = sim.collisions.events;
  let lo = 0,
    hi = ev.length - 1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    if (ev[mid].lastMove < i) lo = mid + 1;
    else if (ev[mid].firstMove > i) hi = mid - 1;
    else return ev[mid];
  }
  return undefined;
}

function updateDro(i: number) {
  const d = sim!;
  const m = d.moves;
  const v = d.moves.flags[i] & F_ACTION ? 0 : speedAt(d.plan, i, time - d.plan.t[i]);
  const layer = m.layer[i];
  const action = m.action[i] ? ACTIONS[m.action[i]] : '';
  const feature = FEATURES[m.feature[i]];
  const flags = m.flags[i];
  const kind = flags & F_ACTION ? action : flags & F_EXTRUDE ? FEATURE_DE[feature] ?? feature : 'Fahrt';
  const fil = m.filament[i];
  const ev = eventAtMove(i);
  const sw = filamentColors[fil] ? `<span style="display:inline-block;width:10px;height:10px;border-radius:2px;background:${filamentColors[fil]};margin-right:4px"></span>` : '';
  $('#dro').innerHTML = `
    <span class="k axis">X</span><span class="v axis">${tmpPos.x.toFixed(3)}</span>
    <span class="k axis">Y</span><span class="v axis">${tmpPos.y.toFixed(3)}</span>
    <span class="k axis">Z</span><span class="v axis">${tmpPos.z.toFixed(3)}</span>
    <span class="k">E gesamt</span><span class="v">${(cumE![i] / 1000).toFixed(2)} m</span>
    <span class="k">Tempo</span><span class="v">${v.toFixed(0)} mm/s</span>
    <span class="k">Beschl.</span><span class="v">${d.plan.acc[i].toFixed(0)} mm/s²</span>
    <span class="k">Düse</span><span class="v">${m.nozzle[i] + 1} · ${sw}Fil. ${fil + 1}</span>
    <span class="k">Schicht</span><span class="v">${layer} / ${d.layers.length}</span>
    <span class="k">Aktion</span><span class="v">${escapeHtml(kind)}</span>
    <span class="k">Zeile</span><span class="v">${m.line[i]}</span>
    ${ev ? `<span class="alert">⚠ ${escapeHtml(eventText(ev))}</span>` : ''}
  `;
  $('#time').textContent = `${fmtTime(time)} / ${fmtTime(d.plan.totalTime)}`;
}

function eventText(e: SimEvent) {
  if (e.kind === 'plow') return `Düse fährt ${e.depth.toFixed(2)} mm durch Material`;
  if (e.kind === 'bed') return `Düse ${e.depth.toFixed(2)} mm unter dem Bett`;
  if (e.kind === 'area') return e.part;
  if (e.kind === 'height') return e.part;
  return `${e.part} trifft Bauteil (${e.depth.toFixed(2)} mm)`;
}

// ---------- G-Code-Anzeige ----------
let gcodeLine = -1;
let gcodeTimer = 0;
function updateGcodePanel(i: number) {
  if (!sim || $('[data-panel="gcode"]').hidden) return;
  const line = sim.moves.line[i];
  if (line === gcodeLine) return;
  gcodeLine = line;
  clearTimeout(gcodeTimer);
  gcodeTimer = window.setTimeout(() => {
    lineReq++;
    send({ type: 'lines', id: lineReq, from: line - 14, to: line + 26 });
  }, playing ? 120 : 0);
}

function renderGcode(from: number, lines: string[]) {
  const pre = $('#gcode');
  pre.innerHTML = lines
    .map((l, k) => {
      const n = from + k;
      const sc = l.indexOf(';');
      const code = sc >= 0 ? escapeHtml(l.slice(0, sc)) + `<span class="cm">${escapeHtml(l.slice(sc))}</span>` : escapeHtml(l);
      return `<div data-line="${n}" class="${n === gcodeLine ? 'cur' : ''}"><span class="ln">${n}</span>${code || ' '}</div>`;
    })
    .join('');
  pre.querySelector('.cur')?.scrollIntoView({ block: 'center' });
}

$('#gcode').addEventListener('click', (e) => {
  const el = (e.target as HTMLElement).closest('[data-line]') as HTMLElement | null;
  if (!el || !sim) return;
  const line = Number(el.dataset.line);
  // erste Bewegung mit Zeilennummer >= line
  const L = sim.moves.line;
  let lo = 0,
    hi = sim.moves.count - 1;
  while (lo < hi) {
    const mid = (lo + hi) >> 1;
    if (L[mid] < line) lo = mid + 1;
    else hi = mid;
  }
  playing = false;
  updatePlayButton();
  setTime(sim.plan.t[lo]);
});

// ---------- Zeitleiste ----------
const tl = $<HTMLCanvasElement>('#timeline');
let tlStatic: HTMLCanvasElement | null = null;
function buildTimelineStatic() {
  if (!sim) return;
  const dpr = Math.min(window.devicePixelRatio, 2);
  const w = Math.max(10, tl.clientWidth * dpr),
    h = Math.max(10, tl.clientHeight * dpr);
  tl.width = w;
  tl.height = h;
  const c = document.createElement('canvas');
  c.width = w;
  c.height = h;
  const g = c.getContext('2d')!;
  const T = sim.plan.totalTime || 1;
  // Start-Sequenz grau
  g.fillStyle = 'rgba(128,128,128,0.25)';
  g.fillRect(0, 0, (sim.plan.startTime / T) * w, h);
  // Schichten
  g.fillStyle = 'rgba(128,128,128,0.35)';
  const step = Math.max(1, Math.ceil(sim.layers.length / (w / 4)));
  for (let k = 0; k < sim.layers.length; k += step) {
    const x = (sim.plan.t[sim.layers[k].firstMove] / T) * w;
    g.fillRect(x, h - 6 * dpr, 1, 6 * dpr);
  }
  // Düsen-/Filamentwechsel
  g.fillStyle = '#2f7df6';
  for (let i = 0; i < sim.moves.count; i++) {
    const a = sim.moves.action[i];
    if (a === 4 || a === 5) g.fillRect((sim.plan.t[i] / T) * w, 0, Math.max(1, dpr), 6 * dpr);
  }
  // Kollisionen
  for (const e of sim.collisions.events) {
    g.fillStyle = e.severity === 'crit' ? '#e62828' : '#ffb020';
    g.fillRect((e.time / T) * w - dpr, 6 * dpr, 2 * dpr, h - 12 * dpr);
  }
  tlStatic = c;
  drawTimeline();
}

function drawTimeline() {
  if (!sim || !tlStatic) return;
  const g = tl.getContext('2d')!;
  const w = tl.width,
    h = tl.height;
  g.clearRect(0, 0, w, h);
  const x = (time / (sim.plan.totalTime || 1)) * w;
  g.fillStyle = 'rgba(108,192,74,0.2)';
  g.fillRect(0, 0, x, h);
  g.drawImage(tlStatic, 0, 0);
  g.fillStyle = '#6cc04a';
  g.fillRect(x - 1, 0, 3, h);
}

let dragging = false;
const seekFromEvent = (e: PointerEvent) => {
  if (!sim) return;
  const r = tl.getBoundingClientRect();
  setTime(((e.clientX - r.left) / r.width) * sim.plan.totalTime);
};
tl.addEventListener('pointerdown', (e) => {
  dragging = true;
  tl.setPointerCapture(e.pointerId);
  seekFromEvent(e);
});
tl.addEventListener('pointermove', (e) => dragging && seekFromEvent(e));
tl.addEventListener('pointerup', () => (dragging = false));
new ResizeObserver(() => buildTimelineStatic()).observe(tl);

// ---------- Panels ----------
function renderOverview() {
  if (!sim) return;
  const d = sim;
  const ours = d.plan.totalTime - d.plan.startTime;
  // Bambu Studio nennt die reine Druckzeit, OrcaSlicer (Giga) nur die Gesamtzeit
  const slicerTime = d.header.modelTime ?? d.header.totalTime;
  const simTime = d.header.modelTime ? ours : d.plan.totalTime;
  const diff = slicerTime ? ((simTime - slicerTime) / slicerTime) * 100 : NaN;
  const ev = d.collisions.events;
  const crit = ev.filter((e) => e.severity === 'crit').length;
  const unknown = Object.entries(d.unknown)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 8)
    .map(([k, v]) => `${k} (${v})`)
    .join(', ');
  const fil = d.filaments
    .map((f, i) => {
      const len = (d.stats.filamentPerFilament[i] ?? 0) / 1000;
      return `<dt><span class="sw" style="display:inline-block;width:10px;height:10px;border-radius:2px;background:${f.color}"></span> Filament ${i + 1} (${escapeHtml(f.type)})</dt><dd>${len.toFixed(2)} m${f.usedG ? ` · ${f.usedG.toFixed(1)} g` : ''}</dd>`;
    })
    .join('');
  $('#overview').innerHTML = `
    <h3>${escapeHtml(d.name)}</h3>
    <dl class="kv">
      <dt>Drucker</dt><dd>${escapeHtml(d.printerModel)}</dd>
      <dt>Slicer</dt><dd>${escapeHtml(d.header.slicerVersion ?? '?')}</dd>
      <dt>Schichten</dt><dd>${d.layers.length}</dd>
      <dt>Zeilen / Bewegungen</dt><dd>${d.lineCount.toLocaleString('de')} / ${d.moves.count.toLocaleString('de')}</dd>
      <dt>Gesamtzeit (Simulation)</dt><dd>${fmtTime(d.plan.totalTime)}</dd>
      <dt>Druckzeit (Simulation)</dt><dd>${fmtTime(ours)}</dd>
      <dt>${d.header.modelTime ? 'Druckzeit' : 'Gesamtzeit'} (Slicer)</dt><dd>${slicerTime ? fmtTime(slicerTime) : '–'}</dd>
      <dt>Abweichung</dt><dd>${Number.isFinite(diff) ? `${diff > 0 ? '+' : ''}${diff.toFixed(1)} %` : '–'}</dd>
      <dt>Extrusionsweg</dt><dd>${(d.stats.extrudeLength / 1000).toFixed(1)} m</dd>
      <dt>Fahrweg</dt><dd>${(d.stats.travelLength / 1000).toFixed(1)} m</dd>
      <dt>Düsenwechsel</dt><dd>${d.stats.nozzleChanges}</dd>
      <dt>Filamentwechsel</dt><dd>${d.stats.filamentChanges}</dd>
      ${fil}
    </dl>
    <h3>Kollisionsprüfung</h3>
    <p>${ev.length ? `<strong style="color:var(--crit)">${crit} kritisch</strong>, ${ev.length - crit} Warnungen` : '✅ Keine Kollisionen gefunden.'}
      <br><span class="note">${d.collisions.checkedMoves.toLocaleString('de')} Bewegungen genauer geprüft, ${d.collisions.samples.toLocaleString('de')} Prüfpunkte. Kopfmaße teils geschätzt, siehe „Kopfmodell“.</span></p>
    <h3>Rechenzeit</h3>
    <dl class="kv">${Object.entries(d.timings)
      .map(([k, v]) => `<dt>${{ decode: 'Datei lesen', parse: 'G-Code lesen', plan: 'Planer', collision: 'Kollisionen', buffers: '3D-Daten' }[k] ?? k}</dt><dd>${v.toFixed(0)} ms</dd>`)
      .join('')}</dl>
    ${unknown ? `<h3>Nicht simulierte Befehle</h3><p class="note">${escapeHtml(unknown)} … (Firmware-Befehle ohne Bewegung)</p>` : ''}
  `;
}

function renderEvents() {
  if (!sim) return;
  const ev = sim.collisions.events;
  const badge = $('#event-badge');
  badge.hidden = ev.length === 0;
  badge.textContent = String(ev.length);
  badge.classList.toggle('warn', !ev.some((e) => e.severity === 'crit'));
  const byPart = new Map<string, { n: number; crit: boolean; depth: number }>();
  for (const e of ev) {
    const v = byPart.get(e.part) ?? { n: 0, crit: false, depth: 0 };
    v.n++;
    v.crit ||= e.severity === 'crit';
    v.depth = Math.max(v.depth, e.depth);
    byPart.set(e.part, v);
  }
  const summary = [...byPart.entries()]
    .map(([k, v]) => `<dt>${v.crit ? '🔴' : '🟠'} ${escapeHtml(k)}</dt><dd>${v.n}× · max ${v.depth.toFixed(2)} mm</dd>`)
    .join('');
  const shown = ev.slice(0, 500);
  $('#events').innerHTML = ev.length
    ? `<dl class="kv">${summary}</dl>
       <h3>Stellen (${ev.length}${ev.length > 500 ? ', erste 500' : ''})</h3>
       <ul class="event-list">${shown
         .map(
           (e, k) =>
             `<li data-k="${k}" class="${e.severity}"><div>${escapeHtml(eventText(e))}</div><div class="t">${fmtTime(e.time)} · Zeile ${e.line} · Schicht ${sim!.moves.layer[e.firstMove]} · X${e.x.toFixed(1)} Y${e.y.toFixed(1)} Z${e.z.toFixed(2)}${e.count > 1 ? ` · ${e.count} Bewegungen` : ''}</div></li>`,
         )
         .join('')}</ul>`
    : `<p>✅ Keine Kollisionen gefunden.</p><p class="note">Geprüft werden Düsenspitze, Düse, Heizblock, Druckkopf, X-Achse/Gantry und beim H2D/X2D die angehobene zweite Düse gegen alles bereits Gedruckte – bei jeder Bewegung, auch bei nicht-planaren Bahnen und Fahrten.</p>`;
}

$('#events').addEventListener('click', (e) => {
  const li = (e.target as HTMLElement).closest('li[data-k]') as HTMLElement | null;
  if (!li || !sim) return;
  const k = Number(li.dataset.k);
  jumpToEvent(k);
});

function jumpToEvent(k: number) {
  if (!sim) return;
  const e = sim.collisions.events[k];
  if (!e) return;
  playing = false;
  updatePlayButton();
  // kurz vor der Stelle beginnen, damit man die Bewegung sieht
  setTime(sim.plan.t[e.firstMove] + 1e-4);
  document.querySelectorAll('.event-list li').forEach((li) => li.classList.toggle('active', Number((li as HTMLElement).dataset.k) === k));
  setCamera('nozzle');
}

function renderHeadPanel() {
  if (!sim) return;
  const h = sim.head;
  const rows = h.parts
    .map(
      (p, k) => `<span>${escapeHtml(p.name)}</span>
      <input data-p="${k}" data-f="zBottom" type="number" step="0.1" value="${p.zBottom}" title="Unterkante über Düsenspitze">
      <input data-p="${k}" data-f="sx" type="number" step="0.5" value="${p.sx}" title="${p.kind === 'box' ? 'Breite X' : 'Radius'}" ${p.kind === 'grid' ? 'disabled' : ''}>
      <input data-p="${k}" data-f="sy" type="number" step="0.5" value="${p.sy}" title="Tiefe Y" ${p.kind === 'box' ? '' : 'disabled'}>
      <input data-p="${k}" data-f="cy" type="number" step="0.5" value="${p.cy}" title="Versatz nach hinten">`,
    )
    .join('');
  $('#head').innerHTML = `
    <p class="note">Maße relativ zur Düsenspitze in mm. Gantry-Abstand und Düsenhöhe stammen aus der Datei (<code>extruder_clearance_*</code>, <code>nozzle_height</code>), ${profile.id === 'giga' ? 'Für den Giga gibt es kein frei lizenziertes Hotend-Modell: 0,6-mm-Düse, Socke und Kopfkörper sind ⚠️ nach Fotos geschätzt, nur die Düsenhöhe 4,76 mm stammt aus dem OrcaSlicer-Profil. Bitte nachmessen. Das Feld „Unterkante“ verschiebt das Raster nur in der Höhe.' : profile.id === 'x1c' ? 'Die Düse ist aus einem STEP-Modell abgemessen (Printables 533213, CC BY-ND). Die Socke und der Kopfkörper sind ⚠️ nach Fotos geschätzt. Das Feld „Unterkante“ verschiebt das Raster nur in der Höhe.' : 'Düse und Heizblock mit Socke sind aus deinem STEP-Modell vermessen (Unterseite im 0,25-mm-Raster, Feld „Unterkante“ verschiebt sie nur in der Höhe). Der Kopfkörper ist ⚠️ geschätzt.'}</p>
    <div class="head-grid">
      <span class="h">Teil</span><span class="h">Unterk.</span><span class="h">X / r</span><span class="h">Y</span><span class="h">hinten</span>
      ${rows}
    </div>
    <h3>X-Achse / Gantry</h3>
    <div class="head-grid">
      <span>Unterkante</span><input data-g="zBottom" type="number" step="0.5" value="${h.gantry.zBottom}"><span></span><span></span><span></span>
      <span>Abstand hinter Düse</span><input data-g="dy" type="number" step="0.5" value="${h.gantry.dy}"><span></span><span></span><span></span>
      <span>halbe Breite</span><input data-g="halfWidth" type="number" step="0.5" value="${h.gantry.halfWidth}"><span></span><span></span><span></span>
    </div>
    ${h.dual ? `<h3>Zweite Düse</h3><div class="head-grid"><span>Abstand X</span><input data-d="spacing" type="number" step="0.5" value="${h.dual.spacing}"><span></span><span></span><span></span><span>Anhebung ⚠️</span><input data-d="lift" type="number" step="0.5" value="${h.dual.lift}"><span></span><span></span><span></span></div>` : ''}
    <h3>Prüfung</h3>
    <div class="head-grid">
      <span>Toleranz Düse durch Material</span><input data-o="plowTolerance" type="number" step="0.05" value="${h.plowTolerance}"><span></span><span></span><span></span>
      <span>Toleranz Kopf</span><input data-o="clearanceTolerance" type="number" step="0.05" value="${h.clearanceTolerance}"><span></span><span></span><span></span>
      <span>Eigene Bahn ignorieren (mm)</span><input data-o="ownPathWindow" type="number" step="0.5" value="${h.ownPathWindow}"><span></span><span></span><span></span>
      <span>Raster (mm)</span><input data-o="cellSize" type="number" step="0.05" min="0.1" value="${h.cellSize}"><span></span><span></span><span></span>
    </div>
    <p><button id="head-apply" class="btn primary">Neu prüfen</button> <button id="head-reset">Standardwerte</button></p>
  `;
  $('#head-apply').onclick = () => {
    const next: HeadModel = structuredClone(sim!.head);
    $('#head')
      .querySelectorAll<HTMLInputElement>('input')
      .forEach((inp) => {
        const v = Number(inp.value);
        if (!Number.isFinite(v)) return;
        if (inp.dataset.p) (next.parts[Number(inp.dataset.p)] as unknown as Record<string, number>)[inp.dataset.f!] = v;
        else if (inp.dataset.g) (next.gantry as unknown as Record<string, number>)[inp.dataset.g] = v;
        else if (inp.dataset.d && next.dual) (next.dual as unknown as Record<string, number>)[inp.dataset.d] = v;
        else if (inp.dataset.o) (next as unknown as Record<string, number>)[inp.dataset.o] = v;
      });
    next.cellSize = Math.max(0.1, next.cellSize);
    next.estimated = false;
    showBusy('Kollisionen prüfen', 0);
    send({ type: 'recheck', head: next, profileId: profile.id });
  };
  $('#head-reset').onclick = () => {
    const def = headModelFor(profile, sim!.config);
    showBusy('Kollisionen prüfen', 0);
    send({ type: 'recheck', head: def, profileId: profile.id });
    sim!.head = def;
    renderHeadPanel();
  };
}

// ---------- Kamera ----------
function setCamera(kind: string) {
  const { x: X, y: Y, z: Z } = profile.buildVolume;
  const cx = X / 2,
    cz = -Y / 2;
  let pos: THREE.Vector3, target: THREE.Vector3;
  // A1 und Giga: Bett bleibt unten, der Kopf fährt nach oben
  const bedslinger = profile.kinematics !== 'corexy';
  const midH = bedslinger ? Z * 0.3 : -Z * 0.15;
  if (kind === 'front') {
    pos = new THREE.Vector3(cx, midH + Z * 0.35, cz + Y * 1.55);
    target = new THREE.Vector3(cx, midH, cz);
  } else if (kind === 'top') {
    pos = new THREE.Vector3(cx, Z * 2.2, cz + 0.01);
    target = new THREE.Vector3(cx, 0, cz);
  } else if (kind === 'side') {
    pos = new THREE.Vector3(cx + X * 1.9, midH + Z * 0.2, cz);
    target = new THREE.Vector3(cx, midH, cz);
  } else if (kind === 'nozzle' && machine) {
    machine.nozzleWorld(nozzleWorld);
    target = nozzleWorld.clone();
    pos = nozzleWorld.clone().add(new THREE.Vector3(45, 14, 70));
  } else {
    pos = new THREE.Vector3(cx + X * 0.6, midH + Z * 0.85, cz + Y * 1.75);
    target = new THREE.Vector3(cx, midH, cz);
  }
  camera.position.copy(pos);
  controls.target.copy(target);
  controls.update();
}
document.querySelectorAll<HTMLButtonElement>('[data-cam]').forEach((b) => (b.onclick = () => setCamera(b.dataset.cam!)));
$<HTMLInputElement>('#follow').onchange = (e) => {
  follow = (e.target as HTMLInputElement).checked;
  if (follow) setCamera('nozzle');
};

// ---------- Bedienelemente ----------
const SPEEDS = [0.25, 1, 2, 5, 10, 25, 50, 100, 250, 500, 1000, 2500, 10000];
const speedSel = $<HTMLSelectElement>('#speed');
for (const s of SPEEDS) speedSel.add(new Option(`${s}×`, String(s)));
speedSel.value = String(speed);
speedSel.onchange = () => (speed = Number(speedSel.value));

function updatePlayButton() {
  $('#b-play').textContent = playing ? '⏸' : '▶';
}
function togglePlay() {
  if (!sim) return;
  if (time >= sim.plan.totalTime) setTime(0);
  playing = !playing;
  updatePlayButton();
}
function stepMove(dir: number) {
  if (!sim) return;
  playing = false;
  updatePlayButton();
  let i = currentMove;
  const atStart = Math.abs(time - sim.plan.t[i]) < 1e-6;
  if (dir > 0) i = Math.min(sim.moves.count, i + 1);
  else i = Math.max(0, atStart ? i - 1 : i);
  setTime(sim.plan.t[i]);
}
function stepLayer(dir: number) {
  if (!sim) return;
  const L = sim.layers;
  const cur = sim.moves.layer[currentMove];
  const target = Math.min(L.length, Math.max(1, cur + dir));
  setTime(sim.plan.t[L[target - 1].firstMove]);
}
function nextEvent() {
  if (!sim) return;
  const ev = sim.collisions.events;
  const k = ev.findIndex((e) => e.firstMove > currentMove);
  if (k >= 0) jumpToEvent(k);
  else if (ev.length) jumpToEvent(0);
}
$('#b-play').onclick = togglePlay;
$('#b-next').onclick = () => stepMove(1);
$('#b-prev').onclick = () => stepMove(-1);
$('#b-next-layer').onclick = () => stepLayer(1);
$('#b-prev-layer').onclick = () => stepLayer(-1);
$('#b-start').onclick = () => setTime(0);
$('#b-end').onclick = () => sim && setTime(sim.plan.totalTime);
$('#b-next-event').onclick = nextEvent;
window.addEventListener('keydown', (e) => {
  if ((e.target as HTMLElement).closest('input, select, textarea')) return;
  if (e.key === ' ') {
    e.preventDefault();
    togglePlay();
  } else if (e.key === 'ArrowRight') stepMove(1);
  else if (e.key === 'ArrowLeft') stepMove(-1);
  else if (e.key === 'PageDown') stepLayer(1);
  else if (e.key === 'PageUp') stepLayer(-1);
  else if (e.key === 'Home') setTime(0);
  else if (e.key === 'End' && sim) setTime(sim.plan.totalTime);
  else if (e.key === 'k' || e.key === 'K') nextEvent();
});

// Tabs
document.querySelectorAll<HTMLButtonElement>('.tabs button').forEach((b) => {
  b.onclick = () => {
    document.querySelectorAll('.tabs button').forEach((x) => x.classList.toggle('active', x === b));
    document.querySelectorAll<HTMLElement>('[data-panel]').forEach((p) => (p.hidden = p.dataset.panel !== b.dataset.tab));
    if (b.dataset.tab === 'gcode') {
      gcodeLine = -1;
      updateGcodePanel(currentMove);
    }
  };
});

// Ansicht
const colorSel = $<HTMLSelectElement>('#color-mode');
for (const m of COLOR_MODES) colorSel.add(new Option(m.label, m.id));
colorSel.value = colorMode;
$<HTMLSelectElement>('#bead-quality').onchange = () => {
  if (sim) createBeads(true);
};
colorSel.onchange = () => {
  colorMode = colorSel.value as ColorMode;
  applyColors();
};
const bindToggle = (id: string, fn: (on: boolean) => void) => {
  const el = $<HTMLInputElement>(id);
  el.onchange = () => fn(el.checked);
};
bindToggle('#show-machine', (on) => machine && [machine.frame, machine.gantry, machine.toolhead].forEach((g) => (g.visible = on)));
bindToggle('#show-enclosure', (on) => machine && (machine.enclosure.visible = on));
bindToggle('#show-envelope', (on) => machine && (machine.envelope.visible = on));
bindToggle('#show-travel', (on) => travel && (travel.visible = on));
bindToggle('#show-preview', () => updateSim());
bindToggle('#show-markers', (on) => markers && (markers.visible = on));
const applyLayerRange = () => {
  layerMin = Number($<HTMLInputElement>('#layer-min').value) || 0;
  layerMax = Number($<HTMLInputElement>('#layer-max').value) || 0;
  beads?.setLayerRange(layerMin, layerMax);
};
$('#layer-min').oninput = applyLayerRange;
$('#layer-max').oninput = applyLayerRange;
$('#layer-reset').onclick = () => {
  if (!sim) return;
  $<HTMLInputElement>('#layer-min').value = '0';
  $<HTMLInputElement>('#layer-max').value = String(sim.layers.length);
  applyLayerRange();
};
$<HTMLInputElement>('#zclip').oninput = (e) => {
  const el = e.target as HTMLInputElement;
  const v = Number(el.value);
  const off = v >= Number(el.max);
  if (beads) beads.material.uniforms.uZClip.value = off ? 1e9 : v;
  $('#zclip-value').textContent = off ? 'aus' : `${v.toFixed(1)} mm`;
};

// Druckerwahl
const printerSel = $<HTMLSelectElement>('#printer');
for (const p of PROFILES) printerSel.add(new Option(p.name, p.id));
printerSel.value = profile.id;
printerSel.onchange = () => {
  profile = profileById(printerSel.value)!;
  const head = sim ? headModelFor(profile, sim.config) : headModelFor(profile);
  buildMachine(profile, head);
  if (sim) {
    sim.head = head;
    showBusy('Kollisionen prüfen', 0);
    send({ type: 'recheck', head, profileId: profile.id });
    updateSim();
  }
  setCamera('iso');
};

// Datei öffnen / Drag & Drop
$<HTMLInputElement>('#file').onchange = async (e) => {
  const f = (e.target as HTMLInputElement).files?.[0];
  if (f) openBuffer(await f.arrayBuffer(), f.name);
};
const stage = $('#stage');
stage.addEventListener('dragover', (e) => {
  e.preventDefault();
  $('#drop').hidden = false;
  $('#drop').classList.add('hover');
});
stage.addEventListener('dragleave', () => {
  $('#drop').classList.remove('hover');
  if (sim) $('#drop').hidden = true;
});
stage.addEventListener('drop', async (e) => {
  e.preventDefault();
  $('#drop').classList.remove('hover');
  const f = e.dataTransfer?.files?.[0];
  if (f) openBuffer(await f.arrayBuffer(), f.name);
});

// Beispiele
const demoSel = $<HTMLSelectElement>('#demo');
fetch(`${BASE}examples/index.json`)
  .then((r) => (r.ok ? r.json() : []))
  .then((list: { file: string; title: string }[]) => {
    for (const d of list) demoSel.add(new Option(d.title, d.file));
  })
  .catch(() => {});
demoSel.onchange = async () => {
  const file = demoSel.value;
  if (!file) return;
  showBusy('Beispiel laden', 0);
  const res = await fetch(`${BASE}examples/${file}`);
  openBuffer(await res.arrayBuffer(), demoSel.selectedOptions[0].text);
  demoSel.value = '';
};

// ---------- Render-Schleife ----------
function resize() {
  const w = viewport.clientWidth,
    h = viewport.clientHeight;
  renderer.setSize(w, h, false);
  camera.aspect = w / Math.max(1, h);
  camera.updateProjectionMatrix();
  dirty = true;
}
new ResizeObserver(resize).observe(viewport);
resize();

let lastFrame = performance.now();
let lastRender = 0;
controls.addEventListener('change', () => (dirty = true));
// Auflösung an die Leistung anpassen, wenn die Grafikkarte nicht nachkommt
const maxRatio = Math.min(window.devicePixelRatio, 2);
let ratio = maxRatio;
let slowFrames = 0,
  fastFrames = 0;
renderer.setAnimationLoop(() => {
  const now = performance.now();
  const frameMs = now - lastFrame;
  const dt = Math.min(0.1, frameMs / 1000);
  lastFrame = now;
  if (playing && sim) {
    time += dt * speed;
    if (time >= sim.plan.totalTime) {
      time = sim.plan.totalTime;
      playing = false;
      updatePlayButton();
    }
    updateSim();
    dirty = true;
  }
  controls.update();
  if (!dirty && now - lastRender < 250) return;
  const active = playing || now - lastRender < 60;
  if (active) {
    if (frameMs > 38) slowFrames++;
    else slowFrames = Math.max(0, slowFrames - 1);
    if (frameMs < 20) fastFrames++;
    else fastFrames = 0;
    if (slowFrames > 20 && ratio > 0.75) {
      ratio = Math.max(0.75, ratio - 0.25);
      renderer.setPixelRatio(ratio);
      resize();
      slowFrames = 0;
    } else if (fastFrames > 120 && ratio < maxRatio) {
      ratio = Math.min(maxRatio, ratio + 0.25);
      renderer.setPixelRatio(ratio);
      resize();
      fastFrames = 0;
    }
  }
  dirty = false;
  lastRender = now;
  // Nah- und Fernebene an den Abstand anpassen: genaue Tiefenwerte, kein Flackern
  const dist = camera.position.distanceTo(controls.target);
  const near = Math.min(50, Math.max(0.2, dist / 60));
  if (Math.abs(near - camera.near) > near * 0.05) {
    camera.near = near;
    camera.far = Math.max(4000, dist * 30);
    camera.updateProjectionMatrix();
  }
  renderer.render(scene, camera);
});

buildMachine(profile, headModelFor(profile));
setCamera('iso');

// für automatisierte Tests im Browser
(window as unknown as { __sim: unknown }).__sim = {
  get data() {
    return sim;
  },
  setTime,
  get time() {
    return time;
  },
};
