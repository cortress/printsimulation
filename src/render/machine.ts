import * as THREE from "three";
import { RoundedBoxGeometry } from "three/examples/jsm/geometries/RoundedBoxGeometry.js";
import { STLLoader } from "three/examples/jsm/loaders/STLLoader.js";
import type { PrinterProfile } from "../profiles/types";
import {
  nozzleRegionR,
  partsForNozzle,
  type BottomGrid,
  type HeadModel,
} from "../sim/headModel";

const BASE = import.meta.env.BASE_URL;

const mat = {
  frame: new THREE.MeshStandardMaterial({
    color: 0x2b2f36,
    metalness: 0.4,
    roughness: 0.6,
  }),
  frameLight: new THREE.MeshStandardMaterial({
    color: 0xd9dce1,
    metalness: 0.2,
    roughness: 0.5,
  }),
  glass: new THREE.MeshPhysicalMaterial({
    color: 0x9fb4c8,
    metalness: 0,
    roughness: 0.05,
    transparent: true,
    opacity: 0.12,
    depthWrite: false,
    side: THREE.DoubleSide,
  }),
  bed: new THREE.MeshStandardMaterial({
    color: 0x3a3a3c,
    metalness: 0.6,
    roughness: 0.45,
  }),
  plate: new THREE.MeshStandardMaterial({
    color: 0xb08a3c,
    metalness: 0.35,
    roughness: 0.75,
  }),
  rod: new THREE.MeshStandardMaterial({
    color: 0x15171a,
    metalness: 0.3,
    roughness: 0.35,
  }),
  rail: new THREE.MeshStandardMaterial({
    color: 0x9ea4ab,
    metalness: 0.8,
    roughness: 0.3,
  }),
  head: new THREE.MeshStandardMaterial({
    color: 0x2f3237,
    metalness: 0.2,
    roughness: 0.55,
  }),
  headLight: new THREE.MeshStandardMaterial({
    color: 0xe8e9eb,
    metalness: 0.1,
    roughness: 0.5,
  }),
  accent: new THREE.MeshStandardMaterial({
    color: 0x00ae42,
    metalness: 0.1,
    roughness: 0.5,
  }),
  heater: new THREE.MeshStandardMaterial({
    color: 0xc8ccd2,
    metalness: 0.85,
    roughness: 0.3,
  }),
  sock: new THREE.MeshStandardMaterial({
    color: 0x1b1b1d,
    metalness: 0,
    roughness: 0.9,
  }),
  nozzle: new THREE.MeshStandardMaterial({
    color: 0xc9a227,
    metalness: 0.9,
    roughness: 0.25,
  }),
  measured: new THREE.MeshStandardMaterial({
    vertexColors: true,
    metalness: 0.5,
    roughness: 0.45,
    side: THREE.DoubleSide,
  }),
  envelope: new THREE.MeshBasicMaterial({
    color: 0xff3b30,
    transparent: true,
    opacity: 0.18,
    depthWrite: false,
  }),
  envelopeEdge: new THREE.LineBasicMaterial({
    color: 0xff3b30,
    transparent: true,
    opacity: 0.7,
  }),
};

function box(
  w: number,
  d: number,
  h: number,
  m: THREE.Material,
  x = 0,
  y = 0,
  z = 0,
): THREE.Mesh {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, d, h), m);
  mesh.position.set(x, y, z);
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  return mesh;
}

function roundedBox(
  w: number,
  d: number,
  h: number,
  r: number,
  m: THREE.Material,
  x = 0,
  y = 0,
  z = 0,
): THREE.Mesh {
  const mesh = new THREE.Mesh(
    new RoundedBoxGeometry(w, d, h, 3, Math.min(r, w / 2, d / 2, h / 2)),
    m,
  );
  mesh.position.set(x, y, z);
  mesh.castShadow = true;
  return mesh;
}

