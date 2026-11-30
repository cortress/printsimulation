# printsimulation

Simulation von G-Code für Bambu-Lab-Drucker (A1, X1C, H2D, X2D) als 3D-Animation im Browser.

- Plan: [docs/PLAN.md](docs/PLAN.md)
- Online: https://cortress.github.io/printsimulation/ (nach dem ersten Deploy)

## Entwickeln

```bash
npm install
npm run dev      # lokaler Server
npm test         # Tests mit den Ausschnitten in test/fixtures
npm run lint
npm run build    # Ausgabe in dist/
```

Neue Test-Ausschnitte aus einer entpackten `.gcode.3mf`:

```bash
node scripts/make-fixtures.mjs <Metadata/plate_1.gcode> test/fixtures/<drucker>/<name>.gcode
```

Die vollständigen Originaldateien bleiben lokal und kommen nicht ins Repo.

## Lizenz

AGPL-3.0 (siehe [LICENSE](LICENSE)).
