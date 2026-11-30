import * as THREE from 'three';

const vertexShader = /* glsl */ `
  attribute vec3 aStart;
  attribute vec3 aEnd;
  attribute vec2 aSize;
  attribute vec3 aColor;
  attribute float aLayer;
  attribute float aIndex;
  attribute float aCap;
  uniform float uCut;
  uniform float uFrac;
  uniform float uMinLayer;
  uniform float uMaxLayer;
  uniform float uZClip;
  varying vec3 vColor;
  varying vec3 vNormal;
  varying vec3 vView;
  varying float vLow;

  void main() {
    vColor = aColor;
    // Instanzen hinter dem Simulationszeitpunkt oder außerhalb des Layer-Filters verwerfen
    if (aIndex > uCut || aLayer > uMaxLayer || aLayer < uMinLayer || min(aStart.z, aEnd.z) > uZClip) {
      gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
      return;
    }
    vec3 s = aStart;
    vec3 e = aEnd;
    if (aIndex == uCut) e = s + (e - s) * uFrac;
    vec3 d = e - s;
    float len = length(d);
    vec3 dir = len > 1e-5 ? d / len : vec3(1.0, 0.0, 0.0);
    vec3 side = cross(dir, vec3(0.0, 0.0, 1.0));
    if (length(side) < 1e-3) side = vec3(1.0, 0.0, 0.0);
    side = normalize(side);
    vec3 up = normalize(cross(side, dir));
    float w = aSize.x * 0.5;
    float h = aSize.y * 0.5;
    // Querschnitt: gedrückte Ellipse, Oberkante auf Düsenhöhe.
    // Enden als Kuppel (aCap 0..1) statt verlängerter Röhre: aufeinanderfolgende Bahnen
    // überlappen dadurch nie mit deckungsgleichen Flächen, das verhindert Flackern (Z-Fighting).
    float sgn = position.x * 2.0 - 1.0;
    float ring = sqrt(max(0.0, 1.0 - aCap * aCap));
    vec3 center = mix(s, e, position.x) - up * h;
    vec3 p = center + side * position.y * w * ring + up * position.z * h * ring + dir * sgn * aCap * w;
    vec3 nr = side * position.y * h + up * position.z * w;
    nr = length(nr) > 1e-6 ? normalize(nr) : vec3(0.0);
    vec3 n = normalize(nr * ring + dir * sgn * aCap + vec3(0.0, 0.0, 1e-4));
    vLow = position.z * ring;
    vec4 mv = modelViewMatrix * vec4(p, 1.0);
    vNormal = normalize(normalMatrix * n);
    vView = -mv.xyz;
    gl_Position = projectionMatrix * mv;
  }
`;

const fragmentShader = /* glsl */ `
  varying vec3 vColor;
  varying vec3 vNormal;
  varying vec3 vView;
  varying float vLow;
  uniform vec3 uLightDir;
  uniform vec3 uLightDir2;

  void main() {
    vec3 n = normalize(vNormal);
    vec3 v = normalize(vView);
    if (dot(n, v) < 0.0) n = -n;
    vec3 l = normalize(uLightDir);
    vec3 l2 = normalize(uLightDir2);
    float diff = max(dot(n, l), 0.0);
    float diff2 = max(dot(n, l2), 0.0);
    // Rillen zwischen den Schichten: Unterseite der Bahn etwas dunkler
    float ao = mix(0.55, 1.0, smoothstep(-1.0, 0.35, vLow));
    vec3 hv = normalize(l + v);
    float spec = pow(max(dot(n, hv), 0.0), 40.0) * 0.35;
    float rim = pow(1.0 - max(dot(n, v), 0.0), 3.0) * 0.12;
    vec3 c = vColor * (0.28 + 0.62 * diff + 0.22 * diff2) * ao + (spec + rim) * ao;
    gl_FragColor = vec4(c, 1.0);
    #include <colorspace_fragment>
  }
`;

/** Detailstufe: Ecken im Querschnitt */
export type BeadQuality = 'high' | 'fast';

