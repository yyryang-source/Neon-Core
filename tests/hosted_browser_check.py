"""Exercise the actual modular pages and native storage on a local HTTP origin.
CI requires real HTTP support; a restricted local runner reports an explicit skip.
"""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
import os
from playwright.sync_api import sync_playwright, expect, Error

ROOT = Path(__file__).resolve().parents[1]
class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

server = ThreadingHTTPServer(('127.0.0.1', 0), partial(QuietHandler, directory=str(ROOT)))
thread = Thread(target=server.serve_forever, daemon=True)
thread.start()
url = f'http://127.0.0.1:{server.server_port}/'
try:
    with sync_playwright() as p:
        opts = {'headless': True, 'args': ['--no-sandbox']}
        if os.environ.get('CHROMIUM_PATH'):
            opts['executable_path'] = os.environ['CHROMIUM_PATH']
        browser = p.chromium.launch(**opts)
        page = browser.new_page(viewport={'width': 1280, 'height': 1000})
        errors = []
        page.on('pageerror', lambda exc: errors.append(str(exc)))
        try:
            response = page.goto(url, timeout=10000)
        except Error as exc:
            if not os.environ.get('CI') and 'ERR_BLOCKED_BY_ADMINISTRATOR' in str(exc):
                print('SKIP: local browser policy blocks HTTP origin. GitHub CI must run the native-storage gate.')
                browser.close()
                raise SystemExit(0)
            raise
        assert response and response.ok
        expect(page.locator('#status')).to_have_text('COMBAT')
        page.get_by_role('link', name='PLAY ARENA', exact=False).click()
        expect(page.locator('#headline')).to_have_text('Launch mission')
        choices = page.locator('#choices')
        def click(name):
            choices.get_by_role('button', name=name, exact=False).click()
        click('Loadout')
        page.locator('#loadout-weapon').select_option('siege')
        page.locator('#loadout-armor').select_option('heavy')
        click('Back')
        page.locator('#seed').fill('42')
        click('Launch')
        expect(page.locator('#health')).to_have_text('140 / 140')
        page.keyboard.press('Escape')
        click('Save & return')
        expect(page.locator('#headline')).to_have_text('Launch mission')
        page.reload()
        click('Continue checkpoint')
        expect(page.locator('#health')).to_have_text('140 / 140')
        expect(page.locator('#seed')).to_have_value('42')
        expect(page.locator('#gearStatus')).to_contain_text('Aegis plating')
        assert not errors, errors
        browser.close()
        print('PASS: actual HTTP-served tactical and Arena source pages, navigation, native localStorage across reload, restored seed and loadout, zero page errors.')
finally:
    server.shutdown()
    server.server_close()
