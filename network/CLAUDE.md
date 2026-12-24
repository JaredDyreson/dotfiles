# Network installers

Keep the first-boot steps in these two files in sync. When you change one, make the same change in the other:

- `ubuntu/user-data`: the `runcmd` script under `autoinstall.user-data`
- `debian/firstboot.sh`

These differences are intentional, so leave them in place:

- `debian/firstboot.sh` is retried on every boot until it succeeds, so it skips the clone if the repo already exists and ends by creating `/var/lib/firstboot-done`.
- The Ubuntu `runcmd` runs only once, so it needs neither.
