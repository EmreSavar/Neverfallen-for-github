extends Node2D

# Sade harita: tek renk zemin, ince sur, ortada helikopter pisti.
# Hepsi kodla cizilir, dosya gerekmez.

const OUT = Color(0.169, 0.114, 0.102)
const SUR = 44.0
const PIST_YARICAP = 190.0
const ZEMIN = Color(0.64, 0.66, 0.64)
const ZEMIN_IZ = Color(0.60, 0.62, 0.60)

var a0 = Vector2.ZERO
var olcu = Vector2(1400, 1800)

func kur(baslangic, boyut):
	a0 = baslangic
	olcu = boyut
	z_index = -10
	queue_redraw()

func _draw():
	var a1 = a0 + olcu
	# Surun otesi: duz koyu renk
	draw_rect(Rect2(a0 - Vector2(500, 500), olcu + Vector2(1000, 1000)), Color(0.20, 0.22, 0.26))
	# Zemin: duz renk + cok silik buyuk kareler
	draw_rect(Rect2(a0, olcu), ZEMIN)
	var x = a0.x + 200.0
	while x < a1.x:
		draw_line(Vector2(x, a0.y), Vector2(x, a1.y), ZEMIN_IZ, 3.0)
		x += 200.0
	var y = a0.y + 200.0
	while y < a1.y:
		draw_line(Vector2(a0.x, y), Vector2(a1.x, y), ZEMIN_IZ, 3.0)
		y += 200.0
	_pist((a0 + a1) / 2.0)
	_sur(a1)

func _poly(pts, renk, ow = 2.5):
	var p = PackedVector2Array(pts)
	draw_colored_polygon(p, renk)
	if ow > 0.0:
		var k = PackedVector2Array(p)
		k.append(p[0])
		draw_polyline(k, OUT, ow)

func _elips(c, rx, ry, renk):
	draw_set_transform(c, 0.0, Vector2(rx, ry))
	draw_circle(Vector2.ZERO, 1.0, renk)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _dik(x0, y0, x1, y1):
	return [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]

# --- Helikopter pisti ---

func _pist(c):
	_elips(c, PIST_YARICAP + 8.0, PIST_YARICAP + 8.0, OUT)
	_elips(c, PIST_YARICAP, PIST_YARICAP, Color(0.50, 0.53, 0.58))
	draw_arc(c, PIST_YARICAP - 18.0, 0.0, TAU, 72, Color(0.96, 0.86, 0.32), 10.0)
	var beyaz = Color(0.96, 0.96, 0.92)
	_poly(_dik(c.x - 62.0, c.y - 80.0, c.x - 34.0, c.y + 80.0), beyaz, 3.0)
	_poly(_dik(c.x + 34.0, c.y - 80.0, c.x + 62.0, c.y + 80.0), beyaz, 3.0)
	_poly(_dik(c.x - 34.0, c.y - 14.0, c.x + 34.0, c.y + 14.0), beyaz, 3.0)

# --- Sur: sade duz bant ---

func _sur(a1):
	var bantlar = [
		Rect2(a0.x - SUR, a0.y - SUR, olcu.x + 2.0 * SUR, SUR),
		Rect2(a0.x - SUR, a1.y, olcu.x + 2.0 * SUR, SUR),
		Rect2(a0.x - SUR, a0.y, SUR, olcu.y),
		Rect2(a1.x, a0.y, SUR, olcu.y),
	]
	for r in bantlar:
		draw_rect(r, Color(0.42, 0.38, 0.36))
		draw_rect(r, OUT, false, 4.0)
