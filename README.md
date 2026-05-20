# Openfeast

> The Google for food. Open-source menu intelligence.

Openfeast turns any restaurant menu into structured data you can actually use. Hand it a URL, a PDF, a photo, or an aggregator link, and it gives back one JSON document with the dishes, prices, sections, allergens, dietary tags, and visual recipes.

It's the open layer for developers building food software, so nobody has to rebuild menu parsing from scratch again.

## Why this exists

Every food app needs structured menu data, and today that data lives in PDFs, JavaScript-rendered sites, and aggregator schemas that don't talk to each other. Writing a parser for all of it is a multi-month job that every team keeps repeating in isolation.

Openfeast is the parser people share. The canonical schema, the dietary tagging, and the visual generation prompts are public so the food software industry can improve them together instead of duplicating the work.

Long term, we want restaurants to expose their menus through Openfeast and use it to manage them, foodies to consult it before deciding where to eat, and engineers to contribute the cuisine and image expertise that makes both possible.

## Status

Pre-alpha. The code is being lifted from the production app into clean, documented packages. Watch the repo for the first release.

## What's coming

| Package | Status | What it does |
|---|---|---|
| `@openfeast/parser` | Extracting | URL, PDF, or photo to canonical menu JSON |
| `@openfeast/dietary` | Extracting | Allergen detection and dietary tagging |
| `@openfeast/visual` | Extracting | Canonical visual recipes for AI dish image generation |
| `@openfeast/schema` | Planned | TypeScript types and JSON Schema for the canonical menu format |
| `@openfeast/cli` | Planned | `openfeast parse https://restaurant.com/menu` |

## Contributing

The two areas that need help most are cuisine coverage (most of the current canonical vocabulary is Italian, American, and Japanese) and image quality (the visual recipes that drive AI dish previews still misfire on plenty of dishes). If you know food, you can move the needle here without writing much code.

See [CONTRIBUTING.md](./CONTRIBUTING.md) for the workflow. First-time contributors welcome.

## Vision

Menus are the entry point to every meal, and right now they're locked behind PDFs and bad HTML. We want them to be as queryable, as searchable, and as useful as the web itself.

## License

MIT. See [LICENSE](./LICENSE). Use it for anything, including commercial products.

## Maintainer

Florentin Niyongere. Part of [FY Network](https://fynetwork.com).
