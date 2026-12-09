"""Responsive tactical-mode regression for GitHub CI and local Chromium."""
from pathlib import Path
import os
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
HTML = (ROOT / 'play.html').read_text()
MODES = ('training', 'standard', 'expert', 'adaptive', 'expedition', 'rogue', 'endless')
WIDTHS = (320, 360, 390, 600, 768, 1100)

with sync_playwright() as playwright:
    opts = {'headless': True, 'args': ['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):
        opts['executable_path'] = os.environ['CHROMIUM_PATH']
    browser = playwright.chromium.launch(**opts)
    page = browser.new_page()
    errors = []
    page.on('pageerror', lambda exc: errors.append(str(exc)))
    page.set_content(HTML)
    for width in WIDTHS:
        page.set_viewport_size({'width': width, 'height': 844})
        for mode in MODES:
            page.locator('#mode').select_option(mode)
            result = page.evaluate('''() => ({width: innerWidth, scroll: document.documentElement.scrollWidth,
              controls: document.querySelector('.controls').getBoundingClientRect().right,
              actions: [...document.querySelectorAll('.action')].map(e => e.getBoundingClientRect().right)})''')
            assert result['scroll'] <= width, (mode, width, result)
            assert result['controls'] <= width and all(x <= width for x in result['actions']), (mode, width, result)
    assert not errors, errors
    browser.close()
print(f'PASS: {len(MODES) * len(WIDTHS)} responsive mode/viewport combinations, zero horizontal overflow or page errors.')
