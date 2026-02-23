# Daily Work Planner

A minimalist daily planner template for A5 format with a playful twist — each day gets a unique fun name like "Celestial Kraken" or "Thunderous Phoenix".

![example](./example/preview.png)

## Build Your Own Unique Planner

```bash
just compile-current
just compose
```

Then print ./out/planner-book.pdf.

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
