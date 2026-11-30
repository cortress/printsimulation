import { defineConfig } from 'vitest/config';

// GitHub Pages liefert die Seite unter /printsimulation/ aus.
export default defineConfig({
  base: '/printsimulation/',
  // three.js allein ist ca. 600 kB groß
  build: { chunkSizeWarningLimit: 800 },
  test: {
    include: ['src/**/*.test.ts'],
  },
});
