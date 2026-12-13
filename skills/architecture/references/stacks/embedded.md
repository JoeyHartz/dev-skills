# Embedded and device fleet notes

Read this when the config's Languages and frameworks names embedded firmware, a microcontroller or a device fleet.

- **Design for sudden power loss.** Save state that must survive with an atomic write (write the new copy, then switch to it), so a cut mid-write leaves the old value or the new one, never half. A device in the field can't be fixed by hand.
- **Expect long offline spells.** Queue messages on the device while offline, with a limit and a rule for what to drop when full, and send them on reconnect, so a lost link costs delay, not data or memory.
- **Choose the delivery guarantee per message:** at most once for frequent readings the next one replaces; at least once, with an ID the server ignores when it repeats, for events that matter. Retry with backoff and jitter, so devices reconnecting after an outage don't all retry at the same moment.
- **Prefer static memory allocation on small devices.** A fragmented heap fails after days of running, at a time no test reproduces.
- **Size the watchdog timeout to the slowest legitimate operation** (a flash erase, a radio connect) with margin. Too short resets the device during normal work; too long leaves a hung device stuck. Save a crash record and send it on the next connection.
- **Sign every update and keep two firmware slots with automatic rollback.** The bootloader checks the signature, boots the new slot, and returns to the old one unless the new firmware passes its health check. A device that can't boot is a recall.
- **Roll out in stages with a hold between each:** a few devices, then a larger share, then all, watching crash and offline rates before each step. A bad update caught at the first stage is a bug; at the last it is a fleet outage.
