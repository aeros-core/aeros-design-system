---
"@aeros-core/tokens": minor
"@aeros-core/react": minor
---

Accent hues: eight categorical colours (`rose`, `orange`, `gold`, `moss`, `teal`, `iris`, `violet`, `magenta`), each with five roles (`solid`, `subtle`, `bg`, `border`, `text`) in light and dark. They say what a thing is or belongs to; status colours still say what state it is in, and the brand stays ink.

- Tokens: `--aeros-accent-<hue>-<role>` variables and `accent-<hue>-<role>` Tailwind colours; `check:contrast` covers every pair.
- Flutter: `AerosAccent`, `context.aerosAccents`, new `AerosIconTile` and `AerosDot`, and an `accent:` argument on `AerosBadge`, `AerosTag`, `AerosProgress`, `AerosCard` and `AerosEmptyState`.
- React components do not take an accent yet.
