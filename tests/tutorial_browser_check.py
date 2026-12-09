from pathlib import Path
from playwright.sync_api import sync_playwright, expect
import os
root=Path(__file__).resolve().parents[1]
with sync_playwright() as p:
    opts={'headless':True,'args':['--no-sandbox']}
    if os.environ.get('CHROMIUM_PATH'):opts['executable_path']=os.environ['CHROMIUM_PATH']
    browser=p.chromium.launch(**opts);page=browser.new_page(viewport={'width':1280,'height':1000});errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)));page.set_content((root/'arena-play.html').read_text())
    page.get_by_role('button',name='Start tutorial',exact=False).click()
    title=page.locator('#lessonTitle');expect(title).to_have_text('Flight controls');expect(page.locator('#wave')).to_have_text('TRAINING')
    if os.environ.get('NEON_SCREENSHOT'):page.screenshot(path=os.environ['NEON_SCREENSHOT'],full_page=True)
    page.keyboard.down('d');expect(title).to_have_text('Aim and fire',timeout=4000);page.keyboard.up('d');page.wait_for_timeout(700)
    # Fixed center and smooth-follow camera: target is 180 world units to the right.
    box=page.locator('#arena').bounding_box();page.mouse.move(box['x']+box['width']/2+100,box['y']+box['height']/2);page.mouse.down();expect(title).to_have_text('Dash and evade',timeout=4000);page.mouse.up()
    page.keyboard.down('d');page.keyboard.press('Shift');expect(title).to_have_text('EMP pulse',timeout=4000);page.keyboard.up('d')
    page.keyboard.press('Space');expect(title).to_have_text('Camera controls',timeout=4000)
    page.locator('#camera').select_option('lead');expect(title).to_have_text('Live combat');page.wait_for_timeout(200)
    box=page.locator('#arena').bounding_box();page.mouse.move(box['x']+box['width']/2+150,box['y']+box['height']/2);page.mouse.down();expect(title).to_have_text('Upgrade your ship',timeout=8000);page.mouse.up()
    page.get_by_role('button',name='Rail amplifier',exact=False).click();expect(page.locator('#headline')).to_have_text('Flight training complete');expect(page.locator('#lessonBar')).to_have_attribute('value','7')
    page.get_by_role('button',name='Start mission',exact=False).click();expect(page.locator('#wave')).to_have_text('01 / 05');expect(page.locator('#remaining')).to_have_text('4 HOSTILES');expect(page.locator('#health')).to_have_text('120 / 120');expect(page.locator('#training')).to_be_hidden()
    page.locator('#tutorialStart').click();expect(title).to_have_text('Flight controls');page.locator('#retryLesson').click();expect(title).to_have_text('Flight controls');page.locator('#skipTutorial').click();expect(page.locator('#training')).to_be_hidden();expect(page.locator('#wave')).to_have_text('01 / 05')
    page.set_viewport_size({'width':390,'height':844});page.locator('#tutorialStart').click();assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth');assert not errors,errors
    print('PASS: seven practical exercises, completion, fresh mission, repeat, retry, skip, mobile layout, zero browser errors. Desktop input only.');browser.close()
