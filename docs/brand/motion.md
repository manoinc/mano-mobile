# Motion

A few curves and a handful of durations, taken from the landing site so timing feels
the same everywhere. In code they are `ManoMotion.*`.

## Curves

| Token | Curve | Use |
|---|---|---|
| `ManoMotion.entrance` | `cubic-bezier(0.23, 1, 0.32, 1)` | Anything **arriving**: fast start, long settle |
| `ManoMotion.travel` | `cubic-bezier(0.77, 0, 0.175, 1)` | Anything already on screen **going somewhere else**: slow, fast, slow |
| `ManoMotion.exit` | ease-in cubic | Anything **leaving** |

## Durations

| Token | ms | Use |
|---|---|---|
| `quick` | 160 | A border taking focus, a chevron turning, a chip selecting |
| `normal` | 200 | A press, a fade, a notice appearing |
| `sheet` | 320 | A sheet climbing into place |
| `opening` | 1150 | The cold-start sequence, [*La puerta*](../design/splash-directions.md#1-la-puerta-recommended) |
| `openingReplay` | 200 | The fade that replaces it under reduced motion |

## Rules

- **Motion explains where things come from.** Steps slide in the direction you
  are going (`ManoStepTransition`); sheets rise from the bottom.
- **Press feedback is a small scale-down** (`ManoPressScale`), not a ripple splash.
- **Respect reduced motion.** When the system asks for less motion, sheets
  appear without climbing.
- **Loading is a skeleton.** `ManoSkeleton` pulses its opacity softly
  (`ManoMotion.skeleton`). With reduced motion it sits still. The animated `m`
  is kept for the splash only.