/** Festkörper aus einem Unterseiten-Raster: gemessene Unterseite, flache Oberseite, Seitenwände */
function gridGeometry(
  g: BottomGrid,
  region?: "nozzle" | "block",
  colors?: [THREE.Color, THREE.Color],
): THREE.BufferGeometry {
  const { nx, ny, cell, x0, y0, zTop, data } = g;
  const nozzleR = nozzleRegionR(g);
  const inRegion = (i: number, j: number) => {
    const v = data[j * nx + i];
    if (v < 0) return false;
    if (!region) return true;
    const r = Math.hypot(x0 + i * cell, y0 + j * cell);
    return region === "nozzle" ? r <= nozzleR + cell : r > nozzleR - cell;
  };
  const quad = (i: number, j: number) =>
    i >= 0 &&
    j >= 0 &&
    i < nx - 1 &&
    j < ny - 1 &&
    inRegion(i, j) &&
    inRegion(i + 1, j) &&
    inRegion(i, j + 1) &&
    inRegion(i + 1, j + 1);
  const pos: number[] = [];
  const col: number[] = [];
  const push = (i: number, j: number, z: number) => {
    const x = x0 + i * cell,
      y = y0 + j * cell;
    pos.push(x, y, z);
    if (colors) {
      const c = Math.hypot(x, y) <= nozzleR ? colors[0] : colors[1];
      col.push(c.r, c.g, c.b);
    }
  };
  const h = (i: number, j: number) => data[j * nx + i];
  for (let j = 0; j < ny - 1; j++)
    for (let i = 0; i < nx - 1; i++) {
      if (!quad(i, j)) continue;
      // Unterseite (nach unten zeigend)
      push(i, j, h(i, j));
      push(i + 1, j + 1, h(i + 1, j + 1));
      push(i + 1, j, h(i + 1, j));
      push(i, j, h(i, j));
      push(i, j + 1, h(i, j + 1));
      push(i + 1, j + 1, h(i + 1, j + 1));
      // Oberseite
      push(i, j, zTop);
      push(i + 1, j, zTop);
      push(i + 1, j + 1, zTop);
      push(i, j, zTop);
      push(i + 1, j + 1, zTop);
      push(i, j + 1, zTop);
      // Seitenwände an offenen Kanten
      const wall = (ai: number, aj: number, bi: number, bj: number) => {
        push(ai, aj, h(ai, aj));
        push(bi, bj, h(bi, bj));
        push(bi, bj, zTop);
        push(ai, aj, h(ai, aj));
        push(bi, bj, zTop);
        push(ai, aj, zTop);
      };
      if (!quad(i, j - 1)) wall(i, j, i + 1, j);
      if (!quad(i + 1, j)) wall(i + 1, j, i + 1, j + 1);
      if (!quad(i, j + 1)) wall(i + 1, j + 1, i, j + 1);
      if (!quad(i - 1, j)) wall(i, j + 1, i, j);
    }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
  if (colors)
    geo.setAttribute("color", new THREE.Float32BufferAttribute(col, 3));
  geo.computeVertexNormals();
  return geo;
}

function cylZ(
  r: number,
  h: number,
  m: THREE.Material,
  x = 0,
  y = 0,
  z = 0,
): THREE.Mesh {
  const mesh = new THREE.Mesh(new THREE.CylinderGeometry(r, r, h, 24), m);
  mesh.rotation.x = Math.PI / 2;
  mesh.position.set(x, y, z);
  return mesh;
}

function rodX(
  len: number,
  r: number,
  m: THREE.Material,
  x: number,
  y: number,
  z: number,
): THREE.Mesh {
  const mesh = new THREE.Mesh(new THREE.CylinderGeometry(r, r, len, 16), m);
  mesh.rotation.z = Math.PI / 2;
  mesh.position.set(x, y, z);
  return mesh;
}

const stlCache = new Map<string, Promise<THREE.BufferGeometry | null>>();
function loadStl(name: string): Promise<THREE.BufferGeometry | null> {
  if (!stlCache.has(name)) {
    stlCache.set(
      name,
      new STLLoader()
        .loadAsync(`${BASE}models/${name}`)
        .then((g) => {
          g.computeVertexNormals();
          return g;
        })
        .catch(() => null),
    );
  }
  return stlCache.get(name)!;
}

