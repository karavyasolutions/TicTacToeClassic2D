import os
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

os.makedirs('assets/images', exist_ok=True)
os.makedirs('branding', exist_ok=True)

def draw_neon_space_background(width, height):
    img = Image.new("RGBA", (width, height), (8, 10, 22, 255))
    draw = ImageDraw.Draw(img)

    # Radial glows (Blue top-left, Red top-right)
    cx1, cy1 = width * 0.15, height * 0.15
    cx2, cy2 = width * 0.85, height * 0.15

    max_r = max(width, height) * 1.3
    for r in range(int(max_r), 0, -12):
        factor = r / max_r
        b_alpha = int(max(0, 140 * (1.0 - factor)))
        draw.ellipse([cx1 - r, cy1 - r, cx1 + r, cy1 + r], fill=(0, 120, 255, b_alpha // 5))
        r_alpha = int(max(0, 140 * (1.0 - factor)))
        draw.ellipse([cx2 - r, cy2 - r, cx2 + r, cy2 + r], fill=(255, 20, 80, r_alpha // 5))

    # Sunburst rays / light streaks
    num_rays = 32
    for i in range(num_rays):
        angle = (i * 2 * math.pi) / num_rays
        x_end = width * 0.5 + math.cos(angle) * max_r
        y_end = height * 0.5 + math.sin(angle) * max_r
        color = (0, 200, 255, 14) if i < num_rays // 2 else (255, 40, 100, 14)
        draw.line([width * 0.5, height * 0.5, x_end, y_end], fill=color, width=2)

    return img

def draw_3d_x(draw, center, size, color=(0, 210, 255, 255), shadow=(0, 100, 255, 180)):
    cx, cy = center
    s = size * 0.4
    # Shadow
    for offset in range(6, 0, -2):
        sw = int(s * 0.35)
        draw.line([cx - s + offset, cy - s + offset, cx + s + offset, cy + s + offset], fill=(0, 50, 150, 40), width=sw)
        draw.line([cx - s + offset, cy + s + offset, cx + s + offset, cy - s + offset], fill=(0, 50, 150, 40), width=sw)

    # Main X strokes
    w = int(s * 0.35)
    # Glow pass
    for gw in range(w + 12, w, -2):
        draw.line([cx - s, cy - s, cx + s, cy + s], fill=(shadow[0], shadow[1], shadow[2], 40), width=gw)
        draw.line([cx - s, cy + s, cx + s, cy - s], fill=(shadow[0], shadow[1], shadow[2], 40), width=gw)

    draw.line([cx - s, cy - s, cx + s, cy + s], fill=color, width=w)
    draw.line([cx - s, cy + s, cx + s, cy - s], fill=color, width=w)

    # Highlight
    hw = max(2, w // 4)
    draw.line([cx - s + 4, cy - s + 4, cx + s - 4, cy + s - 4], fill=(255, 255, 255, 220), width=hw)
    draw.line([cx - s + 4, cy + s - 4, cx + s - 4, cy - s + 4], fill=(255, 255, 255, 220), width=hw)

def draw_3d_o(draw, center, size, color=(255, 45, 85, 255), shadow=(200, 20, 50, 180)):
    cx, cy = center
    r = size * 0.38
    w = int(r * 0.4)

    # Shadow/Glow layers
    for gw in range(w + 14, w, -2):
        draw.ellipse([cx - r - gw/2, cy - r - gw/2, cx + r + gw/2, cy + r + gw/2], outline=(shadow[0], shadow[1], shadow[2], 30), width=int(gw))

    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=w)
    # Highlight arc
    draw.arc([cx - r + 3, cy - r + 3, cx + r - 3, cy + r - 3], start=200, end=340, fill=(255, 255, 255, 220), width=max(2, w // 3))

def generate_tilted_board_image(size=512):
    # Base background
    bg = draw_neon_space_background(size, size)

    # Create board layer for 3D tilt/perspective
    board_sz = int(size * 0.72)
    b_img = Image.new("RGBA", (board_sz, board_sz), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(b_img)

    # Board outer container with rounded corners and glowing cyan border
    # Since Pillow 7 doesn't have rounded_rectangle, we draw it manually with arcs/rects
    rad = 40
    b_draw.rectangle([rad, 0, board_sz - rad, board_sz], fill=(12, 16, 32, 250))
    b_draw.rectangle([0, rad, board_sz, board_sz - rad], fill=(12, 16, 32, 250))
    b_draw.pieslice([0, 0, 2*rad, 2*rad], 180, 270, fill=(12, 16, 32, 250))
    b_draw.pieslice([board_sz - 2*rad, 0, board_sz, 2*rad], 270, 360, fill=(12, 16, 32, 250))
    b_draw.pieslice([0, board_sz - 2*rad, 2*rad, board_sz], 90, 180, fill=(12, 16, 32, 250))
    b_draw.pieslice([board_sz - 2*rad, board_sz - 2*rad, board_sz, board_sz], 0, 90, fill=(12, 16, 32, 250))

    # Cyan border glow & line
    border_w = 8
    b_draw.arc([0, 0, 2*rad, 2*rad], 180, 270, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([board_sz - 2*rad, 0, board_sz, 2*rad], 270, 360, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([0, board_sz - 2*rad, 2*rad, board_sz], 90, 180, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([board_sz - 2*rad, board_sz - 2*rad, board_sz, board_sz], 0, 90, fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([rad, 0, board_sz - rad, 0], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([rad, board_sz, board_sz - rad, board_sz], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([0, rad, 0, board_sz - rad], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([board_sz, rad, board_sz, board_sz - rad], fill=(0, 220, 255, 255), width=border_w)

    # Grid lines (3x3)
    step = board_sz / 3.0
    grid_w = 6
    for i in range(1, 3):
        gx = int(i * step)
        b_draw.line([gx, 16, gx, board_sz - 16], fill=(0, 200, 255, 230), width=grid_w)
        gy = int(i * step)
        b_draw.line([16, gy, board_sz - 16, gy], fill=(0, 200, 255, 230), width=grid_w)

    # Place pieces exactly as in the reference image:
    # Top-Left (0,0): Blue X
    # Top-Center (1,0): Red O
    # Top-Right (2,0): Blue X
    # Center (1,1): Red O
    # Bottom-Center (1,2): Blue X (Wait, looking closely at reference image: Top-Left: Blue X, Top-Center: Red O, Top-Right: Blue X, Center: Red O, Bottom-Center: Blue X)
    cell = step
    draw_3d_x(b_draw, (cell * 0.5, cell * 0.5), cell * 0.7, color=(0, 220, 255, 255))
    draw_3d_o(b_draw, (cell * 1.5, cell * 0.5), cell * 0.7, color=(255, 45, 85, 255))
    draw_3d_x(b_draw, (cell * 2.5, cell * 0.5), cell * 0.7, color=(0, 220, 255, 255))
    draw_3d_o(b_draw, (cell * 1.5, cell * 1.5), cell * 0.7, color=(255, 45, 85, 255))
    draw_3d_x(b_draw, (cell * 1.5, cell * 2.5), cell * 0.7, color=(0, 220, 255, 255))

    # Add neon glow to board
    board_glow = b_img.filter(ImageFilter.GaussianBlur(12))

    # Rotate/Tilt the board image to create the 3D perspective effect seen in reference
    # In PIL, rotate with expand=True and resample
    tilted = b_img.rotate(12, resample=Image.BICUBIC, expand=True)
    tilted_glow = board_glow.rotate(12, resample=Image.BICUBIC, expand=True)

    # Paste centered on bg
    tw, th = tilted.size
    px = (size - tw) // 2
    py = (size - th) // 2

    bg.alpha_composite(tilted_glow, (px, py))
    bg.alpha_composite(tilted, (px, py))

    return bg

def generate_feature_graphic_tilted(width=1024, height=500):
    bg = draw_neon_space_background(width, height)

    # Generate tilted board on the right side
    board_sz = 420
    b_img = Image.new("RGBA", (board_sz, board_sz), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(b_img)

    rad = 36
    b_draw.rectangle([rad, 0, board_sz - rad, board_sz], fill=(12, 16, 32, 250))
    b_draw.rectangle([0, rad, board_sz, board_sz - rad], fill=(12, 16, 32, 250))
    b_draw.pieslice([0, 0, 2*rad, 2*rad], 180, 270, fill=(12, 16, 32, 250))
    b_draw.pieslice([board_sz - 2*rad, 0, board_sz, 2*rad], 270, 360, fill=(12, 16, 32, 250))
    b_draw.pieslice([0, board_sz - 2*rad, 2*rad, board_sz], 90, 180, fill=(12, 16, 32, 250))
    b_draw.pieslice([board_sz - 2*rad, board_sz - 2*rad, board_sz, board_sz], 0, 90, fill=(12, 16, 32, 250))

    border_w = 7
    b_draw.arc([0, 0, 2*rad, 2*rad], 180, 270, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([board_sz - 2*rad, 0, board_sz, 2*rad], 270, 360, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([0, board_sz - 2*rad, 2*rad, board_sz], 90, 180, fill=(0, 220, 255, 255), width=border_w)
    b_draw.arc([board_sz - 2*rad, board_sz - 2*rad, board_sz, board_sz], 0, 90, fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([rad, 0, board_sz - rad, 0], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([rad, board_sz, board_sz - rad, board_sz], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([0, rad, 0, board_sz - rad], fill=(0, 220, 255, 255), width=border_w)
    b_draw.line([board_sz, rad, board_sz, board_sz - rad], fill=(0, 220, 255, 255), width=border_w)

    step = board_sz / 3.0
    grid_w = 5
    for i in range(1, 3):
        gx = int(i * step)
        b_draw.line([gx, 12, gx, board_sz - 12], fill=(0, 200, 255, 230), width=grid_w)
        gy = int(i * step)
        b_draw.line([12, gy, board_sz - 12, gy], fill=(0, 200, 255, 230), width=grid_w)

    cell = step
    draw_3d_x(b_draw, (cell * 0.5, cell * 0.5), cell * 0.7, color=(0, 220, 255, 255))
    draw_3d_o(b_draw, (cell * 1.5, cell * 0.5), cell * 0.7, color=(255, 45, 85, 255))
    draw_3d_x(b_draw, (cell * 2.5, cell * 0.5), cell * 0.7, color=(0, 220, 255, 255))
    draw_3d_o(b_draw, (cell * 1.5, cell * 1.5), cell * 0.7, color=(255, 45, 85, 255))
    draw_3d_x(b_draw, (cell * 1.5, cell * 2.5), cell * 0.7, color=(0, 220, 255, 255))

    board_glow = b_img.filter(ImageFilter.GaussianBlur(10))
    tilted = b_img.rotate(10, resample=Image.BICUBIC, expand=True)
    tilted_glow = board_glow.rotate(10, resample=Image.BICUBIC, expand=True)

    tw, th = tilted.size
    px = width - tw - 60
    py = (height - th) // 2

    bg.alpha_composite(tilted_glow, (px, py))
    bg.alpha_composite(tilted, (px, py))

    # Left text
    draw = ImageDraw.Draw(bg)
    try:
        font_large = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 52)
        font_sub = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 24)
    except:
        font_large = ImageFont.load_default()
        font_sub = ImageFont.load_default()

    draw.text((64, 130), "TIC TAC TOE", fill=(255, 255, 255, 255), font=font_large)
    draw.text((64, 190), "NEON BATTLE", fill=(0, 220, 255, 255), font=font_large)
    draw.text((64, 270), "Ultimate Glow Edition • Multiplayer & AI", fill=(200, 210, 230, 255), font=font_sub)

    return bg

if __name__ == '__main__':
    # 1. App Icon 512x512
    icon_img = generate_tilted_board_image(512)
    icon_img.save("assets/images/app_icon_512.png")
    icon_img.save("branding/app_icon_512.png")

    # 2. Logo 512x512
    logo_img = generate_tilted_board_image(512)
    logo_img.save("assets/images/logo.png")
    logo_img.save("branding/app_logo.png")

    # 3. Feature Graphic 1024x500
    banner_img = generate_feature_graphic_tilted(1024, 500)
    banner_img.save("assets/images/feature_graphic_1024_500.png")
    banner_img.save("branding/feature_graphic_1024_500.png")

    print("All assets successfully generated matching the reference image style!")
