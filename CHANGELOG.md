# Changelog

All notable changes. Versions follow [semantic versioning](https://semver.org).

## [0.4.3] - 2026-12-24
- Settings → Appearance: clicking a built-in theme preset now clears saved custom colour overrides so the chosen theme takes effect immediately.
- CI: upgraded GitHub Actions workflow steps off deprecated Node.js 20 majors.

## [0.4.2] - 2026-12-17
- Status strip: a long message, such as "Opened" with a ledger deep in many folders, could wrap onto nine lines at the largest text size and squeeze the page above it to a thin strip. The message now takes at most three lines; folders in the middle of a long path become "…", and the whole message shows when you hover over it. (This was also why the Windows tests on GitHub failed for 0.4.0 and 0.4.1.)

## [0.4.1] - 2026-12-17
- About: the note under the old name said the GitHub project keeps its old name, but it was renamed to Napistu69/TekLedger. It now says so; links to the old name still lead there.
- README: the Installer and portable zip are on the Releases page now (it said "from the next release on").

## [0.4.0] - 2026-12-15
- Default theme is now called simply "Ember" (old "TekTribe Ember" settings still load as Ember).
- New "Jungle" theme: text #FFFFFF, accent #55FF00, background #00AA00, buttons #00FF7F.
- Every release now ships a Windows Installer (updates in place, keeps shortcuts), a portable zip and SHA256SUMS.txt.
- In-app GitHub link, update check and README point at the current repository, Napistu69/TekLedger.

## [0.3.0] - 2026-12-11

New name and look: **TekLedger** (it was TekTribe Ledger). Your books are unchanged.

- New name: the window, About, Settings, the Windows folder (`TekLedger.exe`, with `LICENSE` and `NOTICE` beside it).
  The GitHub project keeps its name, `Napistu69/TekTribe-Ledger`, so old links keep working.
- New look: the TekTribe glass interface (PySide6/Qt) in place of the old tkinter windows. Default theme TekTribe Ember;
  the title shows "Tek" in gold and "Ledger" in ember red. Custom colours, font, text size and screen scale in Settings.
- Forms (money, tabs, invoices, bills, people, categories, import) open inside the window.
- Big text and 4K: lists turn into cards and buttons wrap when there isn't room, so nothing overlaps or is cut off, down to
  a 900 px window and up to 28 pt text at 200% scale. A new bottom strip shows the open ledger, the last message and the
  Saved ✓ indicator.
- Everything from 0.2.0 stays: `.tekledger` files only, New/Open (Ctrl+N, Ctrl+O), Recent Ledgers, Back Up Now,
  Save a Copy As, Export Everything, CSV import, PDF invoices with the optional no-card-fee note, reopening the last ledger.
- Settings now live in `%APPDATA%\TekTribe\TekLedger`. The first time, 0.2.0 settings (and your old font, size and scale)
  are copied over once; the old file is only read, never changed.
- The update check is still off until you switch it on. No telemetry.
- New app icon (gold ledger book on an ember balance beam).
- Packaging: a one-folder Windows build with no tkinter, no Qt network parts and no software-OpenGL file; a read-only
  GitHub workflow runs the tests offscreen.
- Tests: the whole suite now runs without a screen, including layout tests at large text.
- Invoice PDFs are unchanged (same green ink for now).

## 0.2.0 - 2026-12-07

New name: **TekTribe Ledger** (it was TekTribe Tomes).

- New name everywhere: the window, About, Settings, the exe (`TekTribeLedger.exe`) and the GitHub link.
- Ledger files are `.tekledger`, and that's the only kind it opens. 0.1.0 files (`.tektomes`) are not opened:
  that name is kept for a different TekTribe file type later. (0.1.0 was only used for testing, so no data is lost.)
- Settings now live in `%APPDATA%\TekTribe\Ledger`. The first time, 0.1.0 settings (shop details, theme...) are
  copied over, leaving the old file exactly where it was; links to `.tektomes` files are left out.
- File menu tidied: New Ledger (Ctrl+N), Open Ledger (Ctrl+O), Recent Ledgers, Save (Ctrl+S, tells you everything is
  already saved), Back Up Now, Save a Copy As (Ctrl+Shift+S), then export, import, Settings and Exit.
- Saving you can see: the bottom right corner shows "Saving…", then "Saved ✓" and "All changes saved ✓", and
  "Not saved yet" while a form you've typed into is still open. Closing the app with such a form open asks first.
- Back Up Now: one click writes a full, openable copy into a `Backups` folder beside your ledger, named with the date
  and time, and tells you where it went. Every copy is checked before it's put in place.

## 0.1.0 - 2026-12-06 (as TekTribe Tomes)

First version.

- Money in and money out with date, amount, category, note and who it was with; editable categories.
- Starting cash, so the till and bank balance matches real life.
- Community tabs: add to someone's tab, see every charge and payment with a running total, record payments
  (oldest charges first), save a tab as CSV.
- Invoices with line items, quantities, optional tax, a payment note (for example "no card fees"), shop details
  and logo, saved as PDF. Paid, part paid, not paid and overdue.
- Bills from suppliers, with payments and paid / not paid.
- People: customers, regulars and suppliers.
- Reports: money in, money out, net (with the till), who owes what; any dates; save as CSV.
- Your data: one tomes file per shop, backup copy, export everything to CSV, import people and money rows from CSV
  with column matching.
- Double-entry ledger underneath; opening a tomes file never changes it; every change is all-or-nothing.
- Settings (shop details, currency, tax, paper, default tomes file, theme, font, size, screen scale), About,
  optional update check (off by default), GitHub and overseer.ae links. Crisp on 4K screens.