/** Düse und Heizblock mit Socke (H2D, A1, X2D), aus Fabians STEP-Modell, Spitze im Ursprung */
let hotendPromise: Promise<THREE.BufferGeometry | null> | null = null;
function loadHotend(name: string): Promise<THREE.BufferGeometry | null> {
  hotendPromise ??= loadStl(name).then((src) => {
    if (!src) return null;
    const g = src.index ? src.toNonIndexed() : src.clone();
    g.computeVertexNormals();
    // Messing für die Düse (unten, nahe der Achse), dunkle Socke für den Rest
    const pos = g.getAttribute("position");
    const col = new Float32Array(pos.count * 3);
    const brass = new THREE.Color(0xc9a227),
      sock = new THREE.Color(0x1b1b1d);
    for (let t = 0; t < pos.count; t += 3) {
      let x = 0,
        y = 0,
        z = 0;
      for (let k = 0; k < 3; k++) {
        x += pos.getX(t + k) / 3;
        y += pos.getY(t + k) / 3;
        z += pos.getZ(t + k) / 3;
      }
      const c = Math.hypot(x, y) <= 1.6 && z < 2.6 ? brass : sock;
      for (let k = 0; k < 3; k++) c.toArray(col, (t + k) * 3);
    }
    g.setAttribute("color", new THREE.BufferAttribute(col, 3));
    return g;
  });
  return hotendPromise;
}

/**
 * Drucker als 3D-Modell in Druckkoordinaten (mm, Z nach oben). Bauteile, die sich bewegen,
 * sind eigene Gruppen; `update()` setzt sie passend zur Düsenposition.
 */
export class Machine {
  readonly root = new THREE.Group();
  /** bewegt sich mit dem Bett; Druckteil und Bahnen hängen hier dran */
  readonly bedCarrier = new THREE.Group();
  readonly toolhead = new THREE.Group();
  readonly gantry = new THREE.Group();
  /** Giga: Rahmen mit den Y-Schienen, fährt in Z mit dem Portal */
  readonly zStage = new THREE.Group();
  readonly frame = new THREE.Group();
  readonly enclosure = new THREE.Group();
  readonly envelope = new THREE.Group();
  readonly nozzles: THREE.Group[] = [];
  readonly profile: PrinterProfile;
  private head: HeadModel;
  /** Y-Position der Düse beim A1 (Kopf bleibt in Y stehen, das Bett fährt) */
  private readonly y0: number;

  constructor(profile: PrinterProfile, head: HeadModel) {
    this.profile = profile;
    this.head = head;
    this.y0 = profile.buildVolume.y / 2;
    this.root.rotation.x = -Math.PI / 2; // Druck-Z → three-Y
    this.root.add(
      this.frame,
      this.enclosure,
      this.bedCarrier,
      this.gantry,
      this.zStage,
      this.toolhead,
    );
    this.toolhead.add(this.envelope);
    this.buildFrame();
    this.buildBed();
    this.buildGantry();
    this.buildToolhead();
    this.buildEnvelope(0);
  }

