# Optional browser

Yomigami 0.6.0 includes the launcher and touch controls. Chromium requires a separate, compatible engine image. This is experimental and there is no one-click browser installer. The reader works without it.

The launcher reads the absolute path of an already prepared image from `yomigami/browser/engine.path`. The update preserves this file. **Browser** opens a page and **Exit** returns to the library. See the [Mac companion](../remote-browser/README.md) for the development setup.

The tested engine is based on [kbrowser](https://github.com/vovnit/kbrowser) v0.1.3. The image and browser profile are excluded from this release. On the development Paperwhite the test page opened and the keyboard passed rapid typing and dialog checks. Login to X and other sites is unverified. Avoid sensitive accounts on experimental builds.
