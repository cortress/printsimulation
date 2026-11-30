import * as THREE from 'three';
import type { PrinterProfile } from '../profiles/types';

/** Farben für die Düsenbereiche */
export const NOZZLE_COLORS = [0x00ae42, 0x2f7df6];

/**
 * Baut Bett, Bauraum-Rahmen und die Bereiche je Düse als Three.js-Gruppe.
 * Koordinaten: G-Code X → three X, G-Code Y → three -Z, G-Code Z → three Y.
 */
export function createBuildVolume(profile: PrinterProfile): THREE.Group {
  const group = new THREE.Group();
  const { x, y, z } = profile.buildVolume;

  // Bett
  const bed = new THREE.Mesh(
    new THREE.BoxGeometry(x, 2, y),
    new THREE.MeshStandardMaterial({ color: 0x3a3f47, roughness: 0.8, metalness: 0.2 }),
  );
  bed.position.set(x / 2, -1, -y / 2);
  bed.receiveShadow = true;
  group.add(bed);

  // Raster auf dem Bett (10 mm)
  const grid = new THREE.GridHelper(Math.max(x, y), Math.max(x, y) / 10, 0x6b7280, 0x4b5563);
  grid.position.set(x / 2, 0.05, -y / 2);
  grid.scale.set(x / Math.max(x, y), 1, y / Math.max(x, y));
  group.add(grid);

  // Gesamter Bauraum als Rahmen
  const frame = new THREE.LineSegments(
    new THREE.EdgesGeometry(new THREE.BoxGeometry(x, z, y)),
    new THREE.LineBasicMaterial({ color: 0x9aa3b2 }),
  );
  frame.position.set(x / 2, z / 2, -y / 2);
  group.add(frame);

  // Bereiche je Düse als halbtransparente Flächen knapp über dem Bett
  if (profile.nozzles.length > 1) {
    profile.nozzles.forEach((nozzle, i) => {
      const [x0, y0, x1, y1] = nozzle.area;
      const plane = new THREE.Mesh(
        new THREE.PlaneGeometry(x1 - x0, y1 - y0),
        new THREE.MeshBasicMaterial({
          color: NOZZLE_COLORS[i % NOZZLE_COLORS.length],
          transparent: true,
          opacity: 0.18,
          depthWrite: false,
        }),
      );
      plane.rotation.x = -Math.PI / 2;
      plane.position.set((x0 + x1) / 2, 0.2 + i * 0.1, -(y0 + y1) / 2);
      group.add(plane);

      const box = new THREE.LineSegments(
        new THREE.EdgesGeometry(new THREE.BoxGeometry(x1 - x0, nozzle.maxHeight, y1 - y0)),
        new THREE.LineBasicMaterial({ color: NOZZLE_COLORS[i % NOZZLE_COLORS.length] }),
      );
      box.position.set((x0 + x1) / 2, nozzle.maxHeight / 2, -(y0 + y1) / 2);
      group.add(box);
    });
  }

  // Sperrbereiche (z. B. Auswurf beim X1C) rot markieren
  for (const [x0, y0, x1, y1] of profile.excludeAreas) {
    const ex = new THREE.Mesh(
      new THREE.PlaneGeometry(x1 - x0, y1 - y0),
      new THREE.MeshBasicMaterial({ color: 0xd64545, transparent: true, opacity: 0.4 }),
    );
    ex.rotation.x = -Math.PI / 2;
    ex.position.set((x0 + x1) / 2, 0.3, -(y0 + y1) / 2);
    group.add(ex);
  }

  return group;
}
