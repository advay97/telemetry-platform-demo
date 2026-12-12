# Blueprint: an interactive, animated "field guide" site

> **Status:** Advay's saved version, cleaned and with his decisions added. The original had scenes that
> looked like they came from a client engagement; those were removed and replaced with neutral ones.
> Keep it that way: **nothing from any employer or client may appear in a guide, a data file or an example.**

## 0. Decisions for Advay's projects (read this first)

This blueprint is for two guides: the **telemetry-platform-demo** repo (Shadow AI Radar) and the **devbox** repo.

1. **Content rule.** The guide describes only what is in its own repo. Every fact comes from the repo's files.
   Example names in this file (Scorer, namespace app, Cloud project and so on) are placeholders. Planned things
   are shown as planned, never as done.
2. **Same look for both guides.** The dark theme, the extruded blob shapes and IBM Plex Sans and Mono (from
   Google Fonts, or a close font) are used for both. The current devbox guide (`docs/index.html`, live on
   GitHub Pages) has a different look (Bricolage Grotesque, light and dark). It is to be rebuilt in this style
   as its own task, after the telemetry repo is set up. Keep its facts and its generator and checklist ideas.
3. **When.** Build the telemetry guide when the project is done, from the finished repo. Do not guess facts
   before the system exists.
4. **Chapters.** Follow step 11: read the repo, propose 6 to 10 chapters and the pattern for each, then wait
   for Advay's answer before writing code. Starting ideas for telemetry, not decided: the moving parts (map);
   an event's journey (clean, flagged, blocked, with the scoring rules as a ladder); a deploy through ArgoCD
   (step player); the Terraform and Terragrunt layout; observability and the 2-second scoring goal; cost and
   same-day teardown.
5. **Where it lives.** This file is saved in the Claude Project "DevOps-Cloud-Github" and is copied into the
   telemetry repo as `docs/field-guide/BLUEPRINT.md` once the repo exists, so it is not lost and does not
   need to be attached again.
6. **Explain as we go.** Advay is learning from this. Build in small steps, say what each piece does, and
   wait for his OK.


Give this whole file to Claude in the project where you want a field guide. It describes a concept and how
to build it. It holds no content from any other project: all the content comes from the project it is used in.

---

## 1. The concept

A field guide is a single-page website that explains a technical system (infrastructure, an app's
architecture, a process, a pipeline) through **animated, clickable diagrams** instead of walls of text.

