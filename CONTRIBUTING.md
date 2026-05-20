# Contributing to Openfeast

First — thank you. Openfeast is meant to be the food layer for the open internet, and that only works if people from outside this codebase show up and improve it.

This guide is for someone who has never contributed to an open-source project before. If you have, skip to the "Workflow" section.

## What we want help with

We need three kinds of contributions most:

### 1. Make the menu parser more accurate

Real menus are messy. We have a 54-URL test corpus in `benchmarks/`. The parser succeeds on about 40% of arbitrary URLs. We want to push that to 90%+.

If you find a menu we parse badly:
- Open an issue with the URL and what went wrong
- Or fix it and open a pull request

### 2. Improve the visual recipes

Openfeast can generate AI preview images for dishes. The quality depends on the canonical visual recipes — short structured descriptions of what each dish should look like.

If you know food well and our render of a dish looks wrong, you can:
- Write a better recipe (we use a five-axis template: vessel, liquid, ice, garnish, light)
- Open a PR adding it to the canonical vocabulary
- Or open an issue with a screenshot and what's off

### 3. Add language and cuisine coverage

Most of our work has been on Italian, American, and a handful of Asian restaurants in New Jersey. We need help with:

- French menus, with the formal section names (entrée, plat, dessert)
- Spanish / Latin American menus
- Chinese menus with the dish-name conventions
- Indian menus and the regional naming
- Japanese sushi with the right romaji terms
- Mexican and Tex-Mex

Add a benchmark URL, then improve parsing until it works.

## Workflow

1. **Fork the repo** — there's a "Fork" button in the top-right on GitHub. This makes a copy of Openfeast in your own account.

2. **Clone your fork to your computer** — `git clone https://github.com/YOUR-USERNAME/openfeast.git`

3. **Create a branch for your change** — `git checkout -b describe-what-youre-doing`. Branch names should be short and clear. Examples: `fix-pdf-tables`, `add-french-cuisine`, `better-tiramisu-recipe`.

4. **Make your change.** Save the files. Test it locally if you can.

5. **Commit it** — `git add .` then `git commit -m "Short description of what changed"`. Commit messages should explain the WHY, not just the WHAT.

6. **Push to your fork** — `git push origin describe-what-youre-doing`

7. **Open a Pull Request on GitHub** — go to the Openfeast repo, click "Pull requests," then "New pull request." GitHub will show you a comparison between your branch and ours. Add a description of what you changed and why, then submit.

8. **Wait for review.** A maintainer will look at your change, possibly ask for adjustments, then merge it. The whole process can take a few days. Don't be discouraged if there's back-and-forth — that's how it works.

## What makes a good pull request

- **One thing at a time.** Don't bundle unrelated changes. If you're fixing pasta parsing AND adding French menus, that's two pull requests.
- **Explain the why.** What were you trying to do? What was the problem before?
- **Include a test case if possible.** A failing URL becomes a passing URL is the best kind of PR.
- **Keep it small.** A 50-line PR gets reviewed in an hour. A 500-line PR gets reviewed in a week.
- **Be patient.** Maintainers are humans with day jobs.

## What we won't merge

- Changes that break the existing public API without discussion first (open an issue first)
- Code that calls paid services without making the service optional
- Code without basic tests
- Sweeping refactors that touch everything (open an issue first to discuss)

## Reporting bugs

Open an issue. Include:

- What you tried (URL, command, code snippet)
- What you expected
- What actually happened
- Your operating system and Node version if relevant

We'll respond within a few days.

## Asking questions

Use [GitHub Discussions](https://github.com/Umufundi/openfeast/discussions) for questions, not issues. Issues are for bugs and feature requests with a clear ask.

## House rules

See [HOUSE_RULES.md](./HOUSE_RULES.md) for how we treat each other in this project. Short version: be kind, disagree respectfully, help people who are new.

## License

By contributing, you agree your contributions are licensed under the MIT license, same as the rest of the project.
