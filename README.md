# Likely Home

A Chrome extension and native iPhone Share Extension for connecting what you find to Are.na. TypeSafe Jev moves the likeliest channels to the top without blocking the normal capture flow.

The Chrome extension lives at the repository root. The native iPhone app is in [`ios/`](ios/README.md).

## Set up Chrome

1. Install dependencies with `bun install`.
2. Build with `bun run build`.
3. Open `chrome://extensions`, enable Developer mode, choose **Load unpacked**, and select `.output/chrome-mv3`.
4. Open a page and click the extension icon. Connect your Are.na account.
5. Enter your TypeSafe Jev API key when prompted.

The extension requests Are.na's `write` scope because capture creates blocks and connections. It uses its built-in OAuth application with Authorization Code and PKCE, and does not ship a client secret.

## Use

- Click the toolbar button or press `Alt+A` to connect the current page.
- On a PDF, Likely Home opens a small capture window and reads the first six pages locally. Jev receives up to 4,000 characters to suggest channels. Scanned, protected, unreadable, or over-20-MB PDFs can still be saved by choosing channels manually.
- Select text, right-click, and choose **Connect selection to Are.na**.
- Right-click an image and choose **Connect image to Are.na**.
- On an Are.na block or channel page, open the extension to connect the existing item instead of creating a duplicate link block.

Channels appear in Are.na order first. Jev ranks the visible list in a separate request. Jev’s order is used even when it’s unsure, since its pick still beats recency. If Jev is unavailable, unconfigured, or slow, the original order remains.

## Verify

```sh
bun run verify:release
```

This is the release gate. It type-checks, runs unit tests, builds the production extension, loads that build into a clean Chrome profile, drives the real injected overlay, captures evidence, and only then creates the zip in `outputs/`. If any step fails, no new deliverable is copied.

## Current constraint

Screenshot capture is intentionally omitted until Are.na documents a supported upload route.

## Automated Chrome releases

See [Chrome Web Store releases](docs/chrome-publishing.md) for release-triggered submissions and the build-only/status actions.
