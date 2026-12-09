from pathlib import Path
from playwright.sync_api import sync_playwright
import os
root=Path(__file__).resolve().parents[1]
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1280,'height':960});errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)));page.set_content((root/'arena-play.html').read_text());page.get_by_role('button',name='Launch').click();page.wait_for_timeout(200)
    assert page.locator('#wave').inner_text()=='01 / 05';assert page.locator('#remaining').inner_text()=='4 HOSTILES';assert page.locator('#overlay').is_hidden()
    # Check the minimap actually moves in response to keyboard input.
    position='''e=>{const d=e.getContext('2d').getImageData(0,0,e.width,e.height).data;let n=0,x=0;for(let i=0;i<d.length;i+=4){if(d[i]===100&&d[i+1]===248&&d[i+2]===230){n++;x+=(i/4)%e.width;}}return x/n;}''';before=page.locator('#minimap').evaluate(position);page.keyboard.down('d');page.wait_for_timeout(650);page.keyboard.up('d');after=page.locator('#minimap').evaluate(position);assert after>before+10
    page.keyboard.down('Shift');page.wait_for_timeout(120);page.keyboard.up('Shift');assert page.locator('#dash').inner_text()!='READY'
    page.keyboard.press('Space');page.wait_for_timeout(100);assert page.locator('#pulse').inner_text()!='READY'
    box=page.locator('#arena').bounding_box();page.mouse.move(box['x']+box['width']*.7,box['y']+box['height']*.5);page.mouse.down();page.wait_for_timeout(300);page.mouse.up();assert int(page.locator('#stats').inner_text().split(' · ')[1].split()[0])>0
    page.locator('#camera').select_option('overview');page.wait_for_timeout(450);assert page.locator('#camera').input_value()=='overview'
    page.locator('#camera').select_option('deadzone');page.locator('#camera').select_option('follow');page.locator('#camera').select_option('lead');page.wait_for_timeout(150)
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    page.keyboard.press('Escape');page.locator('#overlay').wait_for(state='visible');assert page.locator('#headline').inner_text()=='Mission paused';stats=page.locator('#stats').inner_text();page.wait_for_timeout(1100);assert page.locator('#stats').inner_text()==stats
    page.get_by_role('button',name='Resume').last.click();page.locator('#overlay').wait_for(state='hidden');page.locator('#seed').fill('42');page.locator('#restart').click();assert page.locator('#seed').input_value()=='42';assert page.locator('#health').inner_text()=='120 / 120'
    page.set_viewport_size({'width':390,'height':844});assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth');assert not errors,errors
    print('PASS: start, keyboard movement/minimap, dash, EMP, pointer firing, four camera modes, pause, resume, seed restart, mobile layout, zero page errors. Desktop keyboard/mouse controls only.');browser.close()
