import { resolve } from "node:path";
import { defineConfig } from "vite";

export default defineConfig({
  build: {
    rollupOptions: {
      input: {
        main: resolve(import.meta.dirname, "index.html"),
        marmitarias: resolve(import.meta.dirname, "marmitarias/index.html"),
      },
    },
  },
});
