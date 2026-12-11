import os
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont

os.makedirs('assets/images', exist_ok=True)
os.makedirs('branding', exist_ok=True)

def draw_rounded_rectangle(draw, xy, radius, fill, outline=None, width=1):
    x0, y0, x1, y1 = xy
    draw.rectangle([x0 + radius, y0, x1 - radius, y1], fill=fill)
    draw.rectangle([x0, y0 + radius, x1, y1 - radius], fill=fill)
    draw.pieslice([x0, y0, x0 + 2*radius, y0 + 2*radius], 180, 270, fill=fill)
    draw.pieslice([x1 - 2*radius, y0, x1, y0 + 2*radius], 270, 360, fill=fill)
    draw.pieslice([x0, y1 - 2*radius, x0 + 2*radius, y1], 90, 180, fill=fill)
    draw.pieslice([x1 - 2*radius, y1 - 2*radius, x1, y1], 0, 90, fill=fill)

    if outline:
        draw.arc([x0, y0, x0 + 2*radius, y0 + 2*radius], 180, 270, fill=outline, width=width)
        draw.arc([x1 - 2*radius, y0, x1, y0 + 2*radius], 270, 360, fill=outline, width=width)
        draw.arc([x0, y1 - 2*radius, x0 + 2*radius, y1], 90, 180, fill=outline, width=width)
        draw.arc([x1 - 2*radius, y1 - 2*radius, x1, y1], 0, 90, fill=outline, width=width)
        draw.line([x0 + radius, y0, x1 - radius, y0], fill=outline, width=width)
        draw.line([x0 + radius, y1, x1 - radius, y1], fill=outline, width=width)
        draw.line([x0, y0 + radius, x0, y1 - radius], fill=outline, width=width)
        draw.line([x1, y0 + radius, x1, y1 - radius], fill=outline, width=width)

