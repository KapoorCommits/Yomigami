# Remote browser prototype

This runs a separate browser on the Mac and displays its page inside Yomigami's
Kindle browser. Website JavaScript runs on the Mac. Keep the Mac awake and on the same network while reading.

## Using the paired development Kindle

1. Keep the Mac awake and both devices connected to Wi-Fi.
2. In Yomigami, open **+ > Remote browser (Mac)**.
3. Use the top address field to open a website. Tap the displayed page to click.
4. To enter text, tap the remote page's field, type in the local box underneath,
   and press **Send**. Use **Enter** to submit only when ready.
5. Use the Kindle toolbar's **Exit** to return to Yomigami.

**Back**, **Next**, **Reload**, **Up**, **Down**, and **Tabs** control the Mac page.
Typing is masked in the local box by default. **Show** reveals it locally. Sent
text is cleared from that box. The Mac browser retains its own separate session.

The Mac companion and tunnel must be running. Their current launch is manual;
this is not yet a packaged, automatically reconnecting feature. Mac sleep or Wi-Fi
loss interrupts the connection. Logging in and browser compatibility still need
owner testing. Downloads remain on the Mac, with no automatic Kindle import yet.

## Developer setup

Run `node remote-browser/server.mjs` with Node 22 or newer. By default it launches
installed Helium with a separate profile under
`~/Library/Application Support/Yomigami Remote Browser/profile`.
`YOMIGAMI_REMOTE_EXECUTABLE` can select another local Chromium browser executable.
The server binds only to `127.0.0.1:18889`. The private `connection.json` contains a
random per-session pairing URL; do not commit, publish, or print it into logs.
The profile and pairing data stay outside this repository.

The Kindle needs a separately managed SSH reverse tunnel from its loopback port 18889 to the Mac's loopback port 18889. Keep both ends local. Put the temporary pairing URL in `yomigami/data/remote-browser-url` on the Kindle and remove it when finished. Stop the companion with Ctrl-C and close the tunnel separately. Do not publish the pairing URL or profile.
