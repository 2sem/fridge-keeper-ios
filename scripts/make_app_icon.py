"""앱 아이콘 생성: python3 scripts/make_app_icon.py Resources/App/Assets.xcassets/AppIcon.appiconset/AppIcon.png"""
import sys
from PIL import Image, ImageDraw

S = 1024
img = Image.new("RGB", (S, S))
top, bottom = (52, 211, 153), (16, 150, 139)
for y in range(S):
    t = y / (S - 1)
    img.paste(tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)), (0, y, S, y + 1))

d = ImageDraw.Draw(img)
# 냉장고 몸체
body = (282, 170, 742, 874)
d.rounded_rectangle(body, radius=70, fill=(255, 255, 255))
d.rectangle((282, 420, 742, 440), fill=(16, 150, 139))  # 냉동실 경계
d.rounded_rectangle((350, 260, 380, 360), radius=15, fill=(16, 150, 139))  # 손잡이
d.rounded_rectangle((350, 500, 380, 660), radius=15, fill=(16, 150, 139))
# 알람 배지
cx, cy, r = 700, 760, 165
d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 107, 87), outline=(255, 255, 255), width=28)
d.line((cx, cy, cx, cy - 95), fill=(255, 255, 255), width=30)
d.line((cx, cy, cx + 70, cy + 40), fill=(255, 255, 255), width=30)
d.ellipse((cx - 22, cy - 22, cx + 22, cy + 22), fill=(255, 255, 255))
img.save(sys.argv[1])