def draw_neon_background(width, height):
    img = Image.new("RGBA", (width, height), (10, 12, 25, 255))
    draw = ImageDraw.Draw(img)

    cx1, cy1 = width * 0.2, height * 0.3
    cx2, cy2 = width * 0.8, height * 0.3

    max_r = max(width, height) * 1.2
    for r in range(int(max_r), 0, -15):
        factor = r / max_r
        b_alpha = int(max(0, 100 * (1.0 - factor)))
        draw.ellipse([cx1 - r, cy1 - r, cx1 + r, cy1 + r], fill=(0, 150, 255, b_alpha // 4))
        r_alpha = int(max(0, 100 * (1.0 - factor)))
        draw.ellipse([cx2 - r, cy2 - r, cx2 + r, cy2 + r], fill=(255, 30, 90, r_alpha // 4))

    num_rays = 20
    for i in range(num_rays):
        angle = (i * 2 * math.pi) / num_rays
        x_end = width * 0.5 + math.cos(angle) * max_r
        y_end = height * 0.5 + math.sin(angle) * max_r
        color = (0, 200, 255, 12) if i < num_rays // 2 else (255, 50, 100, 12)
        draw.line([width * 0.5, height * 0.5, x_end, y_end], fill=color, width=3)

    return img

def draw_x_symbol(draw, box, color=(0, 200, 255, 255), shadow_color=(0, 100, 255, 150)):
    x0, y0, x1, y1 = box
    pad = (x1 - x0) * 0.18
    for w in range(int((x1-x0)*0.12), 2, -2):
        draw.line([x0+pad, y0+pad, x1-pad, y1-pad], fill=(shadow_color[0], shadow_color[1], shadow_color[2], 25), width=w)
        draw.line([x0+pad, y1-pad, x1-pad, y0+pad], fill=(shadow_color[0], shadow_color[1], shadow_color[2], 25), width=w)

    line_width = int((x1 - x0) * 0.18)
    draw.line([x0+pad, y0+pad, x1-pad, y1-pad], fill=color, width=line_width)
    draw.line([x0+pad, y1-pad, x1-pad, y0+pad], fill=color, width=line_width)
    hl_width = max(2, line_width // 4)
    draw.line([x0+pad+2, y0+pad+2, x1-pad-2, y1-pad-2], fill=(255, 255, 255, 200), width=hl_width)
    draw.line([x0+pad+2, y1-pad-2, x1-pad-2, y0+pad+2], fill=(255, 255, 255, 200), width=hl_width)

def draw_o_symbol(draw, box, color=(255, 50, 80, 255), shadow_color=(200, 20, 50, 150)):
    x0, y0, x1, y1 = box
    pad = (x1 - x0) * 0.15
    b_box = [x0+pad, y0+pad, x1-pad, y1-pad]

    for w in range(int((x1-x0)*0.1), 2, -2):
        draw.ellipse([b_box[0]-w, b_box[1]-w, b_box[2]+w, b_box[3]+w], outline=(shadow_color[0], shadow_color[1], shadow_color[2], 25), width=w)

    line_width = int((x1 - x0) * 0.15)
    draw.ellipse(b_box, outline=color, width=line_width)
    hl_box = [b_box[0]+2, b_box[1]+2, b_box[2]-2, b_box[3]-2]
    draw.arc(hl_box, start=200, end=340, fill=(255, 255, 255, 200), width=max(2, line_width // 3))

def generate_app_icon():
    size = 512
    img = draw_neon_background(size, size)

    bx0, by0, bx1, by1 = 64, 64, size - 64, size - 64
    board_bg = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(board_bg)

    draw_rounded_rectangle(b_draw, [bx0, by0, bx1, by1], radius=48, fill=(15, 20, 35, 240), outline=(0, 220, 255, 255), width=8)

    w_w = bx1 - bx0
    step = w_w / 3.0

    for i in range(1, 3):
        gx = bx0 + int(i * step)
        b_draw.line([gx, by0 + 16, gx, by1 - 16], fill=(0, 200, 255, 220), width=6)
        gy = by0 + int(i * step)
        b_draw.line([bx0 + 16, gy, bx1 - 16, gy], fill=(0, 200, 255, 220), width=6)

    draw_x_symbol(b_draw, [bx0 + 12, by0 + 12, bx0 + step - 12, by0 + step - 12], color=(0, 220, 255, 255))
    draw_o_symbol(b_draw, [bx0 + step + 12, by0 + 12, bx0 + 2*step - 12, by0 + step - 12], color=(255, 50, 90, 255))
    draw_x_symbol(b_draw, [bx0 + 2*step + 12, by0 + 12, bx1 - 12, by0 + step - 12], color=(0, 220, 255, 255))
    draw_o_symbol(b_draw, [bx0 + step + 12, by0 + step + 12, bx0 + 2*step - 12, by0 + 2*step - 12], color=(255, 50, 90, 255))
    draw_x_symbol(b_draw, [bx0 + 2*step + 12, by0 + 2*step + 12, bx1 - 12, by1 - 12], color=(0, 220, 255, 255))

    glow = board_bg.filter(ImageFilter.GaussianBlur(10))
    img.alpha_composite(glow)
    img.alpha_composite(board_bg)

    img.save("assets/images/app_icon_512.png")
    img.save("branding/app_icon_512.png")
    print("Generated app_icon_512.png")

def generate_feature_graphic():
    width, height = 1024, 500
    img = draw_neon_background(width, height)

    bx0, by0, bx1, by1 = 520, 40, 980, 460
    board_bg = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(board_bg)

    draw_rounded_rectangle(b_draw, [bx0, by0, bx1, by1], radius=36, fill=(15, 20, 35, 240), outline=(0, 220, 255, 255), width=6)

    w_w = bx1 - bx0
    step = w_w / 3.0

    for i in range(1, 3):
        gx = bx0 + int(i * step)
        b_draw.line([gx, by0 + 12, gx, by1 - 12], fill=(0, 200, 255, 200), width=5)
        gy = by0 + int(i * step)
        b_draw.line([bx0 + 12, gy, bx1 - 12, gy], fill=(0, 200, 255, 200), width=5)

    draw_o_symbol(b_draw, [bx0 + step + 10, by0 + 10, bx0 + 2*step - 10, by0 + step - 10], color=(255, 50, 90, 255))
    draw_x_symbol(b_draw, [bx0 + 10, by0 + step + 10, bx0 + step - 10, by0 + 2*step - 10], color=(0, 220, 255, 255))
    draw_o_symbol(b_draw, [bx0 + 2*step + 10, by0 + step + 10, bx1 - 10, by0 + 2*step - 10], color=(255, 50, 90, 255))
    draw_x_symbol(b_draw, [bx0 + step + 10, by0 + 2*step + 10, bx0 + 2*step - 10, by1 - 10], color=(0, 220, 255, 255))

    glow = board_bg.filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(glow)
    img.alpha_composite(board_bg)

    draw = ImageDraw.Draw(img)
    try:
        font_large = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 52)
        font_sub = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 24)
    except:
        font_large = ImageFont.load_default()
        font_sub = ImageFont.load_default()

    draw.text((64, 130), "TIC TAC TOE", fill=(255, 255, 255, 255), font=font_large)
    draw.text((64, 190), "NEON BATTLE", fill=(0, 220, 255, 255), font=font_large)
    draw.text((64, 270), "Ultimate Glow Edition • Multiplayer & AI", fill=(200, 210, 230, 255), font=font_sub)

    img.save("assets/images/feature_graphic_1024_500.png")
    img.save("branding/feature_graphic_1024_500.png")
    print("Generated feature_graphic_1024_500.png")

def generate_logo():
    size = 512
    img = draw_neon_background(size, size)
    board_bg = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(board_bg)

    bx0, by0, bx1, by1 = 48, 48, size - 48, size - 48
    draw_rounded_rectangle(b_draw, [bx0, by0, bx1, by1], radius=50, fill=(10, 15, 30, 250), outline=(255, 50, 120, 255), width=8)

    step = (bx1 - bx0) / 3.0
    for i in range(1, 3):
        gx = bx0 + int(i * step)
        b_draw.line([gx, by0 + 20, gx, by1 - 20], fill=(0, 220, 255, 230), width=6)
        gy = by0 + int(i * step)
        b_draw.line([bx0 + 20, gy, bx1 - 20, gy], fill=(0, 220, 255, 230), width=6)

    draw_o_symbol(b_draw, [bx0 + step + 10, by0 + 10, bx0 + 2*step - 10, by0 + step - 10], color=(255, 50, 90, 255))
    draw_x_symbol(b_draw, [bx0 + 10, by0 + step + 10, bx0 + step - 10, by0 + 2*step - 10], color=(0, 220, 255, 255))
    draw_o_symbol(b_draw, [bx0 + 2*step + 10, by0 + 2*step + 10, bx1 - 10, by1 - 10], color=(255, 50, 90, 255))

    glow = board_bg.filter(ImageFilter.GaussianBlur(10))
    img.alpha_composite(glow)
    img.alpha_composite(board_bg)

    img.save("assets/images/logo.png")
    img.save("branding/app_logo.png")
    print("Generated logo.png & app_logo.png")

if __name__ == '__main__':
    generate_app_icon()
    generate_feature_graphic()
    generate_logo()
    print("All branding assets generated successfully!")
