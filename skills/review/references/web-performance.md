# Web performance

Read this when the config's `Public site:` line names an address and the diff changes what a page serves (head tags, routes, redirects, status codes, robots rules, sitemaps, structured data, images, scripts, fonts or style sheets of pages a visitor can reach). With no address or `none`, skip it.

A slow page costs visitors and search visibility, and a fix made without a measurement is a guess that can make things worse. Read the diff for the causes below, and state what the owner should measure when this session can't.

## Measure first

Record a baseline before changing anything: the same page, the same device and the same network profile, several runs, so the spread is known and a later change can be told apart from noise. After the change, measure the same way. When this session has no browser or can't reach the page, say what to measure and how, and give no number you didn't read; [debugging's techniques](../../debugging/references/techniques.md) say why. Test at the widths [design's viewport rules](../../design/references/default-visual-rules.md) name; a layout that fails at the reflow width in [accessibility's criteria](../../accessibility/references/criteria.md) is a finding there, not here.

## The three measures

Google publishes "good" thresholds for three measures, assessed at the 75th percentile of page loads: Largest Contentful Paint (LCP, when the largest first-screen element appears) at most 2.5 seconds, Interaction to Next Paint (INP, the delay from an input to the next paint) at most 200 milliseconds, and Cumulative Layout Shift (CLS, how much content jumps) at most 0.1. These are Google's numbers; check web.dev's current Core Web Vitals page when one matters, since they can change. INP replaced the older first-input measure in 2024.

Lab data comes from a local browser run and is repeatable, which makes it right for comparing one change with another. Field data comes from real visitors' devices and networks, and only it says what visitors get. INP needs a real interaction, so a lab tool reports a proxy such as total blocking time. Report which kind each number is, and list field data as not run when the site has no visitors yet or this session can't read it.

## What to look for

In impact order, biggest first:

- **Render-blocking and chained requests.** A script or style sheet in the head that must finish before anything shows, or a file that only starts loading after another one arrives (a font named inside a style sheet, a script that loads a script). Each link in the chain adds a round trip. Start independent requests together, and load what isn't needed for the first screen later.
- **The largest first-screen element.** Usually an image: lazy-loaded when it is on the first screen (it then waits to be found), not prioritized, or far larger in bytes or pixels than its display size. Load it eagerly with a high priority, in a size and format fit for the screen.
- **Space not reserved.** Images, embeds, ads and late-loading fonts that arrive with no width and height (or an aspect ratio) push content down after the first paint. Give each its size up front.
- **Third-party scripts and large bundles.** Each script from another origin adds a connection and code that runs on the visitor's device, and a bundle ships code for pages that never use it. Name what each one is for and what the page loses without it.
- **Long tasks on the main thread.** Script work that runs for tens of milliseconds or more without yielding delays the page's response to input, which is what INP measures. Split the work or move it off the main thread.
- **A long session.** A page left open for hours that grows in memory or listeners is a different problem; [audit's area reviewer](../../audit/references/area-reviewer.md) asks the growth questions.

## Ranking fixes

Order fixes by impact over effort, biggest first, and say which measure each one moves. Change one thing between measurements, so each gain has one known cause and a change that did nothing can be dropped. Report the before and after numbers from the same measurement.

## Not a finding

- A single lab score: it varies from run to run and says nothing about visitors.
- A score from a different page, device or network than the one that was changed.
- A micro-optimization with no measured effect on one of the three measures.
