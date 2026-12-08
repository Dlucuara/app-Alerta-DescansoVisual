"""Generates the app icons from assets/app_icon.png (1024 px, transparent).

Run from app/:  py tool/make_icons.py   (needs Pillow)

Outputs:
  windows/runner/resources/app_icon.ico  window, taskbar and .exe icon
  assets/tray_icon.png                   system tray icon (64 px)
"""
from PIL import Image

master = Image.open('assets/app_icon.png').convert('RGBA')

ico_sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
master.save(
    'windows/runner/resources/app_icon.ico',
    sizes=[(s, s) for s in ico_sizes],
)

master.resize((64, 64), Image.LANCZOS).save('assets/tray_icon.png')
print('icons written')
