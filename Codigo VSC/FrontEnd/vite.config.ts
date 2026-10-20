import { defineConfig } from "vitest/config";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      "/api": {
        target: process.env.CADISA_API_TARGET ?? "https://localhost:7043",
        changeOrigin: true,
        secure: false,
      },
      "/health": {
        target: process.env.CADISA_API_TARGET ?? "https://localhost:7043",
        changeOrigin: true,
        secure: false,
      },
    },
  },
  test: {
    environment: "jsdom",
    setupFiles: "./src/test/setup.ts",
  },
});
