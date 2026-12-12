<p align="center"><img src="assets/icon.png" alt="Yomigami paper boat over an open book" width="146"></p>

# Yomigami

Read manga, PDFs and EPUBs on a jailbroken Kindle. Open **Yomigami** from your Kindle library like any other book. Your chapters, notes and reading progress stay on the device.

**[Download for Paperwhite 12](https://github.com/KapoorCommits/Yomigami/releases/latest)** · [Installation](docs/INSTALL.md) · [Reader guide](docs/READER_GUIDE.md) · [Report a problem](https://github.com/KapoorCommits/Yomigami/issues)

## On the Kindle

<img src="docs/images/kindle-home.png" alt="Yomigami on the first shelf of a Kindle Paperwhite" width="460">

| Library | Chapters | Reading manga |
| --- | --- | --- |
| ![Two books with bookmarks](docs/images/kindle-library.png) | ![Chapter list with Next 5](docs/images/kindle-chapters.png) | ![Smart fit with the toolbar hidden](docs/images/kindle-manga-reader.png) |

<details>
<summary>Books and PDF reading</summary>

| Find a book | Read a PDF |
| --- | --- |
| <img src="docs/images/kindle-books-library.png" alt="Book catalogs and import" width="300"> | <img src="docs/images/kindle-pdf.png" alt="HTTP Semantics open in the PDF reader" width="300"> |

</details>

Captured on a Paperwhite 12. The Home image shows the top shelf. The reading examples are *Sakamoto Days*, chapter 3, and [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110). Neither book ships with the app.

## What you can do

- **Read offline.** Search for manga, download one chapter, the next five or all missing chapters, and keep reading while the queue runs.
- **Fit the artwork.** Smart fit trims white borders and keeps the whole page visible. Edge-to-edge fills the width and lets you scroll taller pages.
- **Bring your own books.** Send a CBZ, PDF or EPUB over Wi-Fi, copy it over USB, or find a book in Project Gutenberg, Internet Archive or Open Textbook Library.
- **Pick up where you left off.** A bookmark marks your last page. Save highlights in text-based books and export notes as Markdown.
- **Set up each book separately.** Adjust reading direction, contrast, zoom and page fit. Change brightness, warmth and theme across the app.

## Install or update

Tested on a jailbroken **Kindle Paperwhite 12th generation running 5.18.5.0.1** with a working scriptlet launcher. Other devices are unverified. The ZIP does not jailbreak a Kindle.

1. Open [Releases](https://github.com/KapoorCommits/Yomigami/releases/latest). Choose the ZIP ending in **Install.zip** for a new Kindle or **Update.zip** for an existing copy. GitHub's automatic source ZIP is for developers.
2. If you're updating, close Yomigami and back up `yomigami/data` first.
3. Extract the ZIP on your computer and follow [the copy instructions](docs/INSTALL.md).

Yomigami bundles a private KOReader runtime and the Rakuyomi manga engine. You can update a separate KOReader installation independently.

## Limits

Sources can go offline. Scheduled checks run while Yomigami is open and catch up after you reopen it. The passcode locks the interface but does not encrypt files. Scans need selectable text for highlighting. DRM is unsupported.

The [experimental browser](docs/BROWSER.md) needs a separate engine image. The reader ZIP includes the integration scripts only. The [Mac companion](remote-browser/README.md) is a developer preview.

## Build and contribute

See [BUILDING.md](docs/BUILDING.md) for setup, packaging and tests, and [CHANGELOG.md](CHANGELOG.md) for changes. Bug reports are most useful with your Kindle model, firmware, Yomigami version and steps to reproduce the problem. Remove account details from logs before sharing them.

Pull requests are welcome. [@KapoorCommits](https://github.com/KapoorCommits) reviews changes before they merge. See [CONTRIBUTING.md](CONTRIBUTING.md) and [GOVERNANCE.md](GOVERNANCE.md).

## Credits and license

Built on [KOReader](https://github.com/koreader/koreader) for device support and rendering, and [Rakuyomi](https://github.com/tachibana-shin/rakuyomi) for the manga engine. Thanks also to Aidoku's source maintainers and the upstream libraries these projects depend on.

Yomigami is licensed under [AGPL-3.0-or-later](LICENSE). Bundled components keep their own licenses. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the [release source notes](docs/RELEASE-SOURCES.md).
