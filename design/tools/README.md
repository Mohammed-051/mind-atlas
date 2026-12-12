# shot.mjs

Renders a local HTML mockup in headless Chrome at a true phone viewport (DevTools `Emulation.setDeviceMetricsOverride`), saves a PNG, and can run a mechanical audit. No npm packages. Needs Node 22+ and Chrome.

```
node shot.mjs <input.html|http(s) URL> <out.png> [--w 412] [--h 915] [--dpr 2] [--full] [--motion] [--wait 400] [--audit <out.json>]
node shot.mjs --selftest
```

- Chrome path: `CHROME` env var, else `C:/Program Files/Google/Chrome/Application/chrome.exe`.
- Dark colour scheme is always emulated. Reduced motion is emulated unless `--motion`.
- `--full` captures the whole document height. `--wait` is extra milliseconds after load and `document.fonts.ready`.
- Pages need `<meta name="viewport" content="width=device-width, initial-scale=1">`. Without it, mobile emulation lays the page out at 980 px.
- `--audit` JSON keys: `viewport`, `fonts`, `horizontalOverflow`, `clippedText`, `contrast` (failures only), `tapTargets` (< 48 px), `unnamedControls`, `images` (no alt).
- Contrast `approx: true` means a gradient or image sat behind the text, so the ratio uses the first gradient colour stop.
- Ignored by the audit: ancestor `opacity`, transforms, pseudo-elements, text shadows.
- Parallel runs are safe (each gets its own temp profile and a free debugging port). Chrome and the profile are removed on exit, also on errors.
- Exit code 1 with a one-line reason on failure.
