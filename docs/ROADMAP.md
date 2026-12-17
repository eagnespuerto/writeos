# WriteOS roadmap

## Phase 1: the OS (now)

- [x] Alpine-based live ISO, built in GitHub Actions
- [x] Monochrome desktop: Openbox theme, dithered background, tint2 menu bar
- [x] Geany as the writing app, PCManFM for files
- [x] Auto-login on the live system; whole-disk installer (early)
- [x] Boot test in CI (QEMU, 1 GB RAM, checks the menu bar appears; screenshot saved)
- [ ] Geany monochrome colour scheme + "focus mode" (hide toolbar/statusbar)
- [ ] Wi-Fi setup that a non-technical person can use
- [ ] Save live-USB work to a second partition on the same stick
- [ ] **Dual-boot installer**: install next to Windows on free space, with a boot menu
- [ ] 32-bit (x86) ISO for very old laptops
- [ ] First release on the Releases page

### Notes on choices

- **Why not Notepad++ itself?** Notepad++ is Windows-only. Running it through Wine would add hundreds of megabytes. NotepadNext and Notepadqq are not packaged for Alpine. Geany is the closest native match.
- **Size budget:** the ISO must stay under 1 GB. CI fails the build if it does not.

## Phase 2: the browser (later)

Goal: a small browser for webmail (Gmail, Outlook, Proton) that stays under 2 GB of RAM.

- Engine: a Rust shell around a system web engine (for example `wry` on WebKitGTK), or Servo once it can run webmail. Note: Chromium itself is C++, not Rust. A "Rust-based Chromium" would be a Rust shell around Chromium's engine via CEF, which is much heavier.
- Built-in "lighten" extension: block trackers and autoplay media, limit open tabs, unload background tabs, and watch memory with a hard 2 GB ceiling.
- Monochrome UI to match the desktop.
