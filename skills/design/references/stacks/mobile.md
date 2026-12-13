# Mobile notes

Read with patterns.md when the design file's Platforms and viewports, or the config's languages, name a mobile platform; this file adds what is specific to phones and tablets.

- **Save state before any step the system can interrupt.** iOS and Android end apps in the background without warning: a call, a switch to another app, low memory. Save form input, the open screen and any half-done step as the person goes, and restore them on return, so an interruption costs nothing.
- **Cite the platform guideline for each finding.** Name the rule in Apple's Human Interface Guidelines or Google's Material Design and Android quality guidelines that a finding breaks, so the owner can check it and weigh it against the design file. Flag a pattern that gets store submissions rejected (such as a permission asked with no stated purpose), citing the current guideline and the storefronts it applies to, and rank it by critique.md's ranks, because a rejection delays the release.
