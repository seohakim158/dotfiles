from PIL import Image
import os

width = 1710
height = 38
filename = "fade_gradient.png"
output_dir = os.path.expanduser("~/.dotfiles/.config")

start_alpha = 0
end_alpha = 255
curve = 0.7

os.makedirs(output_dir, exist_ok=True)

img = Image.new("RGBA", (width, height))
pixels = img.load()

for y in range(height):
    t = y / (height - 1)
    alpha = int(start_alpha + (end_alpha - start_alpha) * ((1 - t) ** curve))
    for x in range(width):
        pixels[x, y] = (0, 0, 0, alpha)

path = os.path.join(output_dir, filename)
img.save(path)
print(f"Saved {path} ({width}x{height})")
