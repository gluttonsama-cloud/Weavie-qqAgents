import type {Config} from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        paper: "#f7f4ee",
        ink: "#263028",
        muted: "#7a827b",
        sage: {
          50: "#edf4ec",
          100: "#dcebdd",
          300: "#a9c9aa",
          500: "#6f9a74",
          700: "#3f6546"
        }
      },
      boxShadow: {
        glass: "0 24px 80px rgba(45, 64, 51, 0.12)",
        hairline: "inset 0 0 0 1px rgba(255,255,255,0.55)"
      },
      fontFamily: {
        sans: [
          "Inter",
          "PingFang SC",
          "Microsoft YaHei",
          "Noto Sans SC",
          "system-ui",
          "sans-serif"
        ]
      }
    }
  },
  plugins: []
};

export default config;