  private buildFrame() {
    const { x: X, y: Y, z: Z } = this.profile.buildVolume;
    const f = this.frame;
    if (this.profile.kinematics === "gantry") {
      // Elegoo Giga (schematisch, ⚠️ Maße geschätzt): offenes Alu-Gestell, Bett steht fest,
      // vier Eckpfosten; ein Rahmen mit den Y-Schienen fährt in Z, darauf das X-Portal in Y.
      const x0 = -110,
        x1 = X + 110,
        y0 = -90,
        y1 = Y + 90;
      const zMin = -90,
        zMax = Z + this.head.gantry.zBottom + 160;
      const H = zMax - zMin;
      const cz = (zMin + zMax) / 2;
      for (const [px, py] of [
        [x0, y0],
        [x1, y0],
        [x0, y1],
        [x1, y1],
      ]) {
        f.add(box(40, 40, H, mat.frame, px, py, cz));
        // Z-Spindel neben jedem Pfosten
        f.add(cylZ(5, H - 40, mat.rail, px + (px < 0 ? 34 : -34), py, cz));
      }
      for (const pz of [zMin, zMax]) {
        f.add(box(x1 - x0 + 40, 40, 40, mat.frame, (x0 + x1) / 2, y0, pz));
        f.add(box(x1 - x0 + 40, 40, 40, mat.frame, (x0 + x1) / 2, y1, pz));
        f.add(box(40, y1 - y0, 40, mat.frame, x0, (y0 + y1) / 2, pz));
        f.add(box(40, y1 - y0, 40, mat.frame, x1, (y0 + y1) / 2, pz));
      }
      // Bettträger quer unter dem Bett
      for (const py of [Y * 0.25, Y * 0.75])
        f.add(box(x1 - x0, 40, 40, mat.frame, (x0 + x1) / 2, py, zMin));
      // Z-Rahmen mit den beiden Y-Schienen (fährt in Z)
      const zs = this.zStage;
      const rz = this.head.gantry.zBottom + 10;
      for (const px of [x0 + 34, x1 - 34]) {
        zs.add(box(40, y1 - y0 - 40, 30, mat.frame, px, (y0 + y1) / 2, rz));
        zs.add(box(16, y1 - y0 - 60, 6, mat.rail, px, (y0 + y1) / 2, rz + 18));
      }
      for (const py of [y0, y1])
        zs.add(box(x1 - x0 - 40, 30, 30, mat.frame, (x0 + x1) / 2, py, rz));
      // Bildschirm vorne rechts
      f.add(box(120, 10, 80, mat.head, x1 - 60, y0 - 25, zMin + 120));
    } else if (this.profile.kinematics === "bedslinger") {
      // A1: Grundplatte, Y-Schiene, zwei Z-Säulen und Querträger oben
      const baseZ = -38;
      f.add(box(X + 140, Y + 200, 30, mat.frameLight, X / 2, this.y0, baseZ));
      f.add(box(30, Y + 180, 8, mat.rail, X / 2, this.y0, baseZ + 19));
      const ty = this.y0 + this.head.gantry.dy;
      for (const sx of [-45, X + 45]) {
        f.add(
          box(34, 40, Z + 120, mat.frameLight, sx, ty, baseZ + (Z + 120) / 2),
        );
        f.add(
          cylZ(
            4,
            Z + 100,
            mat.rail,
            sx + (sx < 0 ? 12 : -12),
            ty - 12,
            baseZ + (Z + 100) / 2,
          ),
        );
      }
      f.add(box(X + 124, 40, 26, mat.frameLight, X / 2, ty, baseZ + Z + 120));
      // Bildschirm vorne rechts
      f.add(box(60, 8, 45, mat.head, X + 40, this.y0 - Y / 2 - 90, baseZ + 30));
    } else {
      const zMin = -Z - 60;
      const zMax = this.head.gantry.zBottom + 120;
      const x0 = -45,
        x1 = X + 45,
        y0 = -60,
        y1 = Y + 70;
      const H = zMax - zMin;
      const cz = (zMin + zMax) / 2;
      // Eckpfosten und Rahmen
      for (const [px, py] of [
        [x0, y0],
        [x1, y0],
        [x0, y1],
        [x1, y1],
      ])
        f.add(box(14, 14, H, mat.frame, px, py, cz));
      for (const pz of [zMin, zMax]) {
        f.add(box(x1 - x0 + 14, 14, 14, mat.frame, (x0 + x1) / 2, y0, pz));
        f.add(box(x1 - x0 + 14, 14, 14, mat.frame, (x0 + x1) / 2, y1, pz));
        f.add(box(14, y1 - y0, 14, mat.frame, x0, (y0 + y1) / 2, pz));
        f.add(box(14, y1 - y0, 14, mat.frame, x1, (y0 + y1) / 2, pz));
      }
      // Bodenplatte
      f.add(
        box(
          x1 - x0 + 14,
          y1 - y0 + 14,
          6,
          mat.frame,
          (x0 + x1) / 2,
          (y0 + y1) / 2,
          zMin - 10,
        ),
      );
      // Z-Spindeln
      for (const [px, py] of [
        [x0 + 30, y0 + 40],
        [x1 - 30, y0 + 40],
        [(x0 + x1) / 2, y1 - 20],
      ])
        f.add(cylZ(4, H - 20, mat.rail, px, py, cz));
      // Gehäuse: Seiten, Rückwand, Glastür vorne und Glasdeckel
      const e = this.enclosure;
      const side = (w: number, h: number) =>
        new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat.glass);
      // Scheiben 4 mm vor den Außenflächen des Rahmens (Pfosten 14 mm), sonst flackern sie mit dem Rahmen
      const off = 7 + 4;
      const front = side(x1 - x0 + 14, H + 14);
      front.rotation.x = Math.PI / 2;
      front.position.set((x0 + x1) / 2, y0 - off, cz);
      const back = front.clone();
      back.position.y = y1 + off;
      const left = side(y1 - y0 + 14, H + 14);
      left.rotation.set(Math.PI / 2, Math.PI / 2, 0);
      left.position.set(x0 - off, (y0 + y1) / 2, cz);
      const right = left.clone();
      right.position.x = x1 + off;
      const top = side(x1 - x0 + 14, y1 - y0 + 14);
      top.position.set((x0 + x1) / 2, (y0 + y1) / 2, zMax + off);
      for (const g of [front, back, left, right, top]) g.renderOrder = 5;
      e.add(front, back, left, right, top);
    }
  }

  private buildBed() {
    const { x: X, y: Y } = this.profile.buildVolume;
    const c = this.bedCarrier;
    // Heizbett unter der Druckplatte
    c.add(box(X + 14, Y + 20, 7, mat.bed, X / 2, Y / 2, -4.2));
    const plate = box(X + 2, Y + 4, 0.6, mat.plate, X / 2, Y / 2, -0.3);
    plate.receiveShadow = true;
    c.add(plate);
    // Raster 10 mm als Orientierung
    const lines: number[] = [];
    for (let x = 0; x <= X + 1e-6; x += 10) lines.push(x, 0, 0.02, x, Y, 0.02);
    for (let y = 0; y <= Y + 1e-6; y += 10) lines.push(0, y, 0.02, X, y, 0.02);
    const g = new THREE.BufferGeometry();
    g.setAttribute("position", new THREE.Float32BufferAttribute(lines, 3));
    c.add(
      new THREE.LineSegments(
        g,
        new THREE.LineBasicMaterial({
          color: 0x000000,
          transparent: true,
          opacity: 0.12,
        }),
      ),
    );
    if (this.profile.id === "giga") {
      // Vier getrennt beheizte Zonen (je ca. 410 × 410 mm) als Fugen auf der Platte
      c.add(box(2, Y + 4, 0.2, mat.bed, X / 2, Y / 2, 0.05));
      c.add(box(X + 2, 2, 0.2, mat.bed, X / 2, Y / 2, 0.05));
    }
    // Offizielle Bettkontur: Bambu aus Bambu Studio, Elegoo aus OrcaSlicer (beide AGPL-3.0)
    const giga = this.profile.id === "giga";
    const stl = giga
      ? "elegoo-orangestorm-giga-bed.stl"
      : this.profile.id === "h2d"
        ? "bbl-3dp-H2D.stl"
        : "bbl-3dp-X1.stl";
    loadStl(stl).then((geo) => {
      if (!geo) return;
      // OrcaSlicer legt die Bettkontur mittig um den Ursprung
      if (giga) geo.translate(X / 2, Y / 2, 0);
      const m = new THREE.Mesh(
        geo,
        new THREE.MeshStandardMaterial({
          color: 0x1d1f22,
          metalness: 0.3,
          roughness: 0.7,
        }),
      );
      m.position.z = -0.62;
      m.receiveShadow = true;
      c.add(m);
    });
  }

  private buildGantry() {
    const { x: X } = this.profile.buildVolume;
    const g = this.gantry;
    const { dy, zBottom } = this.head.gantry;
    const len = X + 120;
    // X-Achse: zwei Stangen/Schiene auf Höhe `zBottom` über der Düse, `dy` hinter der Düse
    g.add(rodX(len, 5, mat.rod, X / 2, dy - 4, zBottom + 6));
    g.add(rodX(len, 5, mat.rod, X / 2, dy + 6, zBottom + 18));
    if (this.profile.kinematics === "gantry") {
      // X-Träger des Portals mit Schlitten auf den Y-Schienen
      g.add(box(X + 220, 40, 60, mat.frame, X / 2, dy + 8, zBottom + 30));
      g.add(box(50, 80, 40, mat.frame, -76, dy, zBottom + 30));
      g.add(box(50, 80, 40, mat.frame, X + 76, dy, zBottom + 30));
    } else if (this.profile.kinematics === "corexy") {
      // Y-Schlitten links und rechts
      g.add(box(30, 40, 30, mat.frame, -50, dy, zBottom + 12));
      g.add(box(30, 40, 30, mat.frame, X + 50, dy, zBottom + 12));
    } else {
      g.add(box(len, 22, 30, mat.frameLight, X / 2, dy + 14, zBottom + 20));
    }
  }

  private buildToolhead() {
    const t = this.toolhead;
    const head = this.head;
    const body = head.parts.find((p) => p.name === "Druckkopf");
    const heater = head.parts.find((p) => p.name.startsWith("Heizblock"));
    const nozzleH = head.parts.find((p) => p.name === "Düse")?.zTop ?? 4;
    const spacing = head.dual?.spacing ?? 0;
    const light = this.profile.id === "h2d" || this.profile.id === "a1";
    if (body) {
      const bodyH = body.zTop - body.zBottom;
      const cx = spacing / 2;
      t.add(
        box(
          body.sx,
          body.sy,
          bodyH,
          light ? mat.headLight : mat.head,
          cx,
          body.cy,
          body.zBottom + bodyH / 2,
        ),
      );
      // Frontabdeckung mit Akzentstreifen
      t.add(
        box(
          body.sx * 0.7,
          2,
          4,
          mat.accent,
          cx,
          body.cy - body.sy / 2 - 0.8,
          body.zBottom + bodyH * 0.6,
        ),
      );
      // Bauteillüfter-Kanal links
      t.add(
        box(
          14,
          body.sy * 0.6,
          10,
          mat.head,
          cx - body.sx / 2 - 6,
          body.cy,
          body.zBottom + 6,
        ),
      );
    }
    const nozzleCount = head.dual ? 2 : 1;
    for (let k = 0; k < nozzleCount; k++) {
      const n = new THREE.Group();
      n.position.x = k * spacing;
      if (heater?.kind === "grid" && heater.grid) {
        // Gemessene Geometrie (Fabians STEP-Modell): Düse und Socke in einem Körper
        const m = new THREE.Mesh(
          gridGeometry(heater.grid, undefined, [
            new THREE.Color(0xc9a227),
            new THREE.Color(0x1b1b1d),
          ]),
          mat.measured,
        );
        m.castShadow = true;
        n.add(m);
        // Volles Modell nachladen; bis dahin bleibt das Raster sichtbar
        if (heater.grid.model)
          void loadHotend(heater.grid.model).then((g) => {
            if (!g) return;
            const full = new THREE.Mesh(g, mat.measured);
            full.castShadow = true;
            n.remove(m);
            m.geometry.dispose();
            n.add(full);
          });
        this.nozzles.push(n);
        t.add(n);
        continue;
      }
      if (heater) {
        // Heizblock mit Silikonsocke in den Maßen des Kollisionsmodells
        const hh = heater.zTop - heater.zBottom;
        if (heater.kind === "cyl") {
          const sock = new THREE.Mesh(
            new THREE.CylinderGeometry(heater.sx, heater.sx, hh, 32),
            mat.sock,
          );
          sock.rotation.x = Math.PI / 2;
          sock.position.z = heater.zBottom + hh / 2;
          n.add(sock);
        } else {
          n.add(
            roundedBox(
              heater.sx,
              heater.sy,
              hh,
              2,
              mat.sock,
              0,
              0,
              heater.zBottom + hh / 2,
            ),
          );
        }
        // Metall des Heizblocks schaut oben heraus
        n.add(
          box(
            heater.kind === "cyl" ? heater.sx * 1.2 : heater.sx * 0.6,
            heater.kind === "cyl" ? heater.sx * 1.2 : heater.sy * 0.6,
            3,
            mat.heater,
            0,
            0,
            heater.zTop + 1.5,
          ),
        );
      }
      // Düse als Drehkörper: flache Spitze, 45°-Kegel, Zylinder bis zur Socke
      const tip = head.parts.find((p) => p.name === "Düsenspitze");
      const cone = head.parts.find((p) => p.name === "Düse");
      const r0 = tip?.sx ?? 0.75;
      const r1 = cone?.sx ?? 2;
      const prof = [
        new THREE.Vector2(0.2, 0),
        new THREE.Vector2(r0, 0),
        new THREE.Vector2(r1, Math.min(nozzleH, r1 - r0)),
        new THREE.Vector2(r1, nozzleH + 0.5),
        new THREE.Vector2(0.2, nozzleH + 0.5),
      ];
      const lathe = new THREE.Mesh(
        new THREE.LatheGeometry(prof, 32),
        mat.nozzle,
      );
      lathe.rotation.x = Math.PI / 2;
      n.add(lathe);
      this.nozzles.push(n);
      t.add(n);
    }
  }

  /** Kollisionskörper als halbtransparente Hülle (zum Prüfen der Annahmen) */
  buildEnvelope(active: number) {
    this.envelope.clear();
    for (const p of partsForNozzle(this.head, active)) {
      if (p.name === "Düsenspitze") continue;
      if (p.kind === "grid" && p.grid) {
        const gm = new THREE.Mesh(gridGeometry(p.grid, p.region), mat.envelope);
        gm.position.set(p.cx, p.cy, p.zBottom);
        this.envelope.add(gm);
        continue;
      }
      const h = Math.max(0.5, p.zTop - p.zBottom);
      const geo =
        p.kind === "box"
          ? new THREE.BoxGeometry(p.sx, p.sy, h)
          : new THREE.CylinderGeometry(
              p.sx,
              p.kind === "cone" ? (p.r0 ?? p.sx) : p.sx,
              h,
              24,
            );
      const m = new THREE.Mesh(geo, mat.envelope);
      if (p.kind !== "box") m.rotation.x = Math.PI / 2;
      m.position.set(p.cx, p.cy, p.zBottom + h / 2);
      const edges = new THREE.LineSegments(
        new THREE.EdgesGeometry(geo),
        mat.envelopeEdge,
      );
      edges.position.copy(m.position);
      edges.rotation.copy(m.rotation);
      this.envelope.add(m, edges);
    }
    const g = this.head.gantry;
    const band = box(
      this.profile.buildVolume.x * 2.2,
      g.halfWidth * 2,
      3,
      mat.envelope,
      0,
      g.dy,
      g.zBottom + 1.5,
    );
    this.envelope.add(band);
    this.envelope.userData.active = active;
  }

  setHead(head: HeadModel, active: number) {
    this.head = head;
    this.buildEnvelope(active);
  }

  /**
   * Setzt alle beweglichen Teile so, dass die aktive Düsenspitze am Druckpunkt (x, y, z) steht.
   */
  update(x: number, y: number, z: number, active: number) {
    const spacing = this.head.dual?.spacing ?? 0;
    const lift = this.head.dual?.lift ?? 0;
    // Kopfgruppe bezieht sich auf die linke Düse; bei aktiver rechter Düse verschiebt sich alles
    const ox = active === 1 ? -spacing : 0;
    if (this.profile.kinematics === "gantry") {
      // Bett fest, Kopf fährt X/Y, Portal und Y-Schienen fahren in Z
      this.bedCarrier.position.set(0, 0, 0);
      this.toolhead.position.set(x + ox, y, z);
      this.gantry.position.set(0, y, z);
      this.zStage.position.set(0, 0, z);
    } else if (this.profile.kinematics === "bedslinger") {
      this.bedCarrier.position.set(0, this.y0 - y, 0);
      this.toolhead.position.set(x + ox, this.y0, z);
      this.gantry.position.set(0, this.y0, z);
    } else {
      this.bedCarrier.position.set(0, 0, -z);
      this.toolhead.position.set(x + ox, y, 0);
      this.gantry.position.set(0, y, 0);
    }
    // inaktive Düse angehoben
    this.nozzles.forEach((n, k) => {
      n.position.z = k === active ? 0 : lift;
    });
    this.envelope.position.x = -ox;
    if (this.envelope.userData.active !== active) this.buildEnvelope(active);
  }

  /** Weltposition der Düsenspitze (für die Kamera-Verfolgung) */
  nozzleWorld(target: THREE.Vector3): THREE.Vector3 {
    this.toolhead.updateWorldMatrix(true, false);
    const active = (this.envelope.userData.active as number) ?? 0;
    const local = new THREE.Vector3(
      active === 1 ? (this.head.dual?.spacing ?? 0) : 0,
      0,
      0,
    );
    return target.copy(local).applyMatrix4(this.toolhead.matrixWorld);
  }
}