function buildProfile(quality: BeadQuality) {
  const N = quality === 'high' ? 10 : 4;
  // Superellipse: oben/unten flacher wie eine gedrückte Bahn
  const pts: [number, number][] = [];
  for (let k = 0; k < N; k++) {
    const a = (k / N) * Math.PI * 2 + (quality === 'fast' ? 0 : Math.PI / N);
    const c = Math.cos(a),
      sn = Math.sin(a);
    const ex = quality === 'high' ? 0.7 : 1;
    pts.push([Math.sign(c) * Math.abs(c) ** ex, Math.sign(sn) * Math.abs(sn) ** ex]);
  }
  const pos: number[] = [];
  const cap: number[] = [];
  const idx: number[] = [];
  const caps = quality === 'high' ? [0, 0.7] : [0];
  // je Ende: Ringe für aCap-Stufen, dann Spitze
  const perEnd = caps.length * N + 1;
  for (const t of [0, 1]) {
    for (const c of caps)
      for (const [y, z] of pts) {
        pos.push(t, y, z);
        cap.push(c);
      }
    pos.push(t, 0, 0);
    cap.push(1);
  }
  const ringIdx = (t: number, r: number, k: number) => t * perEnd + r * N + (k % N);
  // Röhre zwischen den Hauptringen
  for (let k = 0; k < N; k++) {
    const a = ringIdx(0, 0, k),
      b = ringIdx(0, 0, k + 1),
      c = ringIdx(1, 0, k + 1),
      d = ringIdx(1, 0, k);
    idx.push(a, d, c, a, c, b);
  }
  // Kuppeln
  for (const t of [0, 1]) {
    for (let r = 0; r < caps.length - 1; r++)
      for (let k = 0; k < N; k++) {
        const a = ringIdx(t, r, k),
          b = ringIdx(t, r, k + 1),
          c = ringIdx(t, r + 1, k + 1),
          d = ringIdx(t, r + 1, k);
        if (t === 0) idx.push(a, b, c, a, c, d);
        else idx.push(a, c, b, a, d, c);
      }
    const tip = t * perEnd + caps.length * N;
    const last = caps.length - 1;
    for (let k = 0; k < N; k++) {
      const a = ringIdx(t, last, k),
        b = ringIdx(t, last, k + 1);
      if (t === 0) idx.push(a, b, tip);
      else idx.push(a, tip, b);
    }
  }
  return { pos, cap, idx };
}

/** Extrusionen als GPU-Instanzen: eine Instanz je Bahnsegment, Fortschritt über Uniforms */
export class BeadMesh {
  readonly mesh: THREE.Mesh;
  readonly material: THREE.ShaderMaterial;
  readonly geometry: THREE.InstancedBufferGeometry;
  readonly color: THREE.InstancedBufferAttribute;
  readonly count: number;

  constructor(start: Float32Array, end: Float32Array, size: Float32Array, layer: Float32Array, quality: BeadQuality = 'high') {
    const count = layer.length;
    this.count = count;
    const g = new THREE.InstancedBufferGeometry();
    const prof = buildProfile(quality);
    g.setAttribute('position', new THREE.Float32BufferAttribute(prof.pos, 3));
    g.setAttribute('aCap', new THREE.Float32BufferAttribute(prof.cap, 1));
    g.setIndex(prof.idx);
    g.setAttribute('aStart', new THREE.InstancedBufferAttribute(start, 3));
    g.setAttribute('aEnd', new THREE.InstancedBufferAttribute(end, 3));
    g.setAttribute('aSize', new THREE.InstancedBufferAttribute(size, 2));
    g.setAttribute('aLayer', new THREE.InstancedBufferAttribute(layer, 1));
    const index = new Float32Array(count);
    for (let i = 0; i < count; i++) index[i] = i;
    g.setAttribute('aIndex', new THREE.InstancedBufferAttribute(index, 1));
    this.color = new THREE.InstancedBufferAttribute(new Uint8Array(count * 3), 3, true);
    this.color.setUsage(THREE.DynamicDrawUsage);
    g.setAttribute('aColor', this.color);
    g.instanceCount = count;
    this.geometry = g;
    this.material = new THREE.ShaderMaterial({
      vertexShader,
      fragmentShader,
      uniforms: {
        uCut: { value: count },
        uFrac: { value: 1 },
        uMinLayer: { value: 0 },
        uMaxLayer: { value: 1e9 },
        uZClip: { value: 1e9 },
        uLightDir: { value: new THREE.Vector3(0.4, 0.8, 0.5) },
        uLightDir2: { value: new THREE.Vector3(-0.6, 0.2, 0.4) },
      },
      side: THREE.DoubleSide,
    });
    this.mesh = new THREE.Mesh(g, this.material);
    this.mesh.frustumCulled = false;
  }

  /** Bis zu welcher Instanz gedruckt ist; die Instanz `cut` wird zu `frac` gezeigt */
  setProgress(cut: number, frac: number) {
    this.material.uniforms.uCut.value = cut;
    this.material.uniforms.uFrac.value = frac;
    this.geometry.instanceCount = Math.min(this.count, Math.max(0, cut + 1));
  }

  setLayerRange(min: number, max: number) {
    this.material.uniforms.uMinLayer.value = min;
    this.material.uniforms.uMaxLayer.value = max;
  }

  setColors(rgb: Uint8Array) {
    (this.color.array as Uint8Array).set(rgb);
    this.color.needsUpdate = true;
  }

  dispose() {
    this.geometry.dispose();
    this.material.dispose();
  }
}
