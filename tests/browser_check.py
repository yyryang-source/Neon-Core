from pathlib import Path
from playwright.sync_api import sync_playwright
import os
root=Path(__file__).resolve().parents[1]
html=(root/'index.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+ (root/'style.css').read_text()+'</style>')
for name in ('actions','campaign','profile','game','ui'):html=html.replace(f'<script src="src/{name}.js"></script>', '<script>'+ (root/f'src/{name}.js').read_text()+'</script>')
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1100,'height':1000});errors=[]
    page.on('pageerror',lambda exc: errors.append(str(exc)));page.set_content(html)
    assert page.locator('#status').inner_text()=='COMBAT'
    assert page.locator('#intent').inner_text()=='NEXT: 3 DAMAGE'
    assert page.locator('[data-action="burst"]').is_disabled()
    page.locator('[data-action="strike"]').hover();assert 'hull 33' in page.locator('#forecast').inner_text()
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    for action in ['strike','strike','strike','battery','strike','pulse','pulse','battery','pulse','pulse','burst']:page.locator(f'[data-action="{action}"]').click()
    assert page.locator('#status').inner_text()=='VICTORY';assert page.locator('#hp').inner_text()=='8 / 36'
    page.locator('#mode').select_option('expert');assert page.locator('#hp').inner_text()=='30 / 30';assert page.locator('#intent').inner_text()=='NEXT: 4 DAMAGE'
    page.locator('#reset').click();page.keyboard.press('1');assert page.locator('#focus').inner_text()=='1 / 3'
    page.keyboard.press('r');assert page.locator('#focus').inner_text()=='0 / 3'
    for _ in range(30):page.keyboard.press('4')
    assert page.locator('#status').inner_text()=='DEFEAT';page.get_by_text('Play again',exact=True).click();assert page.locator('#status').inner_text()=='COMBAT'
    page.set_viewport_size({'width':390,'height':844});assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth')
    assert not errors,errors
    print('PASS: initial state, locked Overdrive, forecast, full victory, difficulty, keyboard, focus, defeat, replay, mobile width, zero page errors.');browser.close()
