# Search

Read this when the config's `Public site:` line names an address and the diff changes what a page serves. What a page serves means the head tags, routes, redirects, status codes, robots rules, sitemaps, structured data, images, scripts, fonts or style sheets of pages a visitor can reach; review and verify use this definition. A missing `Public site:` line, or `none`, means the project has no public site, and this file doesn't apply.

A search engine sees the HTML the server sends, the status code and the links in it, so a search defect rarely fails a test: it shows up weeks later as a page missing from results. Each line below is a default with its reason. Where the search engine's own docs say something newer, follow them and say so.

## Indexing

- **A noindex tag, noindex header or robots rule meant for staging or preview that can reach production.** One environment check gone wrong removes the whole site from results. Key it to an explicit production setting.
- **A missing page that answers 200** (a soft 404): a "not found" or empty template served with a success code. It gets indexed as a thin page and wastes crawling. Answer 404 or 410.
- **A head tag set only in the browser** (title, description, canonical, robots) after the page loads. The served HTML is what is reliably read, and a noindex that script later removes may still apply. Put it in the served HTML.
- **A redirect chain or loop,** or a temporary redirect for a permanent move. Each hop costs a fetch and can drop the move's signals. Redirect once, straight to the final URL, permanent when the move is.
- **A status code that doesn't match the page:** an error page answering 200, or a working page answering an error. A mismatched code misleads the engine: it may index the error page or drop the working one.

## Metadata

- **Each indexable page has its own title and description that name the page's topic** and agree with its main heading. The engine may rewrite a title that doesn't match the page, and two pages with one title look alike in results, so a searcher can't tell them apart.
- **Keep the offer's qualifiers** (the place, the version, the price model) in the title. Dropping them for brevity makes the page match searches it can't answer. No fixed character limit applies: the engine cuts by width and may rewrite either way.
- **Public pages carry link-preview tags** (title, description, image, card type), so a shared link shows the page rather than a bare URL.
- **The home page of each hostname declares one square, crawlable favicon.** Results show it; an icon in a browser tab doesn't prove the engine can fetch it.
- **The canonical is an absolute URL and, on the page it names, points to itself.** A relative URL resolves against whatever host or scheme served the page, so a staging host, a preview host or an http copy each name themselves as canonical; Google's docs recommend absolute URLs for that reason. A canonical that names another page asks the engine to index that page instead.

## Links and crawl paths

- **A link is an anchor with a real `href`.** A click handler on another element isn't followed, so the page behind it may never be found.
- **Filters, sort orders and session parameters don't create endless indexable URLs.** Each combination is a new URL to crawl, which spends the crawl on copies. Canonicalize them to the plain list, keep them out of links the engine follows, or mark them noindex.
- **A paginated list links each page with a plain link,** so items past the first page can be reached without script or scrolling.

## Structured data

- **Build structured data from the same fields as the visible page.** Markup that claims what the page doesn't show breaks the engine's rules and can cost the rich result.
- **Escape `<` in inline JSON-LD** (as `\u003c`) when any value comes from data. Otherwise a `</script>` inside a value ends the script and runs what follows; [secure-defaults.md](../../security-audit/references/secure-defaults.md#input-reaching-a-sink) covers output escaping in general.
- **A validator pass is not a rich result.** It shows the markup parses; whether the engine shows anything is its choice.
- **Rich-result advice dates fast** (FAQ markup is the common case). Check the search engine's current docs for the type at build time, rather than trust a list.

## Sitemaps

- **A sitemap lists only canonical, indexable URLs** that answer 200. A redirect, a noindexed page or a duplicate in it sends mixed signals and wastes crawling.
- **`lastmod` comes from the content's real last change,** not the build time. A date that changes on every build teaches the engine to ignore it.

## Several languages or regions

- **Each language or region version lists every alternate and itself,** and each alternate links back. A one-way link is ignored.
- **Alternates point at canonical URLs,** never at a URL that redirects or canonicalizes elsewhere.
- **A redirect by the visitor's language or location leaves a crawlable path to every version,** such as a plain link on each page. A crawler comes from one place in one language and otherwise sees only one version.

## Pages generated from data

- **Pages built from records have a rule for an empty or sparse record:** answer 404, mark it noindex, or don't generate it. Never serve it as a 200 page with nothing on it; thousands of near-empty pages can pull down how the engine judges the whole site.

## Images

- Alt text is an accessibility matter first: the [accessibility skill's criteria](../../accessibility/references/criteria.md) hold it.
- **Reserve each image's width and height, and don't lazy-load the largest image on the first screen.** The first shifts the page as images arrive; the second delays the main content. [web-performance.md](web-performance.md#what-to-look-for) has the detail.

## AI search

- **No special file is required.** Google's docs say its AI search features use the same crawling and indexing as ordinary results. An llms.txt file, Markdown copies of pages and access rules for AI crawlers are the owner's call: build one when asked; its absence is not a finding.

## Not a finding

These are not search findings, so reporting them spends fixes on nothing.

- A missing meta keywords tag.
- Word count.
- The number of H1s or the order of headings, for search; accessibility's criteria still judge heading structure.
- A missing llms.txt.
- Sitemap priority or change frequency.
- A lab speed score on its own, with no field data or user-facing problem behind it.
- A title or description length.

## Checking a live page

- **Read only the owner's own public pages, read-only and within robots.txt.** That is a search check, not a probe. Nothing else touches the live site: no forms, no load, no paths robots.txt excludes.
- **After release, check the changed tag, status or link in the page source the server returns,** not in the repository and not in a browser that ran the page's script.
- **A shared template change is checked on one page of each route class it serves**, since one class can break while another passes.
- **Sort an outside tool's claim before acting on it:** a confirmed defect (seen in the served page), a layer mismatch (true in one layer, such as the source, but not in what is served), an opportunity, a false positive, or unverified. Only a confirmed defect is a finding.
- **Search results take weeks to change.** No ranking or index claim proves a change done; the served page does.
