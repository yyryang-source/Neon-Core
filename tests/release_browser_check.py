from pathlib import Path
from playwright.sync_api import sync_playwright, expect
import os,json
root=Path(__file__).resolve().parents[1]
html=(root/'arena-play.html').read_text()
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts); context=browser.new_context(viewport={'width':1280,'height':1000});page=context.new_page();errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    # Route fulfillment supplies a normal HTTPS origin and genuine localStorage without a live server.
    context.route('https://neon-core.test/**',lambda route:route.fulfill(status=200,content_type='text/html',body=html))
    real_storage=True
    try:page.goto('https://neon-core.test/arena')
    except Exception as exc:
        if 'ERR_BLOCKED_BY_ADMINISTRATOR' not in str(exc):raise
        real_storage=False;page.close();page=context.new_page();page.on('pageerror',lambda e:errors.append(str(e)))
        page.evaluate("""()=>{const data={};window.__testStore=data;Object.defineProperty(window,'localStorage',{configurable:true,value:{getItem:k=>data[k]??null,setItem:(k,v)=>data[k]=v}})}""");page.set_content(html)
    choices=page.locator('#choices');head=page.locator('#headline')
    def click(name):choices.get_by_role('button',name=name,exact=False).click()
    click('Loadout');page.locator('#loadout-weapon').select_option('siege');page.locator('#loadout-armor').select_option('heavy');click('Back');page.locator('#seed').fill('42');click('Launch');expect(page.locator('#health')).to_have_text('140 / 140');expect(page.locator('#gearStatus')).to_contain_text('Siege cannon');page.keyboard.press('Escape');click('Save & return');expect(head).to_have_text('Launch mission');
    if real_storage:page.reload()
    else:
        stored=page.evaluate('window.__testStore');page.close();page=context.new_page();page.on('pageerror',lambda e:errors.append(str(e)));page.evaluate("""data=>{window.__testStore=data;Object.defineProperty(window,'localStorage',{configurable:true,value:{getItem:k=>data[k]??null,setItem:(k,v)=>data[k]=v}})}""",stored);page.set_content(html);choices=page.locator('#choices');head=page.locator('#headline')
    click('Continue checkpoint');expect(page.locator('#health')).to_have_text('140 / 140');expect(page.locator('#seed')).to_have_value('42');expect(page.locator('#gearStatus')).to_contain_text('Aegis plating')
    page.keyboard.press('Escape');click('Settings');page.locator('#settingsMusic').check();assert page.evaluate("JSON.parse(localStorage.getItem('neon.arena.loadout.v1')).music") is True;page.locator('#settingsMusic').uncheck();click('Back');click('Main menu');click('Confirm exit');expect(head).to_have_text('Launch mission');assert choices.get_by_role('button',name='Continue checkpoint',exact=False).count()==0
    # Touch controls and gamepad are tested using browser-generated/simulated input, not physical hardware.
    pos='''e=>{const d=e.getContext('2d').getImageData(0,0,e.width,e.height).data;let n=0,x=0;for(let i=0;i<d.length;i+=4){if(d[i]===100&&d[i+1]===248&&d[i+2]===230){n++;x+=(i/4)%e.width;}}return x/n;}'''
    touch=browser.new_context(viewport={'width':390,'height':844},has_touch=True);m=touch.new_page();m.on('pageerror',lambda e:errors.append(str(e)));m.set_content(html);m.locator('#choices').get_by_role('button',name='Launch',exact=False).click();expect(m.locator('#touchControls')).to_be_visible();m.locator('#movePad').scroll_into_view_if_needed();b=m.locator('#movePad').bounding_box();before=m.locator('#minimap').evaluate(pos);m.mouse.move(b['x']+b['width']*.88,b['y']+b['height']/2);m.mouse.down();m.wait_for_timeout(650);m.mouse.up();after=m.locator('#minimap').evaluate(pos);assert after>before+10,(before,after)
    b=m.locator('#aimPad').bounding_box();m.mouse.move(b['x']+b['width']*.88,b['y']+b['height']/2);m.mouse.down();m.wait_for_timeout(300);m.mouse.up();assert int(m.locator('#stats').inner_text().split(' · ')[1].split()[0])>0
    m.locator('#touchDash').tap();m.wait_for_timeout(100);assert m.locator('#dash').inner_text()!='READY';m.locator('#touchPulse').tap();m.wait_for_timeout(100);assert m.locator('#pulse').inner_text()!='READY';assert m.evaluate('document.documentElement.scrollWidth <= window.innerWidth');touch.close()
    # Mock the standard gamepad API, including rising-edge inputs.
    g=browser.new_page(viewport={'width':1280,'height':960});g.on('pageerror',lambda e:errors.append(str(e)));g.evaluate("""()=>{window.mockPad={mapping:'standard',axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false}))};Object.defineProperty(navigator,'getGamepads',{value:()=>[window.mockPad]});}""");g.set_content(html);g.locator('#choices').get_by_role('button',name='Launch',exact=False).click();before=g.locator('#minimap').evaluate(pos);g.evaluate('mockPad.axes[0]=1');g.wait_for_timeout(650);g.evaluate('mockPad.axes[0]=0');assert g.locator('#minimap').evaluate(pos)>before+10;g.evaluate('mockPad.buttons[9].pressed=true');expect(g.locator('#headline')).to_have_text('Mission paused');g.evaluate('mockPad.buttons[9].pressed=false');g.wait_for_timeout(100);g.evaluate('mockPad.buttons[9].pressed=true');expect(g.locator('#overlay')).to_be_hidden();assert not errors,errors
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    print('PASS: loadout selection, checkpoint save and storage restore across page instances (real HTTPS origin if allowed, otherwise controlled adapter), abandon clears checkpoint, music preference, touch-pad movement/fire/dash/EMP, mocked standard gamepad movement and pause, zero page errors.');browser.close()
