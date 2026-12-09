from pathlib import Path
from playwright.sync_api import sync_playwright
import json, os
root=Path(__file__).resolve().parents[1]
html=(root/'index.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+ (root/'style.css').read_text()+'</style>')
for name in ('actions','campaign','profile','game','ui'):html=html.replace(f'<script src="src/{name}.js"></script>', '<script>'+ (root/f'src/{name}.js').read_text()+'</script>')
# Browser sandbox blocks all local navigation; use controlled storage shim to test UI persistence.
shim="<script>window.__profileStore ||= new Map(); Object.defineProperty(window,'localStorage',{configurable:true,value:{getItem:k=>window.__profileStore.get(k)??null,setItem:(k,v)=>window.__profileStore.set(k,v)}});</script>"
html=html.replace('<head>','<head>'+shim)
standalone=(root/'play.html').read_text().replace('<head>','<head>'+shim)
routes=[json.loads(line) for line in (root/'docs/v5-routes.jsonl').read_text().splitlines()]
with sync_playwright() as p:
        opts={'headless':True,'args':['--no-sandbox']}
        if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
        browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1100,'height':1000},accept_downloads=True);errors=[]
        page.on('pageerror',lambda e:errors.append(str(e)));page.set_content(html)
        page.locator('#mode').select_option('rogue');assert page.locator('#wave').inner_text()=='WAVE 1 / 7'
        page.locator('#seed').fill('-1');page.locator('#startSeed').click();assert 'Enter an integer' in page.locator('#seedStatus').inner_text()
        page.locator('#seed').fill('42');page.locator('#startSeed').click();assert '42' in page.locator('#story').inner_text()
        page.locator('#sound').click();assert page.locator('#sound').get_attribute('aria-pressed')=='true';page.locator('#sound').click()
        route=routes[0];saw_event=False;saw_gear=False
        for c in route['commands']:
            if c['kind']=='reward' and c['id']=='salvage':assert 'Sector event' in page.locator('#actionTitle').inner_text();saw_event=True
            page.locator(f'[data-action="{c["id"]}"]').click()
            if c['id']=='equipment':assert any(x in page.locator('#buildStats').inner_text() for x in ('Common','Rare','Epic'));saw_gear=True
        assert saw_event and saw_gear;assert page.locator('#status').inner_text()=='VICTORY';assert page.locator('#hp').inner_text()==f'{route["hp"]} / 70'
        assert '✓ Pathfinder' in page.locator('#achievementList').inner_text()
        with page.expect_download() as dl:page.locator('#exportReplay').click()
        saved=dl.value.path();record=json.loads(saved.read_text());assert record['version']==5 and record['seed']==42
        page.set_content(html);page.locator('#mode').select_option('rogue');assert '7 waves' in page.locator('#recordStatus').inner_text();assert '✓ Pathfinder' in page.locator('#achievementList').inner_text()
        page.locator('#replayFile').set_input_files(str(saved));page.wait_for_function("document.getElementById('replayStatus').textContent.includes('restored')");assert page.locator('#status').inner_text()=='VICTORY'
        page.locator('#mode').select_option('endless');assert '∞' in page.locator('#wave').inner_text();page.locator('#seed').fill('42');page.locator('#startSeed').click()
        for c in routes[1]['commands']:page.locator(f'[data-action="{c["id"]}"]').click()
        assert '10 waves' in page.locator('#recordStatus').inner_text();assert '✓ Survivor' in page.locator('#achievementList').inner_text()
        page.locator('[data-action="service"]').click();assert 'WAVE 11 / ∞'==page.locator('#wave').inner_text()
        page.set_viewport_size({'width':390,'height':844});assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth')
        page.set_viewport_size({'width':1100,'height':1000});page.locator('#mode').select_option('rogue');page.locator('#seed').fill('42');page.locator('#startSeed').click()
        for c in routes[0]['commands'][:8]:page.locator(f'[data-action="{c["id"]}"]').click()
        if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True,animations='disabled')
        page.set_content(standalone);assert page.locator('#status').inner_text()=='COMBAT';page.locator('#mode').select_option('rogue');assert page.locator('#wave').inner_text()=='WAVE 1 / 7';assert not errors,errors
        print('PASS: inlined modular and standalone pages, seed validation, audio toggle, gear, event branch, full Rogue victory, replay download/restore, achievement persistence (storage shim), 10 Endless waves, wave 11, mobile width, zero page errors.');browser.close()
