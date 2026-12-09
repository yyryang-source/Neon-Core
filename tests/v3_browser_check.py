from pathlib import Path
from playwright.sync_api import sync_playwright
import os,json,tempfile
root=Path(__file__).resolve().parents[1]
html=(root/'index.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+ (root/'style.css').read_text()+'</style>')
for name in ('actions','campaign','profile','game','ui'):html=html.replace(f'<script src="src/{name}.js"></script>', '<script>'+ (root/f'src/{name}.js').read_text()+'</script>')
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1100,'height':1000},accept_downloads=True);errors=[]
    page.on('pageerror',lambda exc: errors.append(str(exc)));page.set_content(html)
    page.locator('#mode').select_option('adaptive');assert page.locator('#hp').inner_text()=='42 / 42'
    for _ in range(2):page.locator('[data-action="strike"]').click()
    assert 'Counterfire' in page.locator('#tactic').inner_text();assert page.locator('#intent').inner_text()=='NEXT: 4 DAMAGE'
    page.locator('#forecastToggle').uncheck();assert not page.locator('.forecast').is_visible();assert not page.locator('.prediction').first.is_visible()
    page.locator('#forecastToggle').check();assert page.locator('.forecast').is_visible()
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    with tempfile.TemporaryDirectory() as d:
        f=Path(d)/'replay.json'
        with page.expect_download() as download:page.locator('#exportReplay').click()
        download.value.save_as(f);record=json.loads(f.read_text());assert record['version']==3 and len(record['commands'])==2
        before=page.locator('#hp').inner_text();page.locator('#reset').click();assert page.locator('#hp').inner_text()=='42 / 42'
        page.locator('#replayFile').set_input_files(f);page.wait_for_function("document.getElementById('replayStatus').textContent.includes('successfully')")
        assert page.locator('#hp').inner_text()==before;assert 'Counterfire' in page.locator('#tactic').inner_text()
        f.write_text('{"version":3,"mode":"adaptive","commands":[{"kind":"reward","id":"battery"}]}');page.locator('#replayFile').set_input_files(f);page.wait_for_function("document.getElementById('replayStatus').textContent.includes('rejected')")
        assert page.locator('#hp').inner_text()==before
    for action in ['strike','battery','strike','pulse','pulse','battery','pulse','pulse','burst']:page.locator(f'[data-action="{action}"]').click()
    assert page.locator('#status').inner_text()=='VICTORY';assert page.locator('#hp').inner_text()=='14 / 42'
    page.set_viewport_size({'width':390,'height':844});assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth');assert not errors,errors
    print('PASS: Adaptive counterfire, forecast visibility, replay download, reset, replay restore, invalid replay rejection, victory, mobile width, zero page errors.');browser.close()
