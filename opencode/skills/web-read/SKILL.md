---
name: web-read
description: Use when a web page must be checked, debugged or proven working without a real browser - opens it in the phone's chrome through puppeteer-core, waits for the page, and reports console lines, page errors, failed requests, the live DOM state and a screenshot.
---

# Reading a web page

One-shot chrome flags are not enough for a page that does async work: they
dump at the load event, before the page finishes starting. A real page
handle can wait, click and read.

## The recipe

```js
import { createRequire } from "node:module";
const require = createRequire("/root/.local/share/mise/installs/node/lts/lib/node_modules/");
const puppeteer = require("puppeteer-core");
const browser = await puppeteer.launch({
  executablePath: "/root/.cache/ms-playwright/chromium_headless_shell-1259/chrome-headless-shell-linux-arm64/chrome-headless-shell",
  headless: "shell",
  args: ["--no-sandbox", "--disable-gpu"],
});
const page = await browser.newPage();
await page.setViewport({ width: 420, height: 900 });
page.on("console", (m) => console.log("CONSOLE", m.type(), m.text()));
page.on("pageerror", (e) => console.log("PAGEERROR", e.message));
page.on("requestfailed", (r) => console.log("REQ-FAILED", r.url()));
page.on("response", (r) => { if (r.status() >= 400) console.log("HTTP", r.status(), r.url()); });
await page.goto(url, { waitUntil: "domcontentloaded", timeout: 30000 });
await new Promise((r) => setTimeout(r, 6000));
console.log(await page.evaluate(() => document.title));
await page.screenshot({ path: "live.png" });
await browser.close();
```

`/root/subnet/subnet-engine/engine-console/web-interface/web-read.mjs` is this script ready
to run: `node web-read.mjs [url] [wait-ms]`.

## What goes wrong without it

- `--headless=new` and `--virtual-time-budget` produce no output with this
  chrome build; plain `--headless --dump-dom` works but dumps too early.
- `favicon.ico` is always a 404 on these pages - not a bug.
- A page that reports itself (title, an error box) is easier to debug: read
  those first, then the DOM counts.
- Always close the browser in a `finally`: a leaked chrome holds the profile
  lock and the next run hangs silently.
