import './style.css';
import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { PROFILES, profileById } from './profiles';
import type { PrinterProfile } from './profiles/types';
import { NOZZLE_COLORS, createBuildVolume } from './scene/buildVolume';

const viewport = document.querySelector<HTMLDivElement>('#viewport')!;
const select = document.querySelector<HTMLSelectElement>('#printer')!;
const info = document.querySelector<HTMLElement>('#info')!;

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(window.devicePixelRatio);
viewport.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(40, 1, 1, 5000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;

scene.add(new THREE.HemisphereLight(0xffffff, 0x444444, 1.2));
const sun = new THREE.DirectionalLight(0xffffff, 1.5);
sun.position.set(300, 500, 300);
scene.add(sun);

const dark = window.matchMedia('(prefers-color-scheme: dark)');
const applyBackground = () => {
  scene.background = new THREE.Color(dark.matches ? 0x14171c : 0xeef0f3);
};
applyBackground();
dark.addEventListener('change', applyBackground);

let current: THREE.Group | null = null;

function showPrinter(profile: PrinterProfile) {
  if (current) scene.remove(current);
  current = createBuildVolume(profile);
  scene.add(current);

  const { x, y, z } = profile.buildVolume;
  const center = new THREE.Vector3(x / 2, z / 3, -y / 2);
  controls.target.copy(center);
  camera.position.set(x * 1.1, z * 1.4, Math.max(x, y) * 1.6);
  controls.update();

  const nozzles = profile.nozzles
    .map((n, i) => {
      const color = `#${NOZZLE_COLORS[i % NOZZLE_COLORS.length].toString(16).padStart(6, '0')}`;
      const swatch = profile.nozzles.length > 1 ? `<span class="swatch" style="background:${color}"></span>` : '';
      return `<dt>${swatch}${n.name}</dt><dd>X ${n.area[0]}–${n.area[2]}, Höhe ${n.maxHeight} mm</dd>`;
    })
    .join('');

  info.innerHTML = `
    <h2>${profile.name}</h2>
    <dl>
      <dt>Bauraum</dt><dd>${x} × ${y} × ${z} mm</dd>
      <dt>Kinematik</dt><dd>${profile.kinematics === 'corexy' ? 'CoreXY' : 'Bettschubser'}</dd>
      <dt>Max. Tempo</dt><dd>${profile.maxSpeed} mm/s</dd>
      <dt>Max. Beschl.</dt><dd>${profile.maxAccel} mm/s²</dd>
      ${nozzles}
    </dl>
    <p class="note">${profile.notes}</p>
    <p class="note">Phase 0: nur Bauraum. G-Code laden folgt in Phase 1.</p>
  `;
}

for (const p of PROFILES) select.add(new Option(p.name, p.id));
select.addEventListener('change', () => {
  const p = profileById(select.value);
  if (p) showPrinter(p);
});
showPrinter(PROFILES[0]);

function resize() {
  const { clientWidth: w, clientHeight: h } = viewport;
  renderer.setSize(w, h, false);
  camera.aspect = w / Math.max(h, 1);
  camera.updateProjectionMatrix();
}
new ResizeObserver(resize).observe(viewport);
resize();

renderer.setAnimationLoop(() => {
  controls.update();
  renderer.render(scene, camera);
});