- About 6 to 10 **chapters**, each answering one question ("What are the parts?", "How does a request
  travel?", "What happens step by step when X runs?", "Who can do what?").
- Each chapter has a **scene** (an SVG diagram) beside a **sticky info panel** that explains whatever is
  selected or playing.
- Diagrams are **cartoon-like**: flat, colourful, "extruded" shapes with a slight gloss, and small
  characters (a request, a packet or a user drawn as a ball with eyes) that move through the system.
- Processes are **step players**: Play/Pause, Back, Next, a row of numbered step dots you can click, and the
  left and right arrow keys.
- All **facts live in one data file**. The code only draws. To update the guide, edit the data.
- **No framework, no npm, no build step** to view it: open `index.html` in a browser. It can be hosted on
  any static host (GitHub Pages and so on).
- Optional companion: a **PDF slide deck** of the same story for people who can't use the interactive
  version, rendered with headless Chrome (section 9).

## 2. Requirements

| Need | Detail |
|---|---|
| Browser | Any modern browser (uses CSS custom properties, `color-mix()`, `backdrop-filter`, SVG SMIL `<animateMotion>`) |
| Fonts | IBM Plex Sans (400, 500, 600, 700) and IBM Plex Mono (400, 600) from Google Fonts, with system fallbacks so it works offline. Plex is free and open source (SIL Open Font License), so it is fine to use in any project |
| Tools to build | None. Plain HTML, CSS and ES5/ES2015 JavaScript |
| Optional PDF | Node 18+ and Chrome/Chromium on the build machine (no npm packages) |
| Optional hosting | A static host. A CI job that copies the files (and builds the PDF) on push to `main` |
| Content | Facts taken from the project itself (code, configs, docs). Mark anything planned or not built yet as "planned", never as done |

## 3. File layout

```
docs/field-guide/
  index.html        page frame: <head>, fonts, ALL the CSS, nav bar, <main id="view">, two <script> tags
  data.js           window.GUIDE = { ... }  every fact, list and step. No logic.
  app.js            IIFE: drawing helpers, one render function per chapter, hash router
  assets/           (optional) your own logo or favicon
  README.md         what it is, how to open it, and a table: "a change to X -> update these keys in data.js"
  tools/build-site.mjs   (optional) copies the site and prints the slide deck to PDF
  manual/           (optional) slides/*.html, deck.css, deck.json (slide order)
```

`index.html` ends with:
```html
<div class="bar"><div class="bar-in"><a class="brand" href="#home">Your project name</a><nav class="nav" id="nav"></nav></div></div>
<main class="wrap"><div id="view"></div></main>
<script src="data.js" charset="utf-8"></script>
<script src="app.js" charset="utf-8"></script>
```

## 4. data.js: the content model

One global object. Define the chapters first, then one collection per diagram.

```js
window.GUIDE = {};
var GUIDE = window.GUIDE;

GUIDE.chapters = [
  { id: "parts",   n: 1, title: "The moving parts", blurb: "Every component and what it does. Click anything.", color: "#a56eff", icon: "parts" },
  { id: "traffic", n: 2, title: "A request's journey", blurb: "Follow one request hop by hop.", color: "#08bdba", icon: "route" },
  { id: "process", n: 3, title: "A deploy, step by step", blurb: "Every step, animated.", color: "#f1c21b", icon: "steps" }
  // ...
];

// Clickable components for a map
GUIDE.nodes = [ { id: "api", label: "API", sub: "10.0.1.4", zone: "app", color: "#33b1ff", x: 120, y: 80, w: 140, h: 56, what: "…", why: "…" } ];

// Journeys: a list of hops, each with a kind, text, and whether it passes
GUIDE.scenarios = [
  { title: "User -> API", verdict: "allow",            // allow | deny | planned
    hops: [ { k: "client", t: "Browser", s: "HTTPS", d: "Explanation shown in the panel" },
            { k: "gateway", t: "Gateway", s: "rule 100", d: "…", ok: true, ladder: { rows: "gwRules", hit: 2, title: "Gateway rules" } } ] }
];

// Step-by-step processes
GUIDE.phases = { prep: ["Prepare", "#08bdba"], run: ["Run", "#f1c21b"], clean: ["Clean up", "#fa4d56"] };
GUIDE.actors = { dev: { kind: "person", label: "Developer", color: "#ff7eb6" }, ci: { kind: "box", label: "CI", color: "#33b1ff" } };
GUIDE.steps = [
  { ph: "prep", title: "Checkout", actors: ["dev", "ci"], flows: [["dev", "ci"]], body: "What happens and why.", code: "pipelines/build.yml" }
];

// Timings for a timeline chart: [label, startMinute, durationMinutes, colour]
GUIDE.timing = [ ["Build", 0, 6, "#33b1ff"], ["Test", 6, 12, "#42be65"] ];
```

Rules:
- Every step carries a `code:` pointer to the file it comes from, shown as "Code: path" in the panel.
- Keep layout coordinates (x, y, w, h) in the data for maps, so moving a box is a data change.
- Keep the text plain and short: one idea per hop or step.

## 5. app.js: the engine

Wrap everything in an IIFE. Pieces to build:

**Basics**
- `esc(s)`: HTML-escape every string from data before putting it in markup.
- `RM = matchMedia("(prefers-reduced-motion: reduce)").matches`: skip motion when set.
- `shade(hex, f)`: lighten (f > 0) or darken (f < 0) a hex colour. Used for the extruded base and bodies.

**SVG drawing helpers (the look)**
- `defs()`: a `<linearGradient id="gloss">` from white at 28% opacity at the top to transparent at 55%, and an
  optional `feGaussianBlur` glow filter. Put it at the start of every scene SVG.
- `blob(x, y, w, h, color, rx)`: **three stacked rounded rects**: (1) `shade(color, -0.45)` shifted 5px
  down (the "extrusion"), (2) the face in `color`, (3) the same rect filled `url(#gloss)`. Every box, node and
  button in a scene uses this. It is the signature look.
- `eyes(cx, cy, r, mood)`: two white circles with dark pupils offset slightly to one side; `mood "x"` draws
  X-eyes (for a blocked or failed item). Put eyes on the moving "packet" ball and on people.
- `person(x, y, color)`: a circle head with eyes on a rounded-rect body in `shade(color, -0.25)`.
- `movingDot(pathD, dur, begin)`: a small light circle that starts at `opacity 0`, a `<set>` to 1 at `begin`,
  and `<animateMotion path=… repeatCount="indefinite">`. Hidden until it starts, so it never sits at (0,0).
- `icon(kind, color)`: small SVG icons for the chapter tiles.

**Chapter chrome**
- `chapterHead(id, introHtml)`: back link, eyebrow ("Chapter 3"), title, lead paragraph, from `GUIDE.chapters`.
- `chapterFoot(id)`: previous and next chapter links.
- `factsTable(rows)`: two-column key and value table for panels.
- `keyActivate(root, selector, fn)`: one delegated `click` listener, plus `keydown` Enter/Space for elements
  with `tabindex="0" role="button"`. Use it for every clickable SVG group, chip and tab.

**Router**
```js
var routes = { home: renderHome, parts: renderParts, traffic: renderTraffic, process: renderProcess };
var cleanup = null;
function route() {
  if (cleanup) { cleanup(); cleanup = null; }               // stop timers and key listeners of the old chapter
  var id = (location.hash || "#home").slice(1); if (!routes[id]) id = "home";
  cleanup = routes[id]() || null;                           // a render function may return its own cleanup
  view.classList.remove("enter"); void view.offsetWidth; view.classList.add("enter");   // replay the entry animation
  renderNav(id); window.scrollTo(0, 0);
}
window.addEventListener("hashchange", route); route();
```

**Pattern A: clickable map** (component chapter)
- Draw `GUIDE.nodes` as blobs grouped by zone (zones are big rounded outlines in the zone's colour).
- Clicking a node fills the side panel: title, what it is, why it is there, facts table.

**Pattern B: journey lane** (request or packet chapter)
- Chips across the top choose a scenario; each chip has a coloured dot: green allow, amber planned, red deny.
- A horizontal grey track; hops spaced evenly as blobs with a glyph and two text lines under them.
- The "packet" is a yellow ball with eyes. Moving to the next hop: a 650 ms `requestAnimationFrame` tween with
  ease-in-out on x and a hop arc on y (`y = base - sin(p * PI) * 26`). Add a `setTimeout` fallback that snaps
  it to the end, so a background tab never leaves it halfway.
- After each hop a small badge appears: green tick or red cross. Once a hop fails, the ball turns red with
  X-eyes and dims to 45% opacity for the rest of the trip. The last hop shows a verdict:
  "Delivered" / "Planned: not built yet" / "Never delivered".
- Side panel: the hop's explanation, plus a **rule ladder** when the hop is a rule-checking point: the
  ordered rule list with rows before the hit marked "no match", the hit row highlighted "match", the rest dim.
- Controls: Restart, Back, Play/Pause (`setInterval` about 2.6 s per hop), Next; clicking a hop jumps there.

**Pattern C: step player** (process chapter)
- A row of round numbered step buttons, outlined in their phase colour (`--pc`); done steps are tinted
  (`color-mix(in srgb, var(--pc) 35%, transparent)`), the current one filled and scaled 1.12.
- Each step redraws the whole scene SVG: actors not in this step at 32% opacity, active ones at 100% with a
  white outline; data flows between actors as **dashed lines that march** (`stroke-dasharray` plus an
  animated `stroke-dashoffset`), with labels that rise in one after another.
- Things being created pulse, arriving things fly in, removed things shrink and fade (section 6 keyframes).
- Play advances every 6 to 7 s; Back and Next; arrow keys (ignore them while focus is in an input).
  Return a cleanup that clears the interval and removes the keydown listener.
- Under the player, **tabs**: for example "How to run it" (cards with a command and a Copy button: use
  `navigator.clipboard.writeText`, fall back to selecting the text), "How long it takes" (a timeline built
  from `GUIDE.timing` with absolutely positioned bars as % of the max and a tick axis every 30 units),
  "What can fail", "Who does what".

**Pattern D: comparison or matrix** (who can reach or do what): a grid table whose cells are coloured
pills; clicking a row or cell explains it in the panel.

## 6. index.html: the look (CSS)

**Design tokens** (one dark theme). Use these values exactly: they are the palette and fonts of the original guide.
```css
:root {
  color-scheme: dark;
  --bg: #161616; --bg2: #1c1c1c; --card: #262626; --card2: #393939; --line: #525252;
  --ink: #f4f4f4; --muted: #c6c6c6; --dim: #a8a8a8; --deep: #161616;
  --sun: #f1c21b; --rose: #fa4d56; --teal: #08bdba; --sky: #33b1ff; --violet: #a56eff; --lime: #42be65; --orange: #ff832b;
  --accent: #0f62fe; --accent-press: #002d9c; --link: #78a9ff;
  --f-display: "IBM Plex Sans", "Helvetica Neue", Arial, sans-serif;
  --f-body: "IBM Plex Sans", "Helvetica Neue", Arial, sans-serif;
  --f-mono: "IBM Plex Mono", ui-monospace, SFMono-Regular, Menlo, monospace;
  --r: 18px;
}
```
Load the fonts in `<head>`:
```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600;700&family=IBM+Plex+Mono:wght@400;600&display=swap">
```
Type: body 16px / 1.55 in `--f-body`; headings weight 600, line-height 1.15, `h1 clamp(2rem, 4.4vw, 3.4rem)`,
`h2 clamp(1.4rem, 2.4vw, 1.9rem)`, `h3 1.22rem`; code in `--f-mono` at .86em on `rgba(255,255,255,.07)`.
Text colours: `--ink #f4f4f4` for headings, `--muted #c6c6c6` for body, `--dim #a8a8a8` for small print,
`#e0e0e0` for lead paragraphs, `--sun #f1c21b` for eyebrows, `--link #78a9ff` for links, `#161616` on bright blobs.
Slides (optional PDF) use extra greys `--pink #ff7eb6` and `--ice #82cfff` as well.

**No branding**: no company logo, no company name in the nav or footer, no "powered by" line. The nav brand is
just the project name in `--f-display` 600. Do not add any logo image unless the project has its own.

Each chapter's colour is passed to its elements as a custom property (`style="--cc:#08bdba"`), and the CSS
uses `var(--cc)` for borders, eyebrows and icons. One rule set, every chapter coloured.

**Signature styles**
- **Solid offset shadows, no blur**: cards `box-shadow: 0 6px 0 rgba(0,0,0,.28)`; buttons
  `box-shadow: 0 4px 0 var(--accent-press)`, and on `:active` `transform: translateY(2px)` with a 2px shadow,
  so buttons press down.
- Pills everywhere: `border-radius: 999px` for buttons, chips and nav items.
- Home tiles: rounded 24px cards, lift 4px on hover, with a big faint circle in the chapter colour peeking out
  of the top-right corner (`::after`, 140px circle, opacity .12).
- Sticky nav: `position: sticky; background: rgba(22,22,22,.94); backdrop-filter: blur(10px)`; chapter pills
  with a small numbered circle in the chapter colour; the current one outlined in it.
- Eyebrows: small, uppercase, letter-spacing .1em, accent yellow.
- Headings: `clamp()` sizes and `text-wrap: balance`.
- Layout: `.split { display: grid; grid-template-columns: minmax(0,1fr) minmax(280px,380px); }`. The scene
  is in a dark rounded "stage" box and the panel is sticky beside it. Wide SVGs sit in `.scroll-x` with a
  `min-width` so they scroll on phones instead of shrinking to nothing.
- Breakpoints around 1250, 1100, 900 and 560px: the split becomes one column, tiles go 4 -> 2 -> 1.

**Motion** (all staggered with a `--d` index set inline on each element):
```css
#view.enter > * { animation: rise .5s cubic-bezier(.2,.8,.2,1) both; }
#view.enter > *:nth-child(2) { animation-delay: .05s; } /* …3: .1s, 4: .15s */
@keyframes rise   { from { opacity: .001; transform: translateY(14px); } to { opacity: 1; transform: none; } }
.flow { stroke-dasharray: 10 8; animation: dash 1s linear infinite; }
@keyframes dash   { to { stroke-dashoffset: -18; } }
.creating { animation: pulse 1.4s ease-in-out infinite; animation-delay: calc(var(--d) * .1s); }
@keyframes pulse  { 50% { opacity: .45; } }
.arrive { animation: fly .6s cubic-bezier(.2,.8,.2,1) both; animation-delay: calc(var(--d) * .07s); }
@keyframes fly    { from { opacity: 0; transform: translate(160px, -40px); } to { opacity: 1; transform: none; } }
.vanish { animation: vanish 1.2s both; animation-delay: calc(var(--d) * .1s); }
@keyframes vanish { to { opacity: 0; transform: translateY(-14px) scale(.6); } }
.progress { transform-box: fill-box; transform-origin: left; animation: fill var(--dur) ease-in-out infinite; }
@keyframes fill   { 0% { transform: scaleX(.02); } 85%, 100% { transform: scaleX(1); } }
.halo { transform-box: fill-box; transform-origin: center; animation: halo 1.6s ease-in-out infinite; }
@keyframes halo   { 50% { transform: scale(1.18); opacity: .1; } }
@media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }
```
Use `transform-box: fill-box` on anything inside an SVG that scales or fills, so it scales around itself.

## 6b. The home page (hero, facts, illustration, menu)

This is the page people see first; build it to look like this.

**Nav bar** (sticky, `rgba(22,22,22,.94)` with `backdrop-filter: blur(10px)`, 1px `#525252` bottom border):
project name on the left (`--f-display` 600, white), then a blue pill **Menu** link (`background #0f62fe`,
white text, links to `#home`), then one pill per chapter: a 20px circle in the chapter colour holding the
chapter number in `#161616` weight 800, then the title in `#c6c6c6` weight 700. The pills wrap to a second
row on narrower screens. Current chapter: white text and a 1px border in its colour.

**Chapter colour sequence** (use in this order; it is what makes the menu look like a rainbow of dots):

| # | Colour | | # | Colour |
|---|---|---|---|---|
| 1 | `#a56eff` purple | | 6 | `#82cfff` ice blue |
| 2 | `#08bdba` teal | | 7 | `#ff7eb6` pink |
| 3 | `#fa4d56` red | | 8 | `#f1c21b` yellow |
| 4 | `#f1c21b` yellow | | 9 | `#42be65` green |
| 5 | `#33b1ff` cyan | | 10 | `#ff832b` orange |

**Hero**: `display: grid; grid-template-columns: minmax(0,1fr) minmax(0,1.05fr); gap: 32px; align-items: center`.
- Left column, top to bottom, `gap: 18px`:
  1. Eyebrow in yellow `#f1c21b`, uppercase, `letter-spacing: .1em`, .82rem, weight 600 ("WHAT THIS GUIDE IS FOR").
  2. `h1`, white, weight 600, `clamp(2rem, 4.4vw, 3.4rem)`, `letter-spacing: -.01em`: "How <system> works".
  3. Lead paragraph, `#e0e0e0`, 1.12rem, `max-width: 68ch`: two or three sentences on what the system is and
     what the guide walks through.
  4. **Facts grid** (`.glance`): 2 columns, `gap: 10px`, six cards. Each card: `background rgba(255,255,255,.05)`,
     1px `#525252` border, `border-radius: 14px`, `padding: 10px 14px`, text `#e0e0e0` .93rem; a label above in
     yellow, uppercase, .78rem, weight 600, `letter-spacing: .08em` (PURPOSE, RUNS ON, SIZE, TOOLS, STATUS, …).
     Data: `GUIDE.facts = [["Purpose", "…"], …]`.
  5. (Optional) a full-width blue button: `#0f62fe`, white, pill radius, `box-shadow: 0 4px 0 #002d9c`
     ("Download the guide (PDF) ↓"), shown only when the PDF exists.
- Right column: the **hero illustration** (below), `width: 100%; height: auto`.

**Hero illustration recipe** (`viewBox="0 0 640 420"`). This is a neutral layout: things come in from the left,
a platform in the middle and right does the work, and a side element shows something separate. Rename every
label to match the project the guide is for. Never reuse scenes or names from another project.
- **Sources** (left): a stack of three rounded cards drawn with `blob()` in orange `#ff832b`, each with a small
  lighter tint `#ffd9be` strip and two or three 6px "window" squares in `#fff2e8`. Label under the stack in
  white 17px weight 600, subtitle `#e0e0e0`.
- **Flows**: two curved paths (cubic Béziers, one arching up, one sagging down) from the sources to the
  platform, yellow `#f1c21b`, stroke 7, round caps, opacity .85. Small labels beside each in `#e0e0e0` 12.5px
  weight 700.
- **Travelling dots**: three dots per flow, `fill #fcf4d6`, r=5, using `movingDot(path, 3.4s or 3.8s,
  begin = i * 1.1s)`, so a stream of light moves along the flow. Skip them under reduced motion.
- **Platform** (right): a large `blob()` panel about 220×150, rx 28, in purple `#a56eff`. On it, a row of four
  small rounded chips in teal `#08bdba`, yellow `#f1c21b`, cyan `#33b1ff` and pink `#ff7eb6`, and a bar under
  them in `#8a3ffc`. A **red shield** (`#fa4d56`, with a `#ffd7d9` line down the middle) on its left edge, where
  the flows arrive (use it for the first check, such as a policy or scoring step). Label below in white 17px
  weight 600, subtitle `#e0e0e0`.
- **Side bubble** (bottom right): a circle r=44 filled `#3ddbd9` at opacity .14, with a dashed `#3ddbd9` outline
  (`stroke-dasharray="6 6"`, stroke 2.5) and a small teal blob inside; a label to its left. Use it for anything
  local, sandboxed or separate (for example a local test cluster).
- Text classes: `.art-t` (17px 600, dark, on bright shapes), `.art-t2` (17px 600, white), `.art-s`
  (12.5px 700, `#e0e0e0`).

**Below the hero**: "Pick a chapter", a 4-column grid of tiles (24px radius, `#262626`, solid shadow
`0 6px 0 rgba(0,0,0,.28)`, a 140px circle in the chapter colour at opacity .12 peeking from the top-right
corner, an icon, "CHAPTER n" in the chapter colour, title, blurb in `#c6c6c6`, "Open →" in the chapter colour;
hover lifts 4px and turns `#393939`). Then a dashed-border "Where this comes from" box listing the sources
(the repo's own files).
On screens under 900px the hero becomes one column, and under 560px the tiles and facts become one column.

## 6c. The "moving parts" architecture map (chapter 1)

A clickable architecture diagram: everything in the system on one canvas, with live traffic flowing through
it, a filter row above it and an explanation panel beside it.

**Page layout**
- A row of filter chips above the map: **Everything** (selected: blue `#0f62fe`, white text, pill) then one
  chip per "owner" or category, each with a 10px coloured dot (for example "Created by Terraform" purple
  `#a56eff`, "Deployed by ArgoCD" teal `#08bdba`, "Built by CI" green `#42be65`, "Local only" aqua `#3ddbd9`).
  Unselected chips: `#262626`, 1px `#525252` border, `#c6c6c6` text, weight 700.
- `.split`: the map in a dark stage box (`rgba(0,0,0,.25)`, 1px `#525252` border, radius 24px, padding 12px)
  and the sticky panel on the right (`#262626`, radius 22px, padding 20px, solid shadow `0 6px 0 rgba(0,0,0,.28)`).
- The SVG: `viewBox="0 0 1400 860"`, `width: 100%; min-width: 760px` inside a horizontal scroller.
- Under the map: a band of three cards ("three tools, three jobs" or similar), each with a coloured top border.

**Three layers, drawn in this order** (later ones sit on top)

1. **Regions** (the big outlines: a cloud project, a cluster, a laptop). `GUIDE.regions = [{ id, x, y, w, h,
   label, sub, color, dashed }]`. Rounded rect rx 26, fill = colour at `fill-opacity .07`, stroke = colour at
   2.5px; `stroke-dasharray="10 8"` when `dashed` (for local, temporary or isolated areas). Label top-left in
   the region's colour (`.rt` 17px 600), subtitle under it (`.rs` 12px 700, `#c6c6c6`).
2. **Containers** (the translucent boxes: namespaces, networks, groups). Nodes with `container: true`. Rect rx
   16, fill = colour at `fill-opacity .14`, stroke = colour at opacity .8, 2px. Label top-left in
   `shade(color, .35)` (a lighter tint, `.ct` 15px 600), subtitle in mono (`.cs` 11px, `#c6c6c6`).
   Containers are clickable too.
3. **Things that run** (services, jobs, databases). Solid `blob()` shapes (rx 14, or rx 10 for small "chip"
   nodes inside a container) with centred text in dark `#161616`: label (`.nl` 15px 600, or `.nlc` 13.5px for
   chips), subtitle (`.ns` 11.5px 700, `#262626`), and optional extra lines in mono (`.ns.ex` 10.5px) for
   resource names. Lines are vertically centred: `top = cy - (lines - 1) * lineHeight / 2 + 5`, line height
   17 (15 for chips).
   - One special "not built yet" node style: `#393939` fill, dashed teal `#3ddbd9` outline, teal text
     `#9ef0f0`, instead of a blob. Use it for anything planned.
   - External services along the top (repo host, CI, cloud API, registry): blobs in light grey `#e0e0e0` with
     dark text, so they read as "outside the system".

**Colour roles** (one colour per kind of thing, used for regions, containers and nodes alike). Example mapping
for a platform project; change the names, keep one colour per role:

| Role | Colour | | Role | Colour |
|---|---|---|---|---|
| Sources / clients / events in | `#ff832b` orange | | Workloads / CI runners | `#42be65` / `#6fdc8c` green |
| Queues / streams / transport | `#f1c21b` yellow | | Storage / registries | `#d4bbff` lavender |
| Policy / scoring / security checks | `#fa4d56` red | | Backups / archives | `#ff7eb6` pink |
| Core services / main network | `#a56eff` purple | | Users / dashboards | `#78a9ff` blue |
| Pipelines / data movement | `#08bdba` teal | | Local / sandbox / planned | `#3ddbd9` aqua |
| Cluster management (GitOps) | `#33b1ff` cyan | | Names / DNS / config | `#82cfff` ice blue |
| Entry points / ingress | `#ffb784` peach | | External services | `#e0e0e0` light grey |

Keep them in data: `GUIDE.c = { src: "#ff832b", queue: "#f1c21b", policy: "#fa4d56", … }`.

**The "moving" parts** (what makes it feel alive)
- **Traffic paths**: the main flow (for example from the sources through the queue into the scorer) as solid
  yellow `#f1c21b` paths, 4px, round caps, opacity .7, drawn as short smooth Bézier segments between boxes
  (`M x1 y1 C midX y1 midX y2 x2 y2`).
- **Traffic dots**: over each full route, three `movingDot()`s (4 s per lap, begin `k * 1.33 + i * .6`) so a
  steady stream of light `#fcf4d6` dots flows along it and visibly reaches the first check first. Off under
  reduced motion.
- **Control links**: dotted curves (`stroke-dasharray="3 7"`, 2.5px): green `#42be65` at .7 from the CI
  service to its runners, light grey `#e0e0e0` at .55 from the cloud API to what it manages, with a small
  label on it ("API only, not traffic").
- **Separation badge**: where two areas deliberately do not connect (for example a local cluster and the
  cloud one), a 13px circle `#393939` with an aqua `#3ddbd9` ring and a red `#fa4d56` X on the gap.

**Interaction**
- Every node and container: `<g class="node" data-id="…" data-own="…" tabindex="0" role="button" aria-label="…">`,
  wired with `keyActivate(map, ".node", …)`.
- CSS:
  ```css
  .node { cursor: pointer; transition: opacity .25s, transform .2s; }
  .node:hover > rect:nth-child(2), .node:focus-visible > rect:nth-child(2) { filter: brightness(1.1); }
  .node:focus { outline: none; }
  .node:focus-visible > rect:first-child { stroke: var(--sun); stroke-width: 3; }
  .node.sel > rect:nth-child(2) { stroke: #fff; stroke-width: 3; }   /* selected: white outline on the face */
  .node.cont.sel > rect { stroke: #fff; stroke-width: 3; }
  .node.dim { opacity: .18; }                                         /* filtered out */
  ```
- **Filter chips**: clicking one sets `.dim` on every node whose `data-own` differs; "Everything" clears it.
- **Panel when nothing is selected**: eyebrow "HOW TO READ THE MAP" (yellow), heading "Click a box", then a
  legend in words: "Big outlines are places things run. Translucent boxes are groups. Solid shapes are things
  that run. The yellow dots are traffic: notice where it meets the first check." and a muted line on what the
  filter buttons do.
- **Panel when a node is selected**: eyebrow = the node's label in the node's colour; `h3` = its full title;
  an owner pill (`.pill`: owner colour background, dark text, weight 800, .78rem, rounded); a paragraph on what
  it is and why it is there; a facts list (`<dl class="facts">`: `dt` in yellow 600 .86rem, `dd` in `#e0e0e0`);
  and "Source: `path/to/file`" in small dim text. On narrow screens, scroll the panel into view.

**Node data shape** (placeholder values; use the project's real names)
```js
GUIDE.regions = [ { id: "cloud", x: 400, y: 150, w: 700, h: 690, label: "Cloud project", sub: "one cluster", color: "#a56eff" },
                  { id: "local", x: 16, y: 500, w: 344, h: 340, label: "Laptop (local only)", sub: "kind cluster", color: "#3ddbd9", dashed: true } ];
GUIDE.nodes = [
  { id: "ns-app", container: true, x: 430, y: 308, w: 390, h: 196, label: "namespace: app", sub: "workloads", color: "#a56eff", own: "argo", title: "…", what: "…", facts: [["Namespace", "app"]], src: "path/to/file" },
  { id: "scorer", x: 602, y: 196, w: 196, h: 96, label: "Scorer", sub: "scores events", extra: ["deployment/scorer"], color: "#fa4d56", own: "argo", title: "…", what: "…", facts: [], src: "…" },
  { id: "api", chip: true, x: 440, y: 350, w: 86, h: 56, label: "api", sub: "port 8080", color: "#a56eff", own: "argo", what: "…" }
];
GUIDE.owners = { tf: { label: "Created by Terraform", color: "#a56eff" }, argo: { label: "Deployed by ArgoCD", color: "#08bdba" } };
```

**Laying it out**
- Coordinates are placed by hand in the data, on a rough grid: 16px gaps between boxes, containers inset 18px
  inside their region, a 44px header strip at the top of each region and container for its label.
- Sources on the left, the main system in the middle, side areas stacked on the right, external services in a
  row along the top. Traffic flows left to right.
- Leave room on the main paths for the dots to be seen, and keep the text inside a box to two or three lines.

## 7. Accessibility (required, not optional)
- Every clickable SVG `<g>`: `tabindex="0" role="button" aria-label="…"`, activated by `keyActivate`.
- Info panels: `aria-live="polite"` so screen readers read the new step.
- Every scene `<svg>`: `role="img"` and an `aria-label` describing it.
- Tabs: `role="tablist"` / `role="tab"` with `aria-selected`.
- `:focus-visible { outline: 3px solid var(--link); outline-offset: 3px; }`.
- Reduced motion: the CSS rule above, and in JS jump straight to the end state instead of tweening.
- Text contrast: light text (#f4f4f4 or #c6c6c6) on the dark greys; dark text (#161616) on the bright blobs.

## 8. Writing the content
- Every fact comes from the project's own code, configs and docs. Point to the file (`code:` on steps).
- Say plainly what is planned or not built yet, and colour it differently (amber), never as done.
- Short sentences, one idea per hop or step. Spell out an abbreviation the first time.
- README table: "When you change X, update these `data.js` keys (and these slides)". Update the guide in the
  same change that changes the system, or it goes stale.

## 9. Optional: PDF deck and publishing
- `manual/slides/<id>.html`: one `<section>` per file on a fixed 1920x1080 canvas, styled by one shared
  `deck.css` (same tokens as the guide, bigger type: body 32px, nothing under 24px). `deck.json` lists the
  order. Footer text and page number via `section::after { content: "… " counter(page); }` with
  `counter-increment: page` on each section.
- `tools/build-site.mjs` (Node, no packages):
  1. Copy `index.html`, `data.js`, `app.js`, `assets/` into the output folder. Inject
     `<script>window.MANUAL_PDF = "manual.pdf";</script>` before `data.js`, so the home page shows a
     download link only on the built site.
  2. Join all slides into one HTML page with `@page { size: 1920px 1080px; margin: 0; }`,
     `* { animation: none !important; transition: none !important; }` (animations at their end state),
     `section { width: 1920px; height: 1080px; overflow: hidden; break-after: page; }`, and
     `print-color-adjust: exact`.
  3. Run Chrome: `--headless=new --no-sandbox --no-pdf-header-footer --run-all-compositor-stages-before-draw
     --virtual-time-budget=20000 --print-to-pdf=<out>/manual.pdf file://<page>.html`. Find Chrome from `$CHROME`,
     then `google-chrome`, `chromium` and so on on PATH.
- CI: on push to `main` touching `docs/field-guide/**`, run the build script and deploy the folder to the
  static host (for example GitHub Actions `actions/upload-pages-artifact` + `actions/deploy-pages`).

## 10. Order to build it in
1. `index.html` with tokens, nav, the `#view` container and the entry animation; `app.js` with the router,
   `esc`, `shade`, `defs`, `blob`, `eyes`, `keyActivate`; a home page with chapter tiles from
   `GUIDE.chapters`.
2. Chapter 1 as a clickable map (Pattern A). Check the look: extruded blobs, gloss, sticky panel.
3. One journey chapter (Pattern B) with two scenarios, one allowed and one denied.
4. One process chapter (Pattern C) with 5 steps, then fill in the rest.
5. Accessibility pass, reduced-motion pass, phone-width pass.
6. README with the "change X, update Y" table. Optional PDF deck and CI last.

## 11. Prompt to start with
> Read field-guide-blueprint.md. Build an interactive field guide for this project in `docs/field-guide/`
> following it exactly: no framework, data in data.js, drawing in app.js, the extruded-blob SVG look, the
> step player and journey lane patterns, the accessibility rules. Take every fact from this repo. First,
> read the repo and propose the chapter list (6 to 10 chapters) and which pattern each one uses, and wait for
> my answer before writing code.
