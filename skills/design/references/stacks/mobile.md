# Mobile notes

Read with patterns.md when the config's Platforms or languages name a mobile platform; this file adds what is specific to phones and tablets.

- **Save state before any step the system can interrupt.** iOS and Android end apps in the background without warning: a call, a switch to another app, low memory. Save form input, the open screen and any half-done step as the person goes, and restore them on return, so an interruption costs nothing.
- **Cite the platform guideline for each finding.** Name the rule in Apple's Human Interface Guidelines or Google's Material Design and Android quality guidelines that a finding breaks, so the owner can check it and weigh it against the design file. Flag a pattern that gets store submissions rejected (a sign-in with no account deletion, a permission asked with no stated purpose, payments for digital goods outside the store's own system) as P0 for a release, because it blocks shipping.
