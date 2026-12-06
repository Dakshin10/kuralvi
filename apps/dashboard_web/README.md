# Kuralvi Web Dashboard (`apps/dashboard_web`)

React 19 + TypeScript 5 + Vite 6 + Tailwind CSS v4 dashboard for SHG Leaders, Approvers, and JanAI Café Operators.

## Stack
- **UI & Styling**: React 19, TypeScript (strict), Tailwind CSS v4, Lucide icons, bundled `@fontsource/noto-sans-tamil`, `@fontsource/noto-sans`, and `@fontsource/baloo-thambi-2`
- **State, Data & Tables**: React Router v7, TanStack Query v5 (15s polling on `/v1/dashboard/summary`), TanStack Table v8
- **Charts**: Recharts
- **Domain Maths**: Integer-paise formatting & deterministic costing in `src/domain/money.ts`

## Local Development

```bash
cd apps/dashboard_web
npm install
npm run dev       # starts on http://localhost:3000
```

## Checks

```bash
npm run typecheck
npm run lint
npm test
npm run build
```
