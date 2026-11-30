import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Local development keeps the exam's /outil_marie/ path. The Pages workflow
// overrides this with the repository path, /ExamOutilMarie/.
const base = process.env.VITE_BASE_PATH || "/outil_marie/";

export default defineConfig({
  base,
  plugins: [react()],
  build: {
    rollupOptions: {
      onwarn(warning, warn) {
        if (warning.code === "INEFFECTIVE_DYNAMIC_IMPORT") return;
        warn(warning);
      }
    }
  }
});
