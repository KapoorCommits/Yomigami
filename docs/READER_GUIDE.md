# Reader guide

## Find a book

Tap **Manga**, search for a title and pick a source. Choose a chapter, **Next 5**, or **Download all**. Next 5 takes the first five missing chapters in order. The queue skips chapters already downloaded or waiting. Tap **Run in background** to read while Yomigami stays open.

Tap **Books** to search Project Gutenberg, Open Textbook Library or Internet Archive. You can also paste a direct HTTPS link or import a file over Wi-Fi.

## Highlights and notes

Hold a page in an EPUB or text-based PDF. In the text viewer, hold and drag to select a passage, then choose **Save highlight** or **Add note to highlight**. The reader shades the selected words light grey on the original page. Selection currently happens in the text viewer, not by dragging directly on the rendered PDF.

Open **Options → Text, notes & controls → Highlights & notes** to read entries, edit notes, jump to a passage, delete entries, or export Markdown. Exports live in `yomigami/data/exports`. Earlier excerpt-only entries remain available without on-page shading. Ambiguous text anchors are not painted in a potentially incorrect location. Scans without a text layer support page notes but not OCR selection.

## Wi-Fi import

Use **PDFs → Import PDF From Anywhere**, or **Library → + → Send to Yomigami**. Connect the sending device to the same trusted Wi-Fi, scan the QR code or type the exact displayed URL, and select PDF, EPUB or CBZ files. Keep the receiving screen open until completion, then return to the library.

Transfers use HTTP with a temporary session token, expire after 30 minutes, and stop on closing the transfer screen, sleeping or quitting. Uploads are limited to 512 MB each and never overwrite an existing filename. Guest networks may isolate devices. This is a browser upload, not AirDrop; interrupted uploads must be resent.

## Storage and downloads

**Library → + → Storage** shows book and manga storage use. Moving an item to Recently deleted retains its bytes until permanent deletion. Back up anything you want to keep before emptying trash.

Manga and PDF/EPUB downloads have persistent queues. PDF/EPUB resume requires server support; otherwise retry starts over. Downloads stop when the app closes and can continue after reopening. Follow a manga from its chapter screen, then use **+ → Followed series** to check for missing chapters and choose downloads.

## Passcode

Use **Options → Passcode** to enable, change or disable a 4–8 digit code. The current code is required before changing or disabling it. Five incorrect attempts trigger a 30-second delay. A salted PBKDF2-SHA256 verifier is stored, not the code itself.

The lock protects app startup, not files on USB or an already-open app after sleep. If you forget it, quit Yomigami and remove only `yomigami/data/passcode.json` over USB. That resets the interface lock without deleting books or progress.

## Reading settings

Crop, contrast, direction and zoom are saved per book or manga series. EPUB font size uses the actual reader viewport. Reflow preserves reading position approximately. Brightness, warmth and theme stay global.

Options also provides separate manga/text refresh intervals, tap zones, optional pre-rendering and a book-cover sleep screen. In whole-page-forward mode, double-tap to reveal the toolbar.

## Fit manga to the screen

Open **Options → Smart fit** to trim blank borders and see the whole page at once. New manga use this setting by default. Your saved choices stay in place.

For full width, open the menu beside Smart fit and choose **Edge-to-edge**. On a tall page, tap again to see the bottom before moving to the next page. Smart fit may leave narrow margins when the page and screen have different proportions. Neither mode stretches the art. If a faint mark disappears, choose **Fit whole page** to see the uncropped original.

## Manage downloads and updates

Under **Downloads**, pause new jobs, retry failures or run downloads in the background. **Cancel all series** stops unfinished manga downloads across the queue. **Clear failed & queued** removes waiting, failed and cancelled entries. Completed books stay in the library.

Automatic checks run on Sunday at 10 PM and Monday at 6 PM India time by default. If you miss a check, Yomigami catches up when it reopens. You can choose a six-hour interval or disable automatic downloads for a series. Checks do not wake the Kindle.

## Quick highlights

Double-tap a paragraph in a text-based PDF or EPUB to highlight it. For more precise selection, hold the page and use the text viewer.
