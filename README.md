# Daily Work Planner

A minimalist daily planner template for A5 format with a playful twist — each day gets a unique fun name like "Celestial Kraken" or "Thunderous Phoenix".

## Features

- **A5 format**, one day per page, Monday–Friday
- **Timeline**: 10:00–19:00 with 15-minute intervals
- **Checkboxes** for each time slot
- **Alternating line styles**: solid black and dotted gray for easy visual separation
- **Week numbers** in a compact badge (`01`, `02`, etc.)
- **Fun daily names**: deterministic random "Adjective + Animal" pairs (e.g., *Cosmic Dragon*, *Velvet Unicorn*)
- **Minimal margins** (0.7cm) — perfect for disc binding systems

## Quick Start

### Using Devbox (recommended)

1. Install [Devbox](https://www.jetify.com/devbox)
2. Enter the dev environment:
   ```bash
   devbox shell
   ```
3. Compile the planner:
   ```bash
   just compile 52  # 52 weeks (1 year)
   ```

### Manual

1. Install [Typst](https://github.com/typst/typst)
2. Configure weeks in `src/planner.typ`:
   ```typst
   #let weeks = 52  // Change to desired number
   ```
3. Compile:
   ```bash
   typst compile src/planner.typ out/planner.pdf
   ```

## Available Commands

Using [Just](https://github.com/casey/just):

```bash
just update-all          # Update all word lists
just update-adjectives   # Update adjectives.csv
just update-animals      # Update animals.csv
just compile 52          # Compile 52 weeks
just clean              # Remove generated files
```

## Word Lists

The fun daily names use curated open-source word lists:

- **Adjectives** (~1,450 words): [glitchdotcom/friendly-words](https://github.com/glitchdotcom/friendly-words) — MIT License
  - Source: `words/predicates.txt`
- **Animals** (~1,650 words): [dariusk/corpora](https://github.com/dariusk/corpora) — CC0 Public Domain
  - Real animals from `data/animals/common.json`
  - Mythological creatures from `data/mythology/monsters.json`
  - Dinosaurs from `data/animals/dinosaurs.json`

With ~2.4 million possible combinations, all 260 daily pairs (52 weeks × 5 days) are guaranteed unique through deterministic random generation using [suiji](https://github.com/EpicEricEE/typst-suiji).

Word lists are automatically downloaded and processed via `just update-all`.

## License

This project: MIT  
Word lists: see respective repositories above
