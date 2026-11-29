import os
import math
from PIL import Image, ImageDraw

def create_torque_icon(size):
    # Industrial aesthetic: Dark slate / burnt orange industrial hex-nut with gear/torque motif
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    margin = size * 0.06
    r = (size - 2 * margin) / 2
    cx, cy = size / 2, size / 2

    # Draw rounded background square with subtle gradient / rounded rectangle
    bg_color = (21, 32, 28) # #15201C dark industrial ink
    corner_radius = size * 0.22
    draw.rounded_rectangle([margin, margin, size - margin, size - margin], radius=corner_radius, fill=bg_color)

    # Draw accent ring border
    accent_color = (194, 65, 12) # #C2410C Torque orange
    draw.rounded_rectangle([margin, margin, size - margin, size - margin], radius=corner_radius, outline=accent_color, width=max(2, int(size * 0.035)))

    # Draw outer hexagon (nut)
    hex_radius = size * 0.32
    hex_points = []
    for i in range(6):
        angle = math.pi / 6 + i * (math.pi / 3)
        hx = cx + hex_radius * math.cos(angle)
        hy = cy + hex_radius * math.sin(angle)
        hex_points.append((hx, hy))
    
    draw.polygon(hex_points, fill=accent_color)

    # Draw inner circle (hole of the nut)
    inner_radius = size * 0.16
    draw.ellipse([cx - inner_radius, cy - inner_radius, cx + inner_radius, cy + inner_radius], fill=bg_color)

    # Draw stylized central "T" (Torque) in bright industrial orange/white
    bar_w = size * 0.08
    bar_h = size * 0.18
    # Top bar of T
    top_w = size * 0.22
    top_h = size * 0.06
    draw.rounded_rectangle([cx - top_w / 2, cy - size * 0.09, cx + top_w / 2, cy - size * 0.09 + top_h], radius=size*0.015, fill=(255, 255, 255))
    # Stem of T
    draw.rounded_rectangle([cx - bar_w / 2, cy - size * 0.09, cx + bar_w / 2, cy - size * 0.09 + bar_h], radius=size*0.015, fill=(255, 255, 255))

    return img

def create_round_icon(size):
    icon = create_torque_icon(size)
    mask = Image.new('L', (size, size), 0)
    draw_mask = ImageDraw.Draw(mask)
    margin = size * 0.05
    draw_mask.ellipse([margin, margin, size - margin, size - margin], fill=255)
    
    round_img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    round_img.paste(icon, (0, 0), mask=mask)
    return round_img

res_dirs = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}

base_res = r'c:\Users\dedll\Desktop\Torque_app\android\app\src\main\res'
os.makedirs(base_res, exist_ok=True)

for folder, s in res_dirs.items():
    folder_path = os.path.join(base_res, folder)
    os.makedirs(folder_path, exist_ok=True)
    icon = create_torque_icon(s)
    icon.save(os.path.join(folder_path, 'ic_launcher.png'))
    round_icon = create_round_icon(s)
    round_icon.save(os.path.join(folder_path, 'ic_launcher_round.png'))
    print(f"Generated {folder} icon ({s}x{s})")

# Also save splash / high-res assets
assets_dir = r'c:\Users\dedll\Desktop\Torque_app\assets\icons'
os.makedirs(assets_dir, exist_ok=True)
large_icon = create_torque_icon(512)
large_icon.save(os.path.join(assets_dir, 'app_icon.png'))
round_large = create_round_icon(512)
round_large.save(os.path.join(assets_dir, 'app_icon_round.png'))

drawable_dir = os.path.join(base_res, 'drawable')
os.makedirs(drawable_dir, exist_ok=True)
splash_logo = create_torque_icon(192)
splash_logo.save(os.path.join(drawable_dir, 'splash_logo.png'))

print("All icons generated successfully!")
