# Openfeast

> The Google for food. Open-source menu intelligence.

Openfeast turns any restaurant menu into rich, structured, AI-ready data. Give it a URL, a PDF, a photograph, or an aggregator link and you get back the dishes, prices, sections, allergens, dietary tags, and visual recipes in one canonical JSON format.

It's the open layer that lets developers build food software without rebuilding menu parsing from scratch.

## Why this exists

Every food app needs structured menu data. Review sites, delivery platforms, reservation systems, AI assistants. Today that data is scattered across PDFs, JavaScript-rendered websites, and a dozen incompatible aggregator schemas. Building a parser is a multi-month job that every team ends up repeating.

Openfeast is the parser everyone shares. The output schema is the standard everyone interops with. The image vocabulary, dietary tagging, and visual generation prompts are public so the entire industry can improve them together.

Long term, we want restaurants to expose their menus through Openfeast and use it to manage them, foodies to consult it before every meal, and engineers to contribute the expertise that makes both possible.

## Status

Pre-alpha. Code extraction from the production app is in progress. Watch this repo to be notified when the first packages land.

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

- **Food and cuisine**, improving the visual recipes for dishes the AI doesn't render well yet
- **Image generation**, better prompts, better model choices, better validation
- **Menu parsing**, handling the edge cases (multi-language menus, tasting menus, dim sum, sushi rolls)
- **Dietary expertise**, improving the allergen detection and dietary tagging accuracy
- **Documentation**, examples, tutorials, integration guides

See [CONTRIBUTING.md](./CONTRIBUTING.md) for how to get started. New contributors welcome.

## Vision

Menus are the entry point to every meal. Today they're locked behind PDFs and bad HTML. We want them to be as queryable, as searchable, and as useful as the web itself. The Google for food.

## License

MIT. See [LICENSE](./LICENSE). Use it for anything you want, including commercial products.

## Maintained by

Florentin Niyongere. Part of [FY Network](https://fynetwork.com).
