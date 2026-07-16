from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGB", (SIZE, SIZE), "#FBF6EC")
draw = ImageDraw.Draw(img)

cx, cy = SIZE // 2, SIZE // 2 + 60

# Branch (flat horizontal bar).
branch_y = cy + 280
draw.rounded_rectangle([cx - 460, branch_y - 30, cx + 460, branch_y + 30], radius=30, fill="#65883F")

# Bird body: rounded flat shape filling most of the tile, clay-terracotta.
body_w, body_h = 620, 560
bx0 = cx - body_w // 2
by0 = branch_y - body_h + 60
draw.ellipse([bx0, by0, bx0 + body_w, by0 + body_h], fill="#D3703F")

# Head (larger circle offset up-left).
head_r = 205
hx, hy = cx - 90, by0 + 60
draw.ellipse([hx - head_r, hy - head_r, hx + head_r, hy + head_r], fill="#D3703F")

# Beak (flat triangle).
draw.polygon([
    (hx - head_r + 15, hy + 15),
    (hx - head_r - 130, hy + 60),
    (hx - head_r + 15, hy + 105),
], fill="#E5A845")

# Eye (flat dark circle).
draw.ellipse([hx - 30, hy - 45, hx + 45, hy + 30], fill="#2B1F16")

# Wing accent (flat moss-green shape).
draw.ellipse([bx0 + 170, by0 + 210, bx0 + 500, by0 + 470], fill="#65883F")

img.save("/tmp/perch_icon.png")
print("saved")
