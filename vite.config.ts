import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { TanStackRouterVite } from "@tanstack/router-plugin/vite";
import tailwindcss from "@tailwindcss/vite";
import tsconfigPaths from "vite-tsconfig-paths";

export default defineConfig({
  plugins: [
    TanStackRouterVite({
      routesDirectory: "src/routes",
      generatedRouteTree: "src/routeTree.gen.ts",
    }),
    react(),
    tailwindcss(),
    tsconfigPaths(),
  ],
  build: {
    outDir: "dist",
    // APK menor e mais rápido
    target: "es2015",
    minify: "esbuild",
    cssMinify: true,
    // Dividir em chunks para carregamento mais rápido
    rollupOptions: {
      output: {
        manualChunks: {
          // React separado — fica em cache
          "vendor-react": ["react", "react-dom"],
          // Router separado
          "vendor-router": ["@tanstack/react-router"],
          // Supabase separado (pesado)
          "vendor-supabase": ["@supabase/supabase-js"],
          // UI components
          "vendor-ui": ["@radix-ui/react-dialog", "@radix-ui/react-select", "@radix-ui/react-tabs"],
        },
        // Nomes de chunk legíveis
        chunkFileNames: "assets/[name]-[hash].js",
        entryFileNames: "assets/[name]-[hash].js",
        assetFileNames: "assets/[name]-[hash].[ext]",
      },
    },
  },
  // Otimizações de dev
  server: {
    port: 3000,
    host: true,
  },
  // Resolve @ alias
  resolve: {
    alias: {
      "@": "/src",
    },
  },
});
