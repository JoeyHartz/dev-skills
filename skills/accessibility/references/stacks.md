# Stacks

Read this when the Check job builds the check, and when the Audit has no browser. Find the row for the config's `Languages and frameworks` (with no config, what the repo's manifests and files show), and follow it. Which pages the check covers is check.md's "What it checks"; a row's Pages column says only how to find and open them. Tools named here are examples of a kind; use the one the project already has.

## The rows

| The project | Browser driver | Pages | Where the check lives |
| --- | --- | --- | --- |
| Web with Node (a `package.json`) | the end-to-end driver the project has (Playwright, Puppeteer, WebdriverIO, Cypress); with none, add one as a dev dependency | from its router or its built output, over the start command the config's Checks or the manifest's scripts give; the script starts the server and stops it | a script in the manifest's `scripts`, such as `npm run <name>`, with axe-core as a dev dependency; `node_modules/` in `.gitignore` |
| Web with another server language (Python, Ruby, PHP, Java, Go, .NET) | the browser test driver the project has (Playwright or Selenium for its language, Capybara); with none, one for the project's language as a dev dependency | from its router, over its start command; the script starts the server and stops it | a test or task in the project's own runner, with axe-core loaded into the page from the language's axe package or a pinned copy |
| A static site with no build (HTML, CSS and JavaScript files, no manifest) | a driver the session can run, added in a new `package.json` with axe-core as dev dependencies, with its lockfile; `node_modules/` in `.gitignore` | from the `.html` files git tracks (`git ls-files '*.html'`), leaving out those check.md excludes, each opened by its file URL or over a small static server the script starts and stops | a Node script in `scripts/`, run with `npm run <name>` |
| Native or other platforms (iOS, Android, desktop, games) | none: use the platform's own accessibility test tools, for example XCTest's `performAccessibilityAudit` on iOS, Espresso's accessibility checks on Android, or Accessibility Insights on Windows | each screen its UI tests reach | in the project's UI test suite; the rule ids and targets are that tool's own, and the baseline keeps this shape |

**Loading the tool.** The check exits 2 when the tool, the driver or the baseline can't load (check.md's "The messages"), so the load sits inside the check's own error handling. In Node, a top-level `require` or `import` that fails exits 1 before any code runs: load axe-core and the driver with `await import()` or `require` inside a `try`, and exit 2 from its `catch`. In another language, catch its import or load error the same way.

With a browser driver the project adds, install its browser in the session (for example `npx playwright install chromium`) and pin the driver's version to one whose browser runs; the install command goes under `For the owner:` as check.md's "The config lines" says.

## axe's tags for a target

Run axe only with the rules tagged for the target's level (axe's `runOnly` with these tags):

- Level A: `wcag2a`, `wcag21a`.
- Level AA: those, plus `wcag2aa`, `wcag21aa`, `wcag22aa`. So WCAG 2.2 AA is `wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`.
- Level AAA: those, plus `wcag2aaa`.

A standard other than WCAG 2.2 uses the level it cites (Section 508 cites WCAG 2.0 AA: `wcag2a`, `wcag2aa`). Themes: emulate the colour scheme (Playwright's `colorScheme`) or use the switch the code shows.

## The static fallback

With no browser driver the project has or can add, the check reads the markup and style sheets without a browser: axe-core in a DOM built from the files (for Node, jsdom), or the project's language's HTML linter with accessibility rules. Rule ids and targets come from that tool. With `static` on the `Check built:` line, the reply names what it can't see:

- computed colours, so contrast (1.4.3, 1.4.11) is unchecked;
- markup a script builds after the page loads;
- focus, and anything a keyboard does;
- anything after an interaction: a menu opened, a form submitted, an error shown;
- layout: reflow, text resize, target size.

The Audit with no browser reads the markup and style sheets itself, as audit.md's "How to look" says; this fallback is a tool it may run there too, under its scratch folder.
