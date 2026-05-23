from playwright.sync_api import sync_playwright

URL = 'http://127.0.0.1:7357'
FULL = r'D:\Code_project\allflow\today_page_full.png'
DETAIL = r'D:\Code_project\allflow\today_page_detail.png'
NAV = r'D:\Code_project\allflow\today_page_nav.png'

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page(viewport={"width": 1440, "height": 2200}, device_scale_factor=1)
    page.goto(URL, wait_until='networkidle')
    page.screenshot(path=FULL, full_page=True)
    page.screenshot(path=DETAIL, clip={"x": 0, "y": 0, "width": 1440, "height": 1200})
    page.screenshot(path=NAV, clip={"x": 0, "y": 1900, "width": 1440, "height": 300})
    browser.close()
