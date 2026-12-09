from pathlib import Path
from playwright.sync_api import sync_playwright, expect
import os
root=Path(__file__).resolve().parents[1]
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1280,'height':1000});errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    # set_content has an opaque origin. A controlled storage adapter tests the real settings code without relying on file-origin behavior.
    page.evaluate("""()=>{const data=new Map();Object.defineProperty(window,'localStorage',{configurable:true,value:{getItem:k=>data.get(k)??null,setItem:(k,v)=>data.set(k,v)}})}""")
    html=(root/'arena-play.html').read_text();page.set_content(html)
    headline=page.locator('#headline');choices=page.locator('#choices');stats=page.locator('#stats')
    def click(name):choices.get_by_role('button',name=name,exact=False).click()
    expect(headline).to_have_text('Launch mission');before=stats.inner_text();page.wait_for_timeout(1100);assert stats.inner_text()==before
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    click('Settings');expect(headline).to_have_text('Settings');page.locator('#settingsCamera').select_option('overview');page.locator('#settingsMotion').uncheck();page.locator('#settingsAudio').check();expect(page.locator('#camera')).to_have_value('overview');assert not page.locator('#motion').is_checked();assert page.locator('#sound').is_checked();assert page.evaluate("JSON.parse(localStorage.getItem('neon.arena.settings.v1')).camera")=='overview'
    click('Back');expect(headline).to_have_text('Launch mission');click('Controls');expect(headline).to_have_text('Flight controls');page.keyboard.press('Escape');expect(headline).to_have_text('Launch mission')
    click('Mission select');expect(headline).to_have_text('Select mission');click('Titan showdown');expect(headline).to_have_text('Launch mission');page.locator('#seed').fill('42');click('Launch');expect(page.locator('#wave')).to_have_text('05 / 05');expect(page.locator('#remaining')).to_have_text('1 HOSTILES');expect(page.locator('#boss')).to_be_visible()
    page.keyboard.press('Escape');expect(headline).to_have_text('Mission paused');before=stats.inner_text();click('Settings');page.locator('#settingsCamera').select_option('follow');page.wait_for_timeout(1100);assert stats.inner_text()==before;click('Back');expect(headline).to_have_text('Mission paused');click('Main menu');expect(headline).to_have_text('Abandon mission?');click('Cancel');expect(headline).to_have_text('Mission paused');assert stats.inner_text()==before;click('Resume');expect(page.locator('#overlay')).to_be_hidden()
    page.locator('#restart').click();expect(page.locator('#wave')).to_have_text('05 / 05');expect(page.locator('#seed')).to_have_value('42');page.locator('#home').click();expect(headline).to_have_text('Abandon mission?');click('Confirm exit');expect(headline).to_have_text('Launch mission');click('Mission select');click('Full operation');click('Launch');expect(page.locator('#wave')).to_have_text('01 / 05');expect(page.locator('#remaining')).to_have_text('4 HOSTILES');page.keyboard.press('Escape');click('Settings');click('Restore defaults');expect(page.locator('#settingsCamera')).to_have_value('lead');assert not page.locator('#settingsAudio').is_checked();click('Back');click('Resume')
    page.set_viewport_size({'width':390,'height':844});page.locator('#home').click();click('Confirm exit');click('Mission select');expect(headline).to_have_text('Select mission');assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth');click('Back');assert not errors,errors
    # Test terminal overlay with a controlled game-state fixture; no test hooks are shipped.
    fixture=html.replace("announce('WAVE 01 · SCOUT SWARM');requestAnimationFrame(frame);})();","window.__finishForTest=(phase)=>{game.wave=5;game.phase=phase;game.kills=23;game.shots=40;game.hits=30;game.time=35;game.p.hp=phase==='victory'?50:0;previous='';};announce('WAVE 01 · SCOUT SWARM');requestAnimationFrame(frame);})();")
    page.set_viewport_size({'width':1280,'height':1000});page.set_content(fixture);click('Launch');page.evaluate("__finishForTest('victory')");expect(headline).to_have_text('Core secured');expect(choices.locator('.result-grid')).to_contain_text('75%');expect(choices.locator('.result-grid')).to_contain_text('23');click('Play again');page.evaluate("__finishForTest('defeat')");expect(headline).to_have_text('Hull breached');expect(choices.locator('.result-grid')).to_contain_text('0 / 120');click('Main menu');expect(headline).to_have_text('Launch mission');assert not errors,errors
    print('PASS: main menu idle freeze, five-wave selection, boss drill, seed restart, pause/settings freeze, preference persistence (storage adapter), controls, cancel/confirm exit, defaults, mobile width, victory/defeat presentation (terminal-state fixture), zero page errors.');browser.close()
