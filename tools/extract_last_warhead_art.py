"""Extract Last Warhead sprites from the Dec 25 QA preview sheet."""

from PIL import Image
import os

SRC = r"C:\Users\jonat\Downloads\dec 25 - credits minigame.png"
OUT = r"C:\Users\jonat\Projects\cave-master\assets\last_warhead"


def flood_clear(im, seeds, match):
	im = im.convert("RGBA")
	px = im.load()
	w, h = im.size
	seen = set()
	stack = list(seeds)
	while stack:
		x, y = stack.pop()
		if x < 0 or y < 0 or x >= w or y >= h or (x, y) in seen:
			continue
		seen.add((x, y))
		r, g, b, a = px[x, y]
		if not match(r, g, b):
			continue
		px[x, y] = (r, g, b, 0)
		stack.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
	return im


def clear_dark(im, limit=42):
	im = im.convert("RGBA")
	px = im.load()
	w, h = im.size
	for y in range(h):
		for x in range(w):
			r, g, b, a = px[x, y]
			if r <= limit and g <= limit and b <= limit:
				px[x, y] = (r, g, b, 0)
	return im


def save(im, name):
	path = os.path.join(OUT, name)
	im.save(path)
	print(name, im.size)


def extract_land(bg):
	bg = bg.convert("RGBA")
	out = Image.new("RGBA", bg.size, (0, 0, 0, 0))
	sp = bg.load()
	dp = out.load()
	w, h = bg.size
	for y in range(h):
		for x in range(w):
			r, g, b, _a = sp[x, y]
			if r >= 70:
				dp[x, y] = (r, g, b, min(255, int((r - 40) * 2.2)))
	return out


def main() -> None:
	os.makedirs(OUT, exist_ok=True)
	sheet = Image.open(SRC).convert("RGBA")

	world = sheet.crop((52, 168, 1244, 792))
	save(world.convert("RGB"), "bg_foggy_space.png")
	save(extract_land(world), "world_map_overlay.png")

	logo = sheet.crop((1320, 188, 1820, 292))
	logo = flood_clear(logo, [(0, 0), (logo.size[0] - 1, 0), (0, logo.size[1] - 1), (logo.size[0] - 1, logo.size[1] - 1)], lambda r, g, b: r < 30)
	save(logo, "rgn_studioz_logo.png")

	pong = sheet.crop((1304, 422, 1768, 460))
	pong = flood_clear(pong, [(0, 0), (pong.size[0] - 1, 0), (0, pong.size[1] - 1)], lambda r, g, b: r < 40)
	save(pong, "paddle_pong.png")

	bit = sheet.crop((1314, 540, 1758, 582))
	save(clear_dark(bit, 48), "paddle_16bit.png")

	silo = sheet.crop((78, 1256, 1168, 1464))
	silo = flood_clear(silo, [(0, 0), (silo.size[0] - 1, 0), (0, silo.size[1] - 1), (silo.size[0] - 1, silo.size[1] - 1)], lambda r, g, b: r <= 42 and abs(r - g) < 6)
	save(silo, "silo_states.png")

	warhead = sheet.crop((1318, 908, 1748, 1040))
	warhead = flood_clear(warhead, [(0, 0), (warhead.size[0] - 1, 0), (0, warhead.size[1] - 1), (warhead.size[0] - 1, warhead.size[1] - 1)], lambda r, g, b: r <= 42 and abs(r - g) < 6)
	save(warhead, "warhead_sprites.png")

	mush = sheet.crop((78, 908, 1120, 1104))
	mush = flood_clear(mush, [(0, 0), (mush.size[0] - 1, 0), (0, mush.size[1] - 1), (mush.size[0] - 1, mush.size[1] - 1)], lambda r, g, b: r <= 42 and abs(r - g) < 6)
	save(mush, "mushroom_finale.png")


if __name__ == "__main__":
	main()
