import * as THREE from 'three';

const vertexShader = /* glsl */ `
  attribute vec3 aStart;
  attribute vec3 aEnd;
  attribute vec2 aSize;
  attribute vec3 aColor;
  attribute float aLayer;
  attribute float aIndex;
  uniform float uCut;
  uniform float uFrac;
  uniform float uMinLayer;
  uniform float uMaxLayer;
  uniform float uZClip;
  varying vec3 vColor;
  varying vec3 vNormal;
  varying vec3 vView;
  varying float vDim;

  void main() {
    vColor = aColor;
    vDim = aLayer < uMinLayer ? 0.0 : 1.0;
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
    // position.x = 0/1 entlang der Bahn, position.yz = Querschnitt (Raute, wirkt mit glatten Normalen rund)
    vec3 p = mix(s, e, position.x)
      + dir * (position.x * 2.0 - 1.0) * min(w * 0.6, len * 0.5 + w * 0.3)
      + side * position.y * w
      + up * (position.z * h - h);
    vec3 n = normalize(side * position.y * h + up * position.z * w);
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
  varying float vDim;
  uniform vec3 uLightDir;

  void main() {
    vec3 n = normalize(vNormal);
    if (!gl_FrontFacing) n = -n;
    vec3 l = normalize(uLightDir);
    float diff = max(dot(n, l), 0.0);
    float hemi = 0.5 + 0.5 * n.y;
    vec3 v = normalize(vView);
    float spec = pow(max(dot(reflect(-l, n), v), 0.0), 24.0) * 0.25;
    vec3 c = vColor * (0.35 + 0.35 * hemi + 0.55 * diff) + spec;
    gl_FragColor = vec4(c, 1.0);
    #include <colorspace_fragment>
  }
`;

/** Extrusionen als GPU-Instanzen: eine Instanz je Bahnsegment, Fortschritt über Uniforms */
export class BeadMesh {
  readonly mesh: THREE.Mesh;
  readonly material: THREE.ShaderMaterial;
  readonly geometry: THREE.InstancedBufferGeometry;
  readonly color: THREE.InstancedBufferAttribute;
  readonly count: number;

  constructor(start: Float32Array, end: Float32Array, size: Float32Array, layer: Float32Array) {
    const count = layer.length;
    this.count = count;
    const g = new THREE.InstancedBufferGeometry();
    // 2 Enden × 4 Querschnittspunkte
    const ring = [
      [0, -1, 0],
      [0, 0, 1],
      [0, 1, 0],
      [0, 0, -1],
    ];
    const verts: number[] = [];
    for (const t of [0, 1]) for (const [, u, v] of ring) verts.push(t, u, v);
    const idx: number[] = [];
    for (let k = 0; k < 4; k++) {
      const a = k,
        b = (k + 1) % 4;
      idx.push(a, b, 4 + b, a, 4 + b, 4 + a);
    }
    // Endkappen
    idx.push(0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7);
    g.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
    g.setIndex(idx);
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
