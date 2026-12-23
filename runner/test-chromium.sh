#!/usr/bin/env bash
# Proves that a project on the Playwright version of the image uses the Chromium of the image:
# `playwright install` downloads nothing, and a page opens. Runs inside the image.
#
#   docker run --rm -v "$PWD/runner/test-chromium.sh:/test.sh:ro" <image> bash /test.sh 1.59.0
set -euo pipefail

version="$1"
cd "$(mktemp -d)"
npm install --silent --no-audit --no-fund "playwright@$version"

output="$(npx playwright install --only-shell chromium 2>&1)"
if [ -n "$output" ]; then
  echo "playwright install had something to do: the image does not hold the browser of $version" >&2
  echo "$output" >&2
  exit 1
fi

node -e '
  const { chromium } = require("playwright");
  (async () => {
    const browser = await chromium.launch();
    const page = await browser.newPage();
    await page.setContent("<title>ok</title><p>\u00e9\u4e2d\ud83d\ude42</p>");
    const title = await page.title();
    const size = (await page.screenshot()).length;
    console.log("Chromium", browser.version(), "opened a page:", title, "screenshot:", size, "bytes");
    await browser.close();
    process.exitCode = title === "ok" && size > 1000 ? 0 : 1;
  })();
'
