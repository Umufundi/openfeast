# Openfeast

> The Google for food. Open-source menu intelligence.

Openfeast turns any restaurant menu — a URL, a PDF, a photograph, an aggregator link — into rich, structured, AI-ready data. Dishes, prices, sections, allergens, dietary tags, visual recipes. All in one canonical JSON format.

It's the open layer that lets developers build food software without rebuilding menu parsing from scratch.

## Why this exists

Every food app — review sites, delivery platforms, reservation systems, AI assistants — needs structured menu data. Today, that data is fragmented across PDFs, JavaScript-rendered websites, and a dozen incompatible aggregator schemas. Building a parser is a multi-month effort that every team repeats.

Openfeast is the parser everyone shares. The output schema is the standard everyone interops with. The image vocabulary, dietary tagging, and visual generation prompts are public so the entire industry can improve together.

Long term, we want:

- **Restaurants** to expose their menus to Openfeast and use it to manage them
- **Foodies** to consult Openfeast before every meal
- **Engineers** to contribute the expertise that makes both possible

## Status

Pre-alpha. The hosted reference implementation runs at [forkable-demo.vercel.app](https://forkable-demo.vercel.app) (rebranding to openfeast.com soon). This repository is the public home for the parser, the canonical schema, the visual recipes, and the dietary tagging — everything that needs community expertise to get right.

Code extraction from the existing production app is in progress. Watch this repo to be notified when the first packages land.

## What's coming

| Package | Status | What it does |
|---|---|---|
| `@openfeast/parser` | Extracting | URL / PDF / photo → canonical menu JSON |
| `@openfeast/dietary` | Extracting | Allergen detection + dietary tagging |
| `@openfeast/visual` | Extracting | Canonical visual recipes for AI dish image generation |
| `@openfeast/schema` | Planned | TypeScript types + JSON Schema for the canonical menu format |
| `@openfeast/cli` | Planned | `openfeast parse https://restaurant.com/menu` |

## Contributing

We need help from people who know:

- **Food and cuisine** — improving the visual recipes for dishes the AI doesn't render well yet
- **Image generation** — better prompts, better model choices, better validation
- **Menu parsing** — handling the edge cases (multi-language menus, tasting menus, dim sum, sushi rolls)
- **Dietary expertise** — improving the allergen detection and dietary tagging accuracy
- **Documentation** — examples, tutorials, integration guides

See [CONTRIBUTING.md](./CONTRIBUTING.md) for how to get started. New contributors welcome.

## Vision

Menus are the entry point to every meal. Today they're locked behind PDFs and bad HTML. We want them to be as queryable, as searchable, and as useful as the web itself. The Google for food.

## License

MIT. See [LICENSE](./LICENSE). Use it for anything you want, including commercial products.

## Maintained by

Florentin Niyongere. Part of [FY Network](https://fynetwork.com).
