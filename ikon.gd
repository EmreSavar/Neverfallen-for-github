extends Node2D

# Kartlardaki küçük vektör simgeler (yaklaşık 36 birim yarıçap içinde çizilir)
var id = ""

func _ready():
	queue_redraw()

func _draw():
	var koyu = Color8(26, 22, 48)
	match id:
		"bacak":
			draw_colored_polygon(PackedVector2Array([Vector2(-8, -22), Vector2(6, -22), Vector2(8, 4), Vector2(22, 14), Vector2(22, 24), Vector2(-10, 24), Vector2(-10, 12)]), Color8(240, 200, 150))
			for k in range(3):
				draw_line(Vector2(-30, -8 + k * 9), Vector2(-16, -8 + k * 9), Color(1, 1, 1, 0.6), 2.5)
		"kalp":
			draw_circle(Vector2(-10, -8), 12.0, Color8(230, 50, 60))
			draw_circle(Vector2(10, -8), 12.0, Color8(230, 50, 60))
			draw_colored_polygon(PackedVector2Array([Vector2(-21, -2), Vector2(21, -2), Vector2(0, 24)]), Color8(230, 50, 60))
			draw_circle(Vector2(-12, -12), 3.5, Color(1, 1, 1, 0.6))
		"goz":
			draw_colored_polygon(PackedVector2Array([Vector2(-26, 0), Vector2(-12, -14), Vector2(12, -14), Vector2(26, 0), Vector2(12, 14), Vector2(-12, 14)]), Color8(245, 245, 250))
			draw_circle(Vector2.ZERO, 10.0, Color8(60, 140, 220))
			draw_circle(Vector2.ZERO, 5.0, koyu)
		"kol":
			draw_colored_polygon(PackedVector2Array([Vector2(-22, 14), Vector2(-22, 2), Vector2(-8, -14), Vector2(6, -14), Vector2(14, -4), Vector2(22, -4), Vector2(22, 14)]), Color8(240, 200, 150))
			draw_circle(Vector2(-2, -4), 9.0, Color8(240, 180, 130))
		"parmak":
			for k in range(4):
				var x = -15.0 + k * 10.0
				draw_line(Vector2(x, 14), Vector2(x, -10 - (1 if k % 3 == 1 else 0) * 6), Color8(240, 200, 150), 8.0)
			draw_line(Vector2(-22, 14), Vector2(26, 14), Color8(240, 200, 150), 12.0)
		"mide":
			draw_circle(Vector2(0, 4), 18.0, Color8(240, 150, 150))
			draw_circle(Vector2(-8, -8), 11.0, Color8(240, 150, 150))
			draw_line(Vector2(6, 4), Vector2(18, 4), Color8(120, 220, 140), 5.0)
			draw_line(Vector2(12, -2), Vector2(12, 10), Color8(120, 220, 140), 5.0)
		"dis":
			draw_colored_polygon(PackedVector2Array([Vector2(-18, -16), Vector2(18, -16), Vector2(20, 4), Vector2(10, 22), Vector2(4, 6), Vector2(-4, 6), Vector2(-10, 22), Vector2(-20, 4)]), Color8(250, 250, 245))
			draw_line(Vector2(0, -16), Vector2(0, -6), Color(0.6, 0.6, 0.65), 2.0)
		"beyin":
			draw_circle(Vector2(-9, -2), 13.0, Color8(240, 150, 190))
			draw_circle(Vector2(9, -2), 13.0, Color8(240, 150, 190))
			draw_circle(Vector2(0, 8), 12.0, Color8(240, 150, 190))
			draw_line(Vector2(0, -12), Vector2(0, 12), Color8(190, 90, 140), 2.5)
		"el":
			draw_circle(Vector2(0, 8), 14.0, Color8(240, 200, 150))
			for k in range(4):
				draw_line(Vector2(-12 + k * 8, 4), Vector2(-12 + k * 8, -16), Color8(240, 200, 150), 6.0)
			draw_line(Vector2(-16, 8), Vector2(-24, -2), Color8(240, 200, 150), 6.0)
		"siringa":
			draw_line(Vector2(-18, 18), Vector2(10, -10), Color8(220, 230, 240), 10.0)
			draw_line(Vector2(-12, 12), Vector2(2, -2), Color8(230, 70, 80), 6.0)
			draw_line(Vector2(10, -10), Vector2(20, -20), Color8(150, 160, 175), 4.0)
			draw_line(Vector2(-22, 22), Vector2(-18, 18), Color8(150, 160, 175), 3.0)
		"taret":
			draw_rect(Rect2(-18, 8, 36, 12), Color8(90, 96, 108))
			draw_circle(Vector2(0, 2), 12.0, Color8(140, 148, 160))
			draw_rect(Rect2(2, -5, 24, 8), Color8(70, 76, 88))
		"tuzak":
			draw_circle(Vector2(0, 14), 22.0, Color8(95, 100, 110))
			for k in range(5):
				var x = -16.0 + k * 8.0
				draw_colored_polygon(PackedVector2Array([Vector2(x - 5, 12), Vector2(x + 5, 12), Vector2(x, -14)]), Color8(210, 215, 225))
		"kalkan":
			draw_colored_polygon(PackedVector2Array([Vector2(-20, -20), Vector2(20, -20), Vector2(20, 2), Vector2(0, 24), Vector2(-20, 2)]), Color8(90, 200, 240))
			draw_colored_polygon(PackedVector2Array([Vector2(-12, -14), Vector2(12, -14), Vector2(12, 0), Vector2(0, 14), Vector2(-12, 0)]), Color8(160, 230, 250))
		"bomba":
			draw_circle(Vector2(-2, 6), 17.0, Color8(60, 60, 72))
			draw_circle(Vector2(-8, 0), 4.0, Color(1, 1, 1, 0.4))
			draw_line(Vector2(6, -8), Vector2(14, -18), Color8(190, 150, 90), 4.0)
			draw_circle(Vector2(16, -20), 5.0, Color8(255, 190, 60))
		"satir":
			draw_rect(Rect2(-24, -4, 18, 8), Color8(150, 100, 60))
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -16), Vector2(24, -16), Vector2(24, 12), Vector2(-6, 6)]), Color8(210, 215, 225))
			draw_circle(Vector2(16, -6), 3.0, koyu)
		"yonca":
			for p in [Vector2(-9, -9), Vector2(9, -9), Vector2(-9, 9), Vector2(9, 9)]:
				draw_circle(p, 10.0, Color8(90, 200, 90))
			draw_line(Vector2(0, 6), Vector2(8, 24), Color8(60, 150, 70), 4.0)
		"ayakkabi":
			draw_colored_polygon(PackedVector2Array([Vector2(-20, -16), Vector2(-4, -16), Vector2(-2, 2), Vector2(22, 8), Vector2(22, 18), Vector2(-20, 18)]), Color8(240, 120, 70))
			draw_line(Vector2(-20, 18), Vector2(22, 18), Color8(250, 250, 250), 5.0)
		"yelek":
			draw_colored_polygon(PackedVector2Array([Vector2(-20, -18), Vector2(-8, -18), Vector2(0, -8), Vector2(8, -18), Vector2(20, -18), Vector2(18, 22), Vector2(-18, 22)]), Color8(90, 110, 90))
			draw_line(Vector2(0, -8), Vector2(0, 22), Color8(60, 80, 60), 2.5)
		"kopek":
			draw_circle(Vector2(0, 6), 16.0, Color8(190, 140, 90))
			draw_colored_polygon(PackedVector2Array([Vector2(-16, -2), Vector2(-8, -20), Vector2(-3, -4)]), Color8(130, 90, 55))
			draw_colored_polygon(PackedVector2Array([Vector2(16, -2), Vector2(8, -20), Vector2(3, -4)]), Color8(130, 90, 55))
			draw_circle(Vector2(-6, 2), 2.5, koyu)
			draw_circle(Vector2(6, 2), 2.5, koyu)
			draw_circle(Vector2(0, 10), 4.0, koyu)
		"tel":
			draw_line(Vector2(-24, 6), Vector2(24, 6), Color8(170, 175, 185), 3.0)
			draw_line(Vector2(-24, -8), Vector2(24, -8), Color8(170, 175, 185), 3.0)
			for k in range(5):
				var x = -18.0 + k * 9.0
				draw_line(Vector2(x - 4, -14), Vector2(x + 4, 12), Color8(210, 215, 225), 3.0)
				draw_line(Vector2(x + 4, -14), Vector2(x - 4, 12), Color8(210, 215, 225), 3.0)
		"testere":
			for k in range(8):
				var a = TAU * k / 8.0
				draw_colored_polygon(PackedVector2Array([Vector2(cos(a - 0.3), sin(a - 0.3)) * 16.0, Vector2(cos(a), sin(a)) * 26.0, Vector2(cos(a + 0.3), sin(a + 0.3)) * 16.0]), Color8(205, 210, 220))
			draw_circle(Vector2.ZERO, 18.0, Color8(190, 196, 208))
			draw_circle(Vector2.ZERO, 6.0, koyu)
		"sprey":
			draw_rect(Rect2(-8, -12, 16, 30), Color8(90, 190, 240))
			draw_rect(Rect2(-5, -20, 10, 8), Color8(200, 205, 215))
			for k in range(3):
				draw_circle(Vector2(14 + k * 5, -20 - k * 4), 3.0, Color(0.8, 0.95, 1.0, 0.8))
		"adrenalin":
			draw_circle(Vector2(0, 0), 20.0, Color8(240, 240, 245))
			draw_rect(Rect2(-20, -3, 40, 6), Color8(230, 60, 70))
			draw_arc(Vector2.ZERO, 20.0, 0, TAU, 24, koyu, 2.0)
		"defib":
			draw_colored_polygon(PackedVector2Array([Vector2(4, -24), Vector2(-14, 4), Vector2(-2, 4), Vector2(-6, 24), Vector2(16, -6), Vector2(2, -6)]), Color8(255, 220, 70))
		"canta":
			draw_colored_polygon(PackedVector2Array([Vector2(-18, -4), Vector2(18, -4), Vector2(22, 22), Vector2(-22, 22)]), Color8(170, 120, 70))
			draw_arc(Vector2(0, -6), 10.0, PI, TAU, 12, Color8(120, 80, 45), 4.0)
			draw_rect(Rect2(-6, 6, 12, 8), Color8(240, 200, 80))
		"kart":
			draw_rect(Rect2(-24, -14, 48, 28), Color8(240, 200, 80))
			draw_line(Vector2(-24, -4), Vector2(24, -4), Color8(170, 120, 40), 4.0)
			draw_line(Vector2(-16, 6), Vector2(2, 6), Color8(170, 120, 40), 3.0)
		"doping":
			draw_rect(Rect2(-6, -22, 12, 34), Color8(235, 240, 245))
			draw_rect(Rect2(-6, -6, 12, 18), Color8(230, 60, 70))
			draw_rect(Rect2(-14, -24, 28, 5), Color8(190, 196, 208))
			draw_line(Vector2(0, 12), Vector2(0, 26), Color8(210, 215, 225), 3.0)
			draw_line(Vector2(-4, -30), Vector2(4, -30), Color8(150, 155, 170), 4.0)
		"durbun":
			draw_rect(Rect2(-24, -10, 18, 28), Color8(70, 76, 88))
			draw_rect(Rect2(6, -10, 18, 28), Color8(70, 76, 88))
			draw_rect(Rect2(-8, -2, 16, 10), Color8(110, 116, 126))
			draw_circle(Vector2(-15, 18), 8.0, Color8(120, 200, 240))
			draw_circle(Vector2(15, 18), 8.0, Color8(120, 200, 240))
			draw_circle(Vector2(-17, 16), 2.5, Color(1, 1, 1, 0.7))
		"kitap":
			draw_rect(Rect2(-18, -22, 36, 44), Color8(120, 70, 150))
			draw_rect(Rect2(-14, -22, 4, 44), Color8(80, 44, 106))
			draw_rect(Rect2(-6, -12, 18, 5), Color8(240, 220, 150))
			draw_rect(Rect2(-6, -2, 14, 4), Color8(240, 220, 150))
		"statik":
			draw_circle(Vector2.ZERO, 22.0, Color8(40, 60, 110))
			draw_colored_polygon(PackedVector2Array([Vector2(5, -20), Vector2(-12, 2), Vector2(-1, 2), Vector2(-5, 20), Vector2(13, -4), Vector2(2, -4)]), Color8(150, 220, 255))
			draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, Color8(120, 200, 255), 2.0)
		"karga":
			draw_circle(Vector2(0, 4), 14.0, Color8(40, 40, 56))
			draw_circle(Vector2(12, -6), 8.0, Color8(40, 40, 56))
			draw_colored_polygon(PackedVector2Array([Vector2(18, -9), Vector2(28, -5), Vector2(18, -2)]), Color8(240, 170, 50))
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(-26, -14), Vector2(-14, 10)]), Color8(60, 60, 84))
			draw_circle(Vector2(14, -8), 2.0, Color(1, 1, 1))
		"kanli":
			draw_circle(Vector2(0, 8), 15.0, Color8(210, 40, 50))
			for k in range(4):
				draw_line(Vector2(-11 + k * 7, 4), Vector2(-11 + k * 7, -14), Color8(210, 40, 50), 6.0)
			draw_circle(Vector2(-6, 24), 3.5, Color8(210, 40, 50))
			draw_circle(Vector2(8, 26), 2.5, Color8(210, 40, 50))
		"isinma":
			draw_circle(Vector2.ZERO, 22.0, Color8(90, 96, 108))
			draw_circle(Vector2.ZERO, 14.0, Color8(255, 150, 50))
			draw_circle(Vector2.ZERO, 7.0, Color8(255, 230, 120))
			for k in range(6):
				var a = TAU * k / 6.0
				draw_line(Vector2(cos(a), sin(a)) * 22.0, Vector2(cos(a), sin(a)) * 28.0, Color8(90, 96, 108), 4.0)
		"protez":
			draw_rect(Rect2(-24, -4, 20, 14), Color8(140, 148, 160))
			draw_rect(Rect2(-6, -2, 12, 10), Color8(90, 96, 108))
			draw_circle(Vector2(-5, 3), 4.0, Color8(230, 150, 40))
			draw_colored_polygon(PackedVector2Array([Vector2(6, -10), Vector2(24, -10), Vector2(24, 14), Vector2(6, 14)]), Color8(190, 196, 208))
			for k in range(3):
				draw_line(Vector2(10 + k * 6, -10), Vector2(10 + k * 6, -20), Color8(190, 196, 208), 4.0)
			draw_line(Vector2(6, 2), Vector2(24, 2), Color8(90, 96, 108), 2.0)
		"alevtaret":
			draw_rect(Rect2(-18, 8, 36, 12), Color8(90, 96, 108))
			draw_circle(Vector2(0, 2), 12.0, Color8(190, 90, 40))
			draw_rect(Rect2(2, -5, 18, 8), Color8(70, 76, 88))
			draw_colored_polygon(PackedVector2Array([Vector2(20, -6), Vector2(34, -2), Vector2(20, 4)]), Color8(255, 150, 40))
			draw_colored_polygon(PackedVector2Array([Vector2(20, -3), Vector2(28, -1), Vector2(20, 2)]), Color8(255, 235, 120))
		"sifataret":
			draw_rect(Rect2(-18, 8, 36, 12), Color8(90, 96, 108))
			draw_circle(Vector2(0, 2), 12.0, Color8(60, 160, 90))
			draw_rect(Rect2(2, -5, 16, 8), Color8(70, 76, 88))
			draw_circle(Vector2(26, -1), 7.0, Color8(80, 230, 110))
			draw_rect(Rect2(25, -5, 2, 8), Color(1, 1, 1))
			draw_rect(Rect2(22, -2, 8, 2), Color(1, 1, 1))
		"mayin":
			draw_circle(Vector2.ZERO, 22.0, Color8(60, 62, 70))
			draw_circle(Vector2.ZERO, 16.0, Color8(110, 116, 126))
			draw_circle(Vector2.ZERO, 6.0, Color8(240, 50, 40))
		"eldiven":
			draw_circle(Vector2(0, 8), 15.0, Color8(190, 70, 70))
			for k in range(4):
				draw_line(Vector2(-11 + k * 7, 4), Vector2(-11 + k * 7, -14), Color8(190, 70, 70), 6.0)
			draw_line(Vector2(-26, 0), Vector2(-18, 0), Color(1, 1, 1, 0.7), 3.0)
		"kas":
			draw_colored_polygon(PackedVector2Array([Vector2(-22, 14), Vector2(-22, 2), Vector2(-8, -14), Vector2(6, -14), Vector2(14, -4), Vector2(22, -4), Vector2(22, 14)]), Color8(240, 170, 120))
			draw_circle(Vector2(-2, -4), 9.0, Color8(230, 120, 90))
		"deri":
			draw_colored_polygon(PackedVector2Array([Vector2(-20, -18), Vector2(20, -18), Vector2(20, 2), Vector2(0, 22), Vector2(-20, 2)]), Color8(150, 170, 200))
			draw_line(Vector2(0, -14), Vector2(0, 14), Color8(220, 230, 245), 3.0)
		"kulak":
			draw_arc(Vector2(0, 0), 16.0, PI * 0.7, PI * 2.3, 16, Color8(240, 200, 150), 7.0)
			draw_circle(Vector2(2, 2), 5.0, Color8(240, 180, 130))
		"damar":
			draw_line(Vector2(-22, 10), Vector2(-6, -6), Color8(210, 40, 60), 6.0)
			draw_line(Vector2(-6, -6), Vector2(6, 8), Color8(210, 40, 60), 6.0)
			draw_line(Vector2(6, 8), Vector2(22, -12), Color8(210, 40, 60), 6.0)
		"overclock":
			draw_rect(Rect2(-18, -18, 36, 36), Color8(60, 130, 90))
			draw_rect(Rect2(-9, -9, 18, 18), Color8(30, 40, 50))
			for k in range(4):
				draw_line(Vector2(-24, -12 + k * 8), Vector2(-18, -12 + k * 8), Color8(220, 200, 90), 3.0)
				draw_line(Vector2(18, -12 + k * 8), Vector2(24, -12 + k * 8), Color8(220, 200, 90), 3.0)
		"buz":
			for k in range(3):
				var a = PI * float(k) / 3.0
				draw_line(Vector2(cos(a), sin(a)) * -22.0, Vector2(cos(a), sin(a)) * 22.0, Color8(160, 220, 255), 4.0)
			draw_circle(Vector2.ZERO, 6.0, Color8(230, 245, 255))
		"civili":
			draw_colored_polygon(PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(16, 4), Vector2(0, 22), Vector2(-16, 4)]), Color8(120, 126, 138))
			for k in range(3):
				draw_colored_polygon(PackedVector2Array([Vector2(-12 + k * 12, -16), Vector2(-8 + k * 12, -26), Vector2(-4 + k * 12, -16)]), Color8(220, 225, 235))
		"zehir":
			draw_circle(Vector2(0, 8), 14.0, Color8(90, 200, 90))
			draw_rect(Rect2(-5, -14, 10, 14), Color8(90, 200, 90))
			draw_rect(Rect2(-6, -18, 12, 5), Color8(150, 110, 70))
			draw_circle(Vector2(0, 8), 4.0, Color8(230, 255, 200))
		"patlayici":
			draw_circle(Vector2.ZERO, 10.0, Color8(255, 150, 40))
			for k in range(8):
				var a = TAU * float(k) / 8.0
				draw_line(Vector2(cos(a), sin(a)) * 12.0, Vector2(cos(a), sin(a)) * 24.0, Color8(255, 210, 80), 4.0)
		"miknatis":
			draw_arc(Vector2(0, 2), 14.0, PI, TAU, 14, Color8(220, 50, 60), 9.0)
			draw_line(Vector2(-14, 2), Vector2(-14, 18), Color8(220, 50, 60), 9.0)
			draw_line(Vector2(14, 2), Vector2(14, 18), Color8(220, 50, 60), 9.0)
			draw_rect(Rect2(-19, 14, 10, 6), Color8(235, 235, 240))
			draw_rect(Rect2(9, 14, 10, 6), Color8(235, 235, 240))
		"geridonusum":
			draw_arc(Vector2.ZERO, 16.0, 0.4, 4.4, 16, Color8(90, 200, 120), 6.0)
			draw_colored_polygon(PackedVector2Array([Vector2(14, -18), Vector2(24, -4), Vector2(6, -4)]), Color8(90, 200, 120))
		"vampir":
			draw_colored_polygon(PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(12, 2), Vector2(0, 24), Vector2(-12, 2)]), Color8(250, 250, 245))
			draw_circle(Vector2(0, 8), 3.0, Color8(220, 40, 50))
		"sokbotu":
			draw_colored_polygon(PackedVector2Array([Vector2(-12, -20), Vector2(6, -20), Vector2(6, 4), Vector2(22, 12), Vector2(22, 22), Vector2(-12, 22)]), Color8(120, 90, 60))
			draw_colored_polygon(PackedVector2Array([Vector2(24, -14), Vector2(14, 0), Vector2(20, 0), Vector2(12, 14), Vector2(28, -4), Vector2(22, -4)]), Color8(255, 220, 70))
		"agirnamlu":
			draw_rect(Rect2(-24, -6, 40, 12), Color8(90, 96, 108))
			draw_rect(Rect2(16, -3, 10, 6), Color8(150, 156, 168))
			draw_circle(Vector2(-6, 0), 4.0, koyu)
			draw_line(Vector2(-24, 10), Vector2(-24, 20), Color8(90, 96, 108), 6.0)
		"telsiz":
			draw_rect(Rect2(-12, -6, 24, 28), Color8(60, 90, 70))
			draw_line(Vector2(8, -6), Vector2(14, -24), Color8(200, 205, 215), 3.0)
			draw_circle(Vector2(0, 8), 7.0, Color8(30, 40, 35))
			draw_rect(Rect2(-8, -2, 16, 4), Color8(120, 220, 140))
		"kilit":
			draw_arc(Vector2(0, -6), 11.0, PI, TAU, 14, Color8(210, 215, 225), 5.0)
			draw_line(Vector2(-11, -6), Vector2(-11, 2), Color8(210, 215, 225), 5.0)
			draw_line(Vector2(11, -6), Vector2(11, 2), Color8(210, 215, 225), 5.0)
			draw_rect(Rect2(-16, 0, 32, 24), Color8(255, 200, 60))
			draw_circle(Vector2(0, 11), 3.5, koyu)
		"kilit_acik":
			draw_arc(Vector2(10, -10), 11.0, PI, TAU, 14, Color8(150, 155, 170), 5.0)
			draw_line(Vector2(-1, -10), Vector2(-1, -2), Color8(150, 155, 170), 5.0)
			draw_rect(Rect2(-16, 0, 32, 24), Color8(150, 155, 170))
			draw_circle(Vector2(0, 11), 3.5, koyu)
		"para":
			draw_circle(Vector2.ZERO, 22.0, Color8(255, 200, 50))
			draw_circle(Vector2.ZERO, 15.0, Color8(255, 225, 110))
		_:
			draw_circle(Vector2.ZERO, 14.0, Color8(200, 200, 210))
