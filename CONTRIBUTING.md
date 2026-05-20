# Contributing to Openfeast

Thank you. Openfeast is meant to be the food layer for the open internet, and that only works when people from outside this codebase show up and improve it.

This guide is for someone who has never contributed to an open-source project before. If you have, skip to the Workflow section.

## What we want help with

Three things make the biggest difference right now.

**Better menu parsing.** Real menus are messy. The 54-URL test corpus in `benchmarks/` succeeds on about 40% of arbitrary URLs. We want 90%+. If you find a menu we parse badly, open an issue with the URL and what went wrong, or fix it and open a pull request.

**Better visual recipes.** Openfeast generates AI preview images for dishes, and the quality depends on a canonical visual vocabulary that we still misfire on for plenty of dishes. If you know food well and the render of a dish looks wrong, you can write a better recipe (we use a five-axis template: vessel, liquid, ice, garnish, light) and open a PR adding it.

**More cuisines and languages.** Most of the current work is on Italian, American, and a handful of Asian restaurants in New Jersey. French, Spanish, Chinese, Indian, Japanese, Mexican and Tex-Mex are all under-covered. Add a benchmark URL for the cuisine you know, then improve parsing until it works.

## Workflow

Fork the repo using the Fork button in the top-right on GitHub. That makes a copy of Openfeast in your own account.

Clone your fork to your computer:

```
git clone https://github.com/YOUR-USERNAME/openfeast.git
```

Create a branch for your change. Branch names should be short and clear. Examples: `fix-pdf-tables`, `add-french-cuisine`, `better-tiramisu-recipe`.

```
git checkout -b describe-what-youre-doing
```

Make your change. Save the files. Test it locally if you can.

Commit it. Commit messages should explain the why, not just the what.

```
git add .
git commit -m "Short description of what changed"
```

Push to your fork.

```
git push origin describe-what-youre-doing
```

Open a Pull Request on GitHub. Go to the Openfeast repo, click Pull requests, then New pull request. GitHub will show a comparison between your branch and ours. Add a description of what you changed and why, then submit.

Wait for review. A maintainer will look at your change, maybe ask for adjustments, then merge it. The whole process can take a few days. Don't be discouraged if there's back-and-forth, that's how it works.

## What makes a good pull request

One thing at a time. Don't bundle unrelated changes. A pasta-parsing fix and a French-menu addition are two pull requests, not one.

Explain the why. What were you trying to do? What was broken before?

Include a test case where you can. A failing URL becoming a passing URL is the best kind of PR.

Keep it small. A 50-line PR gets reviewed in an hour. A 500-line PR gets reviewed in a week.

Be patient. Maintainers are humans with day jobs.

## What we won't merge

Changes that break the existing public API without discussion first. Open an issue and propose it before writing the code.

Code that calls paid services without making the service optional.

Code without basic tests.

Sweeping refactors that touch everything. Open an issue first to discuss.

## Reporting bugs

Open an issue and include what you tried (URL, command, code snippet), what you expected, and what actually happened. Note your operating system and Node version if it might be relevant. We'll respond within a few days.

## Asking questions

Use [GitHub Discussions](https://github.com/Umufundi/openfeast/discussions) for questions. Issues are for bugs and feature requests with a clear ask.

## House rules

See [HOUSE_RULES.md](./HOUSE_RULES.md) for how we treat each other in this project. Be kind, disagree respectfully, help people who are new.

## License

By contributing, you agree your contributions are licensed under MIT, the same as the rest of the project.
