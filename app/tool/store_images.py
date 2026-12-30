"""Finishes the store images that store_images_test.dart draws.

Run from app/:  py tool/store_images.py   (needs Pillow)

Removes the alpha channel (Google Play rejects it), adds the icons of both
stores and checks the size of every file.
"""
from pathlib import Path

from PIL import Image, ImageFilter

OUT = Path('../store/images')
SIZES = {'phone': (1080, 1920), 'pc': (1920, 1080), 'feature': (1024, 500)}

for path in sorted(OUT.glob('*/*.png')):
    image = Image.open(path)
    expected = SIZES[path.name.split('-')[0]]
    assert image.size == expected, f'{path}: {image.size}, not {expected}'
    image.convert('RGB').save(path, optimize=True)

# Google Play rounds the corners itself, so it needs a full square: the same
# art, larger and blurred, fills the corners. The Microsoft Store shows the
# icon as it is.
icon = Image.open('assets/app_icon.png').convert('RGBA')
large = icon.resize((1400, 1400), Image.LANCZOS).crop((188, 188, 1212, 1212))
square = large.filter(ImageFilter.GaussianBlur(24))
square.putalpha(255)
square.paste(icon, (0, 0), icon.getchannel('A').filter(ImageFilter.MinFilter(9)).filter(ImageFilter.GaussianBlur(5)))
square.resize((512, 512), Image.LANCZOS).save(OUT / 'google-play-icon.png')
icon.resize((300, 300), Image.LANCZOS).save(OUT / 'microsoft-store-icon.png')

files = list(OUT.rglob('*.png'))
print(len(files), 'images,', sum(f.stat().st_size for f in files) // 1024, 'KB')
