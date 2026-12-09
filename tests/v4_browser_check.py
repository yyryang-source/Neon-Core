from pathlib import Path
from playwright.sync_api import sync_playwright
import os
root=Path(__file__).resolve().parents[1]
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1100,'height':1000});errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)));page.set_content((root/'play.html').read_text())
    page.locator('#mode').select_option('expedition');assert page.locator('#wave').inner_text()=='WAVE 1 / 5'
    for action in ['strike','strike','strike','bulwark']:page.locator(f'[data-action="{action}"]').click()
    assert 'Reflector' in page.locator('#moduleState').inner_text();assert 'FORTIFY' in page.locator('#intent').inner_text()
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    for action in ['charge','pulse','pulse','burst','battery','pulse','module','pulse','battery','pulse','module','pulse','pulse','battery','module','burst','pulse','module','strike']:
        page.locator(f'[data-action="{action}"]').click()
        if action=='module' and page.locator('#status').inner_text()=='COMBAT':assert page.locator('[data-action="module"]').is_disabled()
    assert page.locator('#status').inner_text()=='VICTORY';assert page.locator('#hp').inner_text()=='29 / 60';assert page.locator('#wave').inner_text()=='WAVE 5 / 5'
    page.locator('#reset').click();assert page.locator('#wave').inner_text()=='WAVE 1 / 5';assert page.locator('[data-action="module"]').count()==0
    page.set_viewport_size({'width':390,'height':844});assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth');assert not errors,errors
    print('PASS: five-wave expedition, module selection, fortify intent, cooldown lock, complete victory, restart, mobile width, zero page errors.');browser.close()
