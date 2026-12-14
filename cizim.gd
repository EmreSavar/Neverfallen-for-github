extends Node2D

# Kodla çizilen çizgi film karakterleri. Dosya, resim, piksel yok.
# (0,0) karakterin ortasıdır. Çizim ölçüsü: karakter yaklaşık 110 birim.

const ORG = Vector2(55, 55)
const OUT = Color(0.169, 0.114, 0.102)

# Oynanabilir karakterler (elleri beyaz eldivenli çizilir)
const KARAKTER_SIRA = {"herhangi": 0, "doktor": 1, "kosucu": 2, "boksor": 3, "asker": 4, "ciftci": 5, "muhendis": 6, "gurultucu": 8, "hayalet": 9, "mazosist": 10, "ihtiyar": 11, "profesor": 12}
const OW = 2.8
const YAKIN_SILAHLAR = ["sopa", "boks_eldiveni", "pala", "balyoz", "tirpan", "bicak", "ingiliz_anahtari", "kurek"]

var id = "zombi"
var silah_id = ""
var yon_x = 0.0
var hareket_orani = 0.0
var silahlar = []
var aralik = 0.0
var aci = 0.0
var tepki = 0.0
var ifade = ""

var bakis = 0.0
var faz = 0.0
var zaman = 0.0
var sayac = 0.0
var ten = Color8(250, 200, 160)
var eldiven = Color8(70, 88, 54)

var _taban = Transform2D.IDENTITY
var _ofset = ORG
var _hz = 0.0
var _sal = 0.0
var _zip = 0.0

func _ready():
	faz = randf() * 6.28
	zaman = randf() * 6.28
	if id == "boksor":
		ten = Color8(217, 165, 128)
	queue_redraw()

func _process(delta):
	zaman += delta
	tepki = maxf(0.0, tepki - delta * 8.0)
	if absf(yon_x) > 0.01:
		bakis = move_toward(bakis, clampf(yon_x, -1.0, 1.0), delta * 9.0)
	if hareket_orani > 0.05:
		faz += delta * (9.0 + 5.0 * minf(hareket_orani, 1.3))
	sayac -= delta
	if sayac <= 0.0:
		sayac = aralik
		queue_redraw()

# --- Çizim yardımcıları ---

func _m(x, y, rx, ry):
	return _taban * Transform2D(Vector2(rx, 0.0), Vector2(0.0, ry), Vector2(x, y) - _ofset)

func _e(x, y, rx, ry, renk, ow = OW):
	if ow > 0.0:
		draw_set_transform_matrix(_m(x, y, rx + ow, ry + ow))
		draw_circle(Vector2.ZERO, 1.0, OUT)
	draw_set_transform_matrix(_m(x, y, rx, ry))
	draw_circle(Vector2.ZERO, 1.0, renk)

func _poly(pts, renk, ow = OW):
	var p = PackedVector2Array()
	for v in pts:
		p.append(v - _ofset)
	draw_set_transform_matrix(_taban)
	if ow > 0.0:
		var kapali = PackedVector2Array(p)
		kapali.append(p[0])
		draw_polyline(kapali, OUT, ow * 2.0)
	# Çokgen geçersizse (kendini kesiyorsa) çizme; hata yazısı basmasın
	if Geometry2D.triangulate_polygon(p).size() > 0:
		draw_colored_polygon(p, renk)

func _kapsul(a, b, w, renk, ow = OW):
	draw_set_transform_matrix(_taban)
	var pa = a - _ofset
	var pb = b - _ofset
	if ow > 0.0:
		draw_line(pa, pb, OUT, (w + ow) * 2.0)
		draw_circle(pa, w + ow, OUT)
		draw_circle(pb, w + ow, OUT)
	draw_line(pa, pb, renk, w * 2.0)
	draw_circle(pa, w, renk)
	draw_circle(pb, w, renk)

func _cizgi(a, b, w, renk = OUT):
	draw_set_transform_matrix(_taban)
	draw_line(a - _ofset, b - _ofset, renk, w)

func _dikdortgen(x0, y0, x1, y1, renk):
	draw_set_transform_matrix(_taban)
	draw_rect(Rect2(Vector2(x0, y0) - _ofset, Vector2(x1 - x0, y1 - y0)), renk)

func _agiz(x, y, w):
	draw_set_transform_matrix(_taban)
	if ifade == "uzgun":
		# Trajikomik: yamuk, titrek, bitkin bir çizgi
		var dalgali = PackedVector2Array()
		for k in range(7):
			var px = x - w * 1.2 + w * 0.4 * float(k)
			var py = y + 2.0 + (1.6 if k % 2 == 0 else -1.2) - 0.5 * float(k)
			dalgali.append(Vector2(px, py) - _ofset)
		draw_polyline(dalgali, OUT, 1.8)
		return
	draw_arc(Vector2(x, y) - _ofset, w, 0.35, PI - 0.35, 10, OUT, 1.8)

func _yari_elips(cx, cy, rx, ry, renk):
	var pts = []
	for i in range(13):
		var a = PI + PI * float(i) / 12.0
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	_poly(pts, renk)

func _gozler(hx, hy, aralik_x = 8.0, w = 3.0, h = 5.0, renk = OUT, parilti = true):
	var b = bakis
	for s in [-1.0, 1.0]:
		var yakin = (s * b > 0.0)
		var ww = w * (1.0 - 0.35 * absf(b))
		if yakin:
			ww = w * (1.0 + 0.15 * absf(b))
		var ex = hx + s * aralik_x * (1.0 - 0.25 * absf(b)) + b * 5.0
		_e(ex, hy, ww, h, renk, 0.0)
		if parilti:
			_e(ex - 0.8, hy - 1.8, 1.0, 1.4, Color(1, 1, 1), 0.0)
		if ifade == "uzgun":
			# Yarı kapalı göz kapağı
			_e(ex, hy - h * 0.55, ww + 1.6, h * 0.75, ten, 0.0)
			draw_set_transform_matrix(_taban)
			draw_line(Vector2(ex - ww - 1.5, hy - h * 0.1) - _ofset, Vector2(ex + ww + 1.5, hy - h * 0.1) - _ofset, OUT, 1.8)
	if ifade == "uzgun":
		# Alından süzülen ter damlası
		_e(hx + 22.0 + b * 4.0, hy - 6.0, 2.6, 3.8, Color8(130, 195, 255), 1.4)

func _yanaklar(hx, hy):
	for s in [-1.0, 1.0]:
		_e(hx + s * 13.0 * (1.0 - 0.2 * absf(bakis)) + bakis * 5.0, hy + 7.0, 3.5, 2.2, Color8(240, 140, 130), 0.0)

func _ayaklar(renk):
	for s in [-1.0, 1.0]:
		var f = _sal * s
		var kalk = maxf(0.0, f) * 5.0 * _hz
		_e(55.0 + s * 8.0 + f * 3.0 * _hz, 94.0 - kalk, 6.0, 4.0, renk)

func _kafa_x():
	return 55.0 + 4.0 * bakis

func _govde_x():
	return 55.0 + 1.5 * bakis

# --- Ana çizim ---

# Silah resmi (menülerde küçük resim): silah_id ile birlikte kullanılır
const SILAH_MERKEZ = {"sopa": 14.0, "boks_eldiveni": 8.0, "pala": 17.0, "tabanca": 7.0, "uzi": 14.0, "pompali": 14.0, "tufek": 17.0, "keskin": 21.0, "roketatar": 11.0, "molotof": 13.0, "alev_makinesi": 17.0, "gatling": 16.0, "mizrak": 21.0, "balyoz": 17.0, "firlatma_bicagi": 8.0, "sok": 14.0, "tirpan": 24.0, "bicak": 14.0, "ingiliz_anahtari": 14.0, "kurek": 14.0}

func _silah_ikonu():
	_ofset = Vector2.ZERO
	_taban = Transform2D(0.0, Vector2(-SILAH_MERKEZ.get(silah_id, 12.0), 0.0))
	_silah_sekli(silah_id)

func _draw():
	if id == "silah_ikon":
		_silah_ikonu()
		return
	_hz = minf(hareket_orani, 1.0)
	_sal = sin(faz)
	_zip = sin(zaman * 2.5) * 0.9
	if hareket_orani > 0.05:
		_zip = -absf(_sal) * 3.5 * _hz
	var egim = 0.07 * _sal * _hz + 0.05 * bakis

	_ofset = ORG
	_taban = Transform2D.IDENTITY
	if id != "kopek":
		var gr = 22.0
		if id == "boss" or id == "boss_menzilli" or id == "elit" or id == "elit_patlayici":
			gr = 32.0
		elif id == "surunen":
			gr = 26.0
		_e(55, 100, gr, 5.0, Color(0, 0, 0, 0.2), 0.0)
	_taban = Transform2D(egim, Vector2(0.0, _zip))

	match id:
		"herhangi":
			_herhangi()
		"profesor":
			_ogretmen()
		"ogretmen":
			_ogretmen()
		"doktor":
			_doktor()
		"kosucu":
			_kosucu()
		"boksor":
			_boksor()
		"asker":
			_asker()
		"ihtiyar":
			_ihtiyar()
		"ciftci":
			_ciftci()
		"muhendis":
			_muhendis()
		"bakici":
			_bakici()
		"sansli":
			_sansli()
		"gurultucu":
			_gurultucu()
		"hayalet":
			_hayalet()
		"mazosist":
			_mazosist()
		"zombi":
			_zombi()
		"tukuruk":
			_tukuruk()
		"boss":
			_boss()
		"boss_menzilli":
			_boss_menzilli()
		"zirhli":
			_zirhli()
		"surunen":
			_surunen()
		"elit":
			_elit()
		"hizli":
			_hizli()
		"patlayici":
			_patlayici()
		"elit_patlayici":
			_elit_patlayici()
		"kirli":
			_kirli()
		"bombaci":
			_bombaci()
		"karga":
			_karga()
		"kopek":
			_kopek()
		"taret":
			_taret()
		"alev_taret":
			_taret(Color8(190, 90, 40), Color8(255, 170, 70), Color8(255, 90, 30))
		"sifa_taret":
			_taret(Color8(60, 160, 90), Color8(150, 240, 170), Color8(80, 230, 110))

	_silahlari_ciz()

# --- Karakterler ---

func _herhangi():
	var hx = _kafa_x()
	var bx = _govde_x()
	var sac_renk = Color8(112, 72, 48)
	_ayaklar(Color8(60, 52, 50))
	_e(bx, 76, 17, 16, Color8(226, 229, 238))
	_e(bx, 87, 15, 6, Color8(82, 86, 100))
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 36, 23, 16, sac_renk)
	_poly([Vector2(hx - 14, 26), Vector2(hx - 10, 13), Vector2(hx - 4, 25)], sac_renk, 1.8)
	_poly([Vector2(hx - 5, 24), Vector2(hx + 2, 11), Vector2(hx + 8, 24)], sac_renk, 1.8)
	_poly([Vector2(hx + 6, 25), Vector2(hx + 15, 14), Vector2(hx + 19, 28)], sac_renk, 1.8)
	_gozler(hx, 48.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	_yanaklar(hx, 46)

func _ogretmen():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(70, 50, 40))
	_e(bx, 76, 17, 16, Color8(70, 110, 180))
	_poly([Vector2(bx, 62), Vector2(bx - 4, 68), Vector2(bx, 82), Vector2(bx + 4, 68)], Color8(215, 50, 50), 1.8)
	_e(hx, 42, 22, 21, ten)
	_e(hx, 28, 23, 14, Color8(160, 160, 170))
	_e(hx, 43, 21, 21, ten, 0.0)
	_e(hx, 29, 20, 9, Color8(160, 160, 170), 0.0)
	for s in [-1.0, 1.0]:
		var ex = hx + s * 9.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_e(ex, 43, 6.5, 6.5, Color(0.9, 0.94, 1.0, 0.5), 1.3)
		_e(ex, 43, 1.8, 2.6, OUT, 0.0)
	_agiz(hx + bakis * 6.0, 52, 4.0)
	_yanaklar(hx, 43)

func _doktor():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(70, 50, 40))
	_e(bx, 76, 17, 16, Color8(248, 248, 252))
	_poly([Vector2(bx, 62), Vector2(bx - 5, 90), Vector2(bx + 5, 90)], Color8(70, 150, 200), 0.0)
	_dikdortgen(bx + 5, 70, bx + 11, 72, Color8(220, 50, 50))
	_dikdortgen(bx + 7, 68, bx + 9, 74, Color8(220, 50, 50))
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 41, 23, 22, Color8(40, 170, 170))
	_gozler(hx, 50.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	_yanaklar(hx, 45)

func _kosucu():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(240, 240, 240))
	_e(bx, 76, 17, 16, Color8(250, 140, 40))
	_e(bx, 86, 16, 7, Color8(50, 90, 200))
	_e(hx, 42, 22, 21, ten)
	_yari_elips(hx, 36, 22, 14, Color8(40, 30, 30))
	var yon_kuyruk = 1.0
	if bakis > 0.05:
		yon_kuyruk = -1.0
	_poly([Vector2(hx - 22, 30), Vector2(hx + 22, 30), Vector2(hx + 22, 37), Vector2(hx - 22, 37)], Color8(220, 40, 40), 1.8)
	_poly([Vector2(hx + yon_kuyruk * 20, 31), Vector2(hx + yon_kuyruk * 34, 27 + sin(zaman * 12.0) * 2.0), Vector2(hx + yon_kuyruk * 28, 38)], Color8(220, 40, 40), 1.6)
	_gozler(hx, 47.0)
	_agiz(hx + bakis * 6.0, 54, 4.0)
	_yanaklar(hx, 46)

func _boksor():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(60, 40, 40))
	_e(bx, 76, 17, 16, ten)
	_e(bx, 86, 16, 7, Color8(250, 250, 250))
	_dikdortgen(bx - 16, 79, bx + 16, 82, Color8(40, 40, 40))
	for s in [-1.0, 1.0]:
		var gy = 70.0 + s * _sal * 3.0 * _hz
		_e(bx + s * 24.0, gy, 9, 9, Color8(210, 40, 40))
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 36, 22, 13, Color8(40, 35, 35))
	for s in [-1.0, 1.0]:
		var ex = hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_cizgi(Vector2(ex - s * 5.0, 41.0), Vector2(ex + s * 3.0, 44.0), 1.8)
	_gozler(hx, 49.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)

# Asker: yuvarlak top stili (diğer karakterlerle aynı), zeytin kask ve yelek
func _asker():
	var hx = _kafa_x()
	var bx = _govde_x()
	var zeytin = Color8(98, 124, 70)
	var koyu = Color8(66, 86, 50)
	var yelek = Color8(78, 100, 58)
	_ayaklar(Color8(60, 48, 38))
	_e(bx, 76, 17, 16, yelek)
	_poly([Vector2(bx - 15, 68), Vector2(bx - 8, 68), Vector2(bx + 6, 90), Vector2(bx - 2, 90)], koyu, 1.4)
	_poly([Vector2(bx + 15, 68), Vector2(bx + 8, 68), Vector2(bx - 6, 90), Vector2(bx + 2, 90)], koyu, 1.4)
	_dikdortgen(bx - 16, 82, bx + 16, 86, koyu)
	_dikdortgen(bx + 5, 72, bx + 12, 78, Color8(96, 118, 70))
	_e(hx, 43, 22, 21, ten)
	# Kask
	_yari_elips(hx, 36, 24, 19, zeytin)
	_poly([Vector2(hx - 26, 34), Vector2(hx + 26, 34), Vector2(hx + 24, 39), Vector2(hx - 24, 39)], koyu, 1.8)
	_e(hx - 9, 24, 4.5, 2.8, koyu, 0.0)
	_e(hx + 8, 27, 3.8, 2.4, koyu, 0.0)
	# Yüz: sert kaşlar
	_gozler(hx, 48.0)
	for s in [-1.0, 1.0]:
		var ex = hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_cizgi(Vector2(ex + s * 5.0, 41.0), Vector2(ex - s * 3.0, 44.0), 2.2)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	# Tek silahı varsa boştaki eli de eldivenle gösterilir
	if silahlar.size() < 2:
		var fe = clampf(bakis * 2.5, -1.0, 1.0)
		if absf(fe) < 0.35:
			fe = 0.35
			if bakis < 0.0:
				fe = -0.35
		_e(55.0 - 15.0 * fe, 63.0, 5.2, 5.2, eldiven, 1.8)

func _ihtiyar():
	var hx = _kafa_x()
	var bx = _govde_x()
	var beyaz = Color8(236, 236, 242)
	var yon = 1.0
	if bakis < 0.0:
		yon = -1.0
	_ayaklar(Color8(80, 60, 50))
	_e(bx, 76, 17, 16, Color8(150, 110, 80))
	_poly([Vector2(bx - 4, 64), Vector2(bx + 4, 64), Vector2(bx + 3, 88), Vector2(bx - 3, 88)], Color8(235, 225, 200), 1.4)
	# Baston: elde, yürürken hafif sallanır
	var kx = bx - 23.0 * yon
	var sal = sin(faz) * 2.0 * _hz
	var baston = Color8(140, 90, 45)
	_kapsul(Vector2(kx, 70.0), Vector2(kx + sal, 102.0), 2.6, baston)
	_kapsul(Vector2(kx, 70.0), Vector2(kx + 8.0 * yon, 66.0), 2.6, baston)
	_e(kx, 72, 5, 5, ten)
	_e(hx, 43, 22, 21, ten)
	# Kel kafa, yanlarda beyaz sac_renk
	for s in [-1.0, 1.0]:
		_e(hx + s * 20.0, 41, 5.5, 9, beyaz, 1.6)
	# Gözlük
	for s in [-1.0, 1.0]:
		var gx = hx + s * 9.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_e(gx, 46, 8.5, 8.5, Color(0.85, 0.92, 1.0, 0.3), 1.6)
	_cizgi(Vector2(hx - 2.0 + bakis * 5.0, 46.0), Vector2(hx + 2.0 + bakis * 5.0, 46.0), 1.6)
	_gozler(hx, 46.0)
	# Beyaz bıyık ve ağız
	_e(hx + bakis * 6.0, 55, 10, 3.8, beyaz, 1.4)
	_agiz(hx + bakis * 6.0, 59, 3.0)

func _ciftci():
	var hx = _kafa_x()
	var bx = _govde_x()
	var hasir = Color8(228, 192, 92)
	_ayaklar(Color8(90, 60, 40))
	_e(bx, 76, 17, 16, Color8(200, 60, 55))
	_e(bx, 82, 16, 11, Color8(70, 110, 180))
	_dikdortgen(bx - 9, 62, bx - 6, 74, Color8(70, 110, 180))
	_dikdortgen(bx + 6, 62, bx + 9, 74, Color8(70, 110, 180))
	_e(hx, 43, 22, 21, ten)
	_e(hx, 36, 31, 5, hasir)
	_yari_elips(hx, 35, 19, 15, hasir)
	_dikdortgen(hx - 19, 30, hx + 19, 33, Color8(190, 70, 60))
	_gozler(hx, 48.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	_yanaklar(hx, 45)

func _muhendis():
	var hx = _kafa_x()
	var bx = _govde_x()
	var sari = Color8(250, 205, 50)
	_ayaklar(Color8(60, 50, 40))
	_e(bx, 76, 17, 16, Color8(250, 130, 40))
	_dikdortgen(bx - 15, 72, bx + 15, 75, Color8(235, 235, 220))
	_dikdortgen(bx - 15, 80, bx + 15, 83, Color8(235, 235, 220))
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 37, 23, 17, sari)
	_dikdortgen(hx - 26, 36, hx + 26, 40, sari)
	_dikdortgen(hx - 3, 24, hx + 3, 34, Color8(230, 170, 30))
	_gozler(hx, 49.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	_yanaklar(hx, 46)

func _bakici():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(80, 60, 45))
	_e(bx, 76, 17, 16, Color8(190, 160, 110))
	_e(bx, 74, 4, 3.5, Color8(110, 80, 50), 0.0)
	for k in range(3):
		_e(bx - 6 + k * 6, 69, 1.8, 2.2, Color8(110, 80, 50), 0.0)
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 37, 23, 14, Color8(60, 140, 80))
	_dikdortgen(hx + bakis * 8.0 - 2, 36, hx + bakis * 8.0 + 24, 40, Color8(45, 110, 62))
	_gozler(hx, 49.0)
	_agiz(hx + bakis * 6.0, 55, 4.0)
	_yanaklar(hx, 46)

func _sansli():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(60, 170, 80)
	_ayaklar(Color8(40, 70, 45))
	_e(bx, 76, 17, 16, yesil)
	for k in range(4):
		var a = TAU * float(k) / 4.0 + 0.78
		_e(bx + cos(a) * 4.5, 77 + sin(a) * 4.5, 4.0, 4.0, Color8(150, 235, 150), 1.2)
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 36, 20, 15, Color8(40, 130, 60))
	_dikdortgen(hx - 27, 35, hx + 27, 39, Color8(40, 130, 60))
	_dikdortgen(hx - 20, 33, hx + 20, 35, Color8(255, 215, 60))
	_gozler(hx, 48.0)
	_agiz(hx + bakis * 6.0, 55, 5.0)
	_yanaklar(hx, 45)

func _gurultucu():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(30, 30, 40))
	_e(bx, 76, 17, 16, Color8(215, 45, 55))
	_dikdortgen(bx - 15, 78, bx + 15, 80, Color8(20, 20, 25))
	_e(hx, 43, 22, 21, ten)
	for k in range(5):
		var x0 = hx - 16.0 + 8.0 * float(k)
		_poly([Vector2(x0 - 4.0, 34), Vector2(x0, 14.0 + absf(float(k) - 2.0) * 4.0), Vector2(x0 + 4.0, 34)], Color8(250, 90, 190), 1.6)
	_gozler(hx, 47.0)
	_e(hx + bakis * 6.0, 56, 7, 6, Color8(70, 20, 25), 1.6)
	_yanaklar(hx, 45)

func _hayalet():
	var hx = _kafa_x()
	var bx = _govde_x()
	var solgun = Color8(214, 226, 248)
	var dal = sin(zaman * 5.0) * 2.0
	_poly([Vector2(bx - 17, 66), Vector2(bx + 17, 66), Vector2(bx + 19, 94), Vector2(bx + 10, 88 + dal), Vector2(bx + 3, 96), Vector2(bx - 4, 88 - dal), Vector2(bx - 11, 96), Vector2(bx - 19, 92)], solgun, 1.8)
	_e(hx, 43, 22, 21, solgun)
	for s in [-1.0, 1.0]:
		var ex = hx + s * 9.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_e(ex, 44, 5.0, 6.5, Color8(40, 40, 70), 0.0)
	_e(hx + bakis * 6.0, 56, 4.0, 5.0, Color8(40, 40, 70), 0.0)
	_yanaklar(hx, 45)

func _mazosist():
	var hx = _kafa_x()
	var bx = _govde_x()
	_ayaklar(Color8(60, 50, 45))
	_e(bx, 76, 17, 16, Color8(150, 150, 160))
	_cizgi(Vector2(bx - 10, 68), Vector2(bx + 4, 86), 1.8)
	_cizgi(Vector2(bx + 8, 66), Vector2(bx + 12, 80), 1.6)
	_e(hx, 43, 22, 21, ten)
	_yari_elips(hx, 37, 22, 12, Color8(45, 35, 40))
	_dikdortgen(hx - 22, 36, hx + 22, 41, Color8(240, 240, 240))
	var ex2 = hx + 9.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
	_e(ex2, 48, 7.5, 6.5, Color8(130, 70, 150), 0.0)
	_gozler(hx, 48.0)
	_dikdortgen(hx - 12, 52, hx - 5, 54, Color8(240, 235, 215))
	_dikdortgen(hx - 9, 50, hx - 7, 56, Color8(240, 235, 215))
	_agiz(hx + bakis * 6.0, 57, 4.0)

# --- Zombiler (yeni konsept çizimi: büyük kafa, iri parlak gözler, yırtık kıyafet) ---

func _goz_buyuk(ex, ey, r, pr = 2.4, renk = Color8(238, 236, 178)):
	_e(ex, ey, r, r * 1.05, renk, 1.8)
	_e(ex + bakis * 2.0, ey + 0.8, pr, pr * 1.15, OUT, 0.0)
	_e(ex + bakis * 2.0 - 0.9, ey - 0.4, 0.9, 0.9, Color(1, 1, 1), 0.0)

func _dis_agiz(ax, ay, w, h):
	_e(ax, ay, w, h, Color8(60, 20, 28), 1.8)
	for k in range(3):
		var tx = ax - w * 0.6 + w * 0.6 * float(k)
		_dikdortgen(tx - 1.0, ay - h + 0.5, tx + 1.6, ay - h + 3.5, Color8(240, 240, 225))

func _zombi_kollari(bx, yesil, kol_w = 4.5):
	for s in [-1.0, 1.0]:
		var oynat = sin(faz + s) * 2.0 * _hz
		_kapsul(Vector2(bx + s * 14.0, 66.0), Vector2(bx + s * 20.0 + bakis * 9.0, 54.0 + oynat), kol_w, yesil)

func _zombi():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(118, 176, 82)
	_ayaklar(Color8(45, 40, 52))
	_e(bx, 76, 17, 16, Color8(150, 150, 156))
	_cizgi(Vector2(bx - 8, 74), Vector2(bx + 8, 86), 1.6)
	_e(bx + 6, 72, 3.5, 2.5, Color8(150, 55, 50), 0.0)
	_e(bx - 7, 83, 3.0, 2.0, Color8(110, 70, 50), 0.0)
	_zombi_kollari(bx, yesil)
	_e(hx, 43, 22, 21, yesil)
	_e(hx - 13, 33, 4.0, 3.0, Color8(96, 150, 66), 0.0)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 42, 6.5)
	_dis_agiz(hx + bakis * 6.0, 57, 8.0, 4.4)

func _tukuruk():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(124, 184, 78)
	_ayaklar(Color8(45, 40, 52))
	_e(bx, 77, 16, 15, Color8(150, 156, 140))
	_e(bx - 5, 80, 4.0, 3.0, Color8(120, 190, 60), 0.0)
	for s in [-1.0, 1.0]:
		_kapsul(Vector2(bx + s * 14.0, 68.0), Vector2(bx + s * 18.0 + bakis * 6.0, 80.0), 4.2, yesil)
	_e(hx, 44, 22, 20, yesil)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 41, 6.2)
	var ax = hx + bakis * 6.0
	_e(ax, 56, 8.5, 6.5, Color8(60, 20, 28), 1.8)
	_e(ax - 3.0, 53, 2.0, 1.5, Color8(220, 255, 150), 0.0)
	_e(ax, 63.0 + sin(zaman * 5.0) * 1.0, 3.5, 5.0, Color8(150, 235, 60), 1.4)

func _boss():
	var hx = 55.0 + 3.0 * bakis
	var bx = 55.0 + 1.5 * bakis
	for s in [-1.0, 1.0]:
		var f = _sal * s
		var kalk = maxf(0.0, f) * 4.0 * _hz
		_e(55.0 + s * 14.0 + f * 3.0 * _hz, 98.0 - kalk, 9.0, 5.0, Color8(40, 30, 30))
	_e(bx, 77, 30, 22, Color8(70, 50, 40))
	for s in [-1.0, 1.0]:
		var gy = 88.0 + s * _sal * 3.0 * _hz
		_kapsul(Vector2(bx + s * 36.0, 64.0), Vector2(bx + s * 40.0 + bakis * 4.0, gy), 7.0, Color8(70, 130, 60))
	_e(hx, 40, 30, 28, Color8(80, 150, 70))
	_poly([Vector2(hx - 25, 22), Vector2(hx - 31, 4), Vector2(hx - 15, 16)], Color8(240, 225, 170), 2.2)
	_poly([Vector2(hx + 25, 22), Vector2(hx + 31, 4), Vector2(hx + 15, 16)], Color8(240, 225, 170), 2.2)
	for s in [-1.0, 1.0]:
		var ex = hx + s * 12.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 6.0
		_e(ex, 38, 7.5, 7.5, Color8(250, 235, 220), 2.0)
		_e(ex + bakis * 3.0, 39, 3.4, 3.8, Color8(220, 20, 20), 0.0)
		_cizgi(Vector2(ex - s * 10.0, 28.0 - 1.0), Vector2(ex + s * 2.0, 33.0), 3.0)
	var ax = hx + bakis * 6.0
	_e(ax, 57, 15, 6.5, Color8(90, 20, 25), 2.2)
	for k in range(5):
		var tx = ax - 11.0 + 5.5 * float(k)
		_poly([Vector2(tx, 52), Vector2(tx + 4, 52), Vector2(tx + 2, 57)], Color8(245, 245, 230), 0.0)

func _boss_menzilli():
	var hx = 55.0 + 3.0 * bakis
	var bx = 55.0 + 1.5 * bakis
	var nabiz = 1.0 + sin(zaman * 3.0) * 0.06
	for s in [-1.0, 1.0]:
		var f = _sal * s
		var kalk = maxf(0.0, f) * 4.0 * _hz
		_e(55.0 + s * 14.0 + f * 3.0 * _hz, 98.0 - kalk, 9.0, 5.0, Color8(40, 30, 50))
	# Mor-yesil govde ve zehir kesesi
	_e(bx, 77, 30, 22, Color8(78, 56, 96))
	_e(bx, 80, 20.0 * nabiz, 15.0 * nabiz, Color8(150, 220, 70))
	_e(bx - 6, 76, 5.0, 3.5, Color8(215, 255, 150), 0.0)
	for s in [-1.0, 1.0]:
		var gy = 88.0 + s * _sal * 3.0 * _hz
		_kapsul(Vector2(bx + s * 36.0, 64.0), Vector2(bx + s * 40.0 + bakis * 4.0, gy), 7.0, Color8(96, 150, 70))
	_e(hx, 40, 30, 28, Color8(110, 170, 80))
	# Omurga dikenleri (yesil)
	for k in range(3):
		var dx = hx - 14.0 + 14.0 * float(k)
		_poly([Vector2(dx - 6, 16), Vector2(dx, 0 - 2.0 * float(k % 2)), Vector2(dx + 6, 16)], Color8(170, 235, 80), 2.0)
	# Uc goz
	for s in [-1.0, 1.0]:
		var ex = hx + s * 14.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 6.0
		_e(ex, 40, 6.5, 6.5, Color8(250, 245, 200), 2.0)
		_e(ex + bakis * 3.0, 41, 3.0, 3.4, Color8(120, 20, 150), 0.0)
	_e(hx + bakis * 3.0, 30, 5.5, 5.5, Color8(250, 245, 200), 2.0)
	_e(hx + bakis * 4.0, 31, 2.6, 3.0, Color8(120, 20, 150), 0.0)
	# Agiz: zehir damlar
	var ax = hx + bakis * 6.0
	_e(ax, 55, 13, 7.5, Color8(50, 20, 55), 2.2)
	_e(ax, 63.0 + sin(zaman * 5.0) * 2.0, 3.8, 6.0, Color8(160, 240, 60), 1.4)
	for k in range(4):
		var tx = ax - 8.0 + 5.5 * float(k)
		_poly([Vector2(tx, 51), Vector2(tx + 4, 51), Vector2(tx + 2, 56)], Color8(245, 245, 230), 0.0)

func _zirhli():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(112, 165, 80)
	var kask = Color8(52, 54, 66)
	var omuz = Color8(120, 138, 165)
	var yelek = Color8(70, 74, 88)
	_ayaklar(Color8(40, 40, 48))
	_e(bx, 77, 21, 17, yelek)
	_cizgi(Vector2(bx - 14, 66), Vector2(bx - 6, 90), 2.0)
	_cizgi(Vector2(bx + 14, 66), Vector2(bx + 6, 90), 2.0)
	_e(bx, 80, 5.0, 4.0, Color8(110, 116, 130), 1.4)
	for s in [-1.0, 1.0]:
		var oynat = sin(faz + s) * 2.0 * _hz
		_kapsul(Vector2(bx + s * 18.0, 66.0), Vector2(bx + s * 24.0 + bakis * 9.0, 55.0 + oynat), 5.0, yesil)
		_e(bx + s * 20.0, 62, 9.5, 7.5, omuz)
	_e(hx, 46, 21, 20, yesil)
	_yari_elips(hx, 44, 25, 26, kask)
	_dikdortgen(hx - 26, 43, hx + 26, 48, Color8(32, 34, 42))
	_e(hx - 9, 27, 5.0, 2.6, Color8(112, 116, 134), 0.0)
	_cizgi(Vector2(hx - 21, 48), Vector2(hx - 13, 64), 2.0)
	_cizgi(Vector2(hx + 21, 48), Vector2(hx + 13, 64), 2.0)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 9.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 53, 4.6, 1.9)
	_e(hx + bakis * 6.0, 62, 6.5, 3.2, Color8(60, 20, 28), 1.6)

func _surunen():
	var dd = clampf(bakis * 3.0, -1.0, 1.0)
	var ten2 = Color8(118, 176, 82)
	var gomlek = Color8(128, 124, 128)
	for s in [-1.0, 1.0]:
		var f = sin(faz + s * 1.7)
		_kapsul(Vector2(55.0 - dd * 14.0 + s * 6.0, 90.0), Vector2(55.0 - dd * 32.0 + s * 4.0 + f * 3.0 * _hz, 94.0), 4.0, ten2)
	_e(55.0 - dd * 8.0, 87, 24, 11, gomlek)
	_cizgi(Vector2(55.0 - dd * 14.0, 82), Vector2(55.0 - dd * 8.0, 93), 1.6)
	_e(55.0 - dd * 2.0, 84, 3.5, 2.5, Color8(150, 55, 50), 0.0)
	for s in [-1.0, 1.0]:
		var f2 = sin(faz + s * 1.7)
		_kapsul(Vector2(55.0 + dd * 12.0 + s * 8.0, 84.0), Vector2(55.0 + dd * 34.0 + s * 8.0 + f2 * 4.0 * _hz, 92.0), 4.2, ten2)
	var hx = 55.0 + dd * 20.0
	_e(hx, 76, 17, 15, ten2)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 6.5 * (1.0 - 0.25 * absf(bakis)) + bakis * 4.0, 74, 4.8, 1.8)
	_e(hx + bakis * 5.0, 84, 6.0, 3.0, Color8(60, 20, 28), 1.5)

func _patlayici_sirt(px, py, buyuk = 1.0):
	var k = buyuk
	_poly([Vector2(px - 9 * k, py - 14 * k), Vector2(px + 9 * k, py - 14 * k), Vector2(px + 9 * k, py + 14 * k), Vector2(px - 9 * k, py + 14 * k)], Color8(176, 52, 40), 2.2)
	_dikdortgen(px - 9 * k, py + 2 * k, px + 9 * k, py + 5 * k, Color8(60, 40, 38))
	_poly([Vector2(px, py - 11 * k), Vector2(px + 5.5 * k, py - 1 * k), Vector2(px - 5.5 * k, py - 1 * k)], Color8(240, 200, 60), 1.2)
	_cizgi(Vector2(px, py - 14 * k), Vector2(px + 3, py - 24 * k), 2.4, Color8(90, 70, 50))
	var sp = 3.0 + sin(zaman * 30.0) * 1.3
	if ifade == "fitil":
		sp += 3.5
	_e(px + 3, py - 25 * k, sp, sp, Color8(255, 150, 40), 1.0)
	_e(px + 3, py - 25 * k, sp * 0.5, sp * 0.5, Color8(255, 240, 150), 0.0)

func _patlayici():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(118, 176, 82)
	var sg = 1.0
	if bakis < 0.0:
		sg = -1.0
	_patlayici_sirt(bx - sg * 17.0, 72.0)
	_ayaklar(Color8(45, 40, 52))
	_e(bx, 76, 17, 16, Color8(110, 108, 100))
	_cizgi(Vector2(bx - 8, 74), Vector2(bx + 8, 86), 1.6)
	_zombi_kollari(bx, yesil)
	_e(hx, 43, 22, 21, yesil)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 42, 6.5, 2.4, Color8(250, 240, 150))
	_dis_agiz(hx + bakis * 6.0, 57, 8.0, 4.4)

func _elit_patlayici():
	var hx = 55.0 + 3.0 * bakis
	var bx = 55.0 + 1.5 * bakis
	var yesil = Color8(104, 152, 74)
	var kask = Color8(50, 52, 62)
	var sg = 1.0
	if bakis < 0.0:
		sg = -1.0
	_patlayici_sirt(bx - sg * 25.0, 68.0, 1.45)
	for s in [-1.0, 1.0]:
		var f = _sal * s
		var kalk = maxf(0.0, f) * 4.0 * _hz
		_e(55.0 + s * 14.0 + f * 3.0 * _hz, 98.0 - kalk, 9.0, 5.0, Color8(38, 38, 46))
	_e(bx, 76, 27, 21, Color8(66, 70, 84))
	_cizgi(Vector2(bx - 16, 62), Vector2(bx - 8, 94), 2.2)
	_cizgi(Vector2(bx + 16, 62), Vector2(bx + 8, 94), 2.2)
	for s in [-1.0, 1.0]:
		var gy = 88.0 + s * _sal * 3.0 * _hz
		_kapsul(Vector2(bx + s * 30.0, 66.0), Vector2(bx + s * 36.0 + bakis * 4.0, gy), 7.0, yesil)
		_e(bx + s * 26.0, 60, 11.0, 8.5, Color8(120, 138, 165))
	_e(hx, 44, 24, 22, yesil)
	_yari_elips(hx, 42, 28, 28, kask)
	_dikdortgen(hx - 29, 41, hx + 29, 47, Color8(32, 34, 42))
	_e(hx - 10, 24, 5.5, 2.8, Color8(112, 116, 134), 0.0)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 10.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 53, 5.4, 2.0, Color8(250, 215, 120))
	_e(hx + bakis * 6.0, 62, 8.0, 3.6, Color8(60, 20, 28), 1.8)

func _hizli():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(124, 182, 84)
	var kirmizi = Color8(176, 44, 48)
	_ayaklar(Color8(45, 40, 52))
	_e(bx, 76, 17, 16, kirmizi)
	_e(bx, 68, 10, 5, Color8(140, 30, 36), 1.4)
	_cizgi(Vector2(bx - 6, 78), Vector2(bx + 6, 90), 1.6)
	for s in [-1.0, 1.0]:
		var oynat = sin(faz + s * 2.0) * 7.0 * _hz
		_kapsul(Vector2(bx + s * 14.0, 66.0), Vector2(bx + s * 18.0 + bakis * 10.0, 56.0 + oynat), 4.5, yesil)
	_e(hx, 43, 22, 21, yesil)
	_e(hx, 29, 20, 7.0, kirmizi, 1.6)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 44, 6.5)
	_dis_agiz(hx + bakis * 6.0, 58, 7.0, 3.8)

func _bombaci():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(118, 176, 82)
	var sg = 1.0
	if bakis < 0.0:
		sg = -1.0
	_ayaklar(Color8(45, 40, 52))
	_e(bx, 76, 17, 16, Color8(88, 92, 84))
	_cizgi(Vector2(bx - 8, 72), Vector2(bx + 8, 88), 1.6)
	_kapsul(Vector2(bx - sg * 14.0, 66.0), Vector2(bx - sg * 19.0, 56.0 + sin(faz) * 2.0 * _hz), 4.5, yesil)
	var bomba = Vector2(bx + sg * 21.0, 66.0)
	_kapsul(Vector2(bx + sg * 14.0, 66.0), Vector2(bx + sg * 19.0, 68.0), 4.5, yesil)
	_e(bomba.x, bomba.y, 8.5, 8.5, Color8(40, 40, 50))
	_e(bomba.x - 3, bomba.y - 3, 2.2, 2.2, Color(1, 1, 1, 0.6), 0.0)
	_cizgi(Vector2(bomba.x, bomba.y - 8), Vector2(bomba.x + 2, bomba.y - 13), 2.0, Color8(120, 90, 60))
	var sp = 2.6 + sin(zaman * 28.0) * 1.1
	_e(bomba.x + 2, bomba.y - 14, sp, sp, Color8(255, 170, 50), 0.8)
	_e(hx, 43, 22, 21, yesil)
	_poly([Vector2(hx - 22, 28), Vector2(hx + 22, 28), Vector2(hx + 22, 35), Vector2(hx - 22, 35)], Color8(72, 112, 62), 1.8)
	_e(hx - 9, 31, 6.0, 5.0, Color8(190, 205, 215), 1.6)
	_e(hx + 9, 31, 6.0, 5.0, Color8(190, 205, 215), 1.6)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 44, 6.0)
	_dis_agiz(hx + bakis * 6.0, 58, 7.5, 4.0)

func _kirli():
	var hx = _kafa_x()
	var bx = _govde_x()
	var yesil = Color8(136, 206, 66)
	_e(55, 62, 36, 42, Color(0.5, 1.0, 0.2, 0.16), 0.0)
	_ayaklar(Color8(70, 60, 44))
	_e(bx, 76, 17, 16, Color8(112, 86, 62))
	_cizgi(Vector2(bx - 8, 74), Vector2(bx + 8, 86), 1.6)
	for k in range(3):
		var dy = fposmod(zaman * 22.0 + float(k) * 9.0, 22.0)
		_e(bx - 9.0 + 9.0 * float(k), 78.0 + dy, 2.2, 3.2, Color8(150, 235, 60), 0.0)
	_zombi_kollari(bx, yesil)
	_e(hx, 43, 22, 21, yesil)
	_e(hx + 12, 32, 4.0, 3.0, Color8(176, 235, 90), 0.0)
	for s in [-1.0, 1.0]:
		_goz_buyuk(hx + s * 8.0 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0, 42, 6.5, 2.4, Color8(225, 250, 120))
	_dis_agiz(hx + bakis * 6.0, 57, 8.0, 4.4)

func _elit():
	# Tank: kamburlu dev zombi. Yere vurmadan önce kollarını kaldırır (ifade = "vurus")
	var hx = 55.0 + 3.0 * bakis
	var bx = 55.0 + 1.5 * bakis
	var yesil = Color8(104, 150, 74)
	var kolda = (ifade == "vurus")
	for s in [-1.0, 1.0]:
		var f = _sal * s
		var kalk = maxf(0.0, f) * 4.0 * _hz
		_e(55.0 + s * 16.0 + f * 3.0 * _hz, 98.0 - kalk, 10.0, 5.5, Color8(40, 46, 70))
	_e(bx, 80, 21, 14, Color8(52, 60, 92))
	_e(bx, 70, 31, 25, Color8(172, 172, 170))
	_poly([Vector2(bx - 14, 86), Vector2(bx - 9, 97), Vector2(bx - 4, 88)], Color8(172, 172, 170), 1.6)
	_poly([Vector2(bx + 6, 88), Vector2(bx + 12, 98), Vector2(bx + 16, 86)], Color8(172, 172, 170), 1.6)
	_e(bx + 12, 66, 5.0, 3.5, Color8(150, 55, 50), 0.0)
	_e(bx - 14, 78, 4.0, 3.0, Color8(120, 100, 80), 0.0)
	for s in [-1.0, 1.0]:
		var el = Vector2(bx + s * 40.0 + bakis * 4.0, 90.0 + s * _sal * 3.0 * _hz)
		if kolda:
			el = Vector2(bx + s * 34.0, 22.0)
		_kapsul(Vector2(bx + s * 30.0, 58.0), el, 9.0, yesil)
		_e(el.x, el.y + 3.0, 11.0, 10.0, yesil)
	_e(hx, 44, 20, 18, yesil)
	for s in [-1.0, 1.0]:
		var ex = hx + s * 8.5 * (1.0 - 0.25 * absf(bakis)) + bakis * 5.0
		_goz_buyuk(ex, 42, 5.2, 2.2, Color8(250, 225, 120))
		_cizgi(Vector2(ex - s * 8.0, 33.0), Vector2(ex + s * 2.0, 38.0), 3.0)
	var ax = hx + bakis * 6.0
	_e(ax, 55, 11.0, 5.0, Color8(60, 20, 28), 1.8)
	_poly([Vector2(ax - 9, 52), Vector2(ax - 7, 45), Vector2(ax - 5, 52)], Color8(240, 235, 210), 1.0)
	_poly([Vector2(ax + 5, 52), Vector2(ax + 7, 45), Vector2(ax + 9, 52)], Color8(240, 235, 210), 1.0)

func _karga():
	var dd = clampf(bakis * 3.0, -1.0, 1.0)
	# Dururken bakış 0 olunca çokgenler tek çizgiye çöküp hata veriyordu
	if absf(dd) < 0.35:
		if bakis < 0.0:
			dd = -0.35
		else:
			dd = 0.35
	var govde = Color8(40, 40, 56)
	var kanat = Color8(58, 58, 80)
	var cirp = sin(zaman * 22.0)
	# Uzak kanat
	_poly([Vector2(55 - dd * 4, 54), Vector2(55 - dd * 18, 54 - 22.0 * cirp - 6), Vector2(55 - dd * 30, 56 - 12.0 * cirp), Vector2(55 + dd * 4, 58)], Color8(48, 48, 68), 2.0)
	# Kuyruk
	_poly([Vector2(55 - dd * 16, 54), Vector2(55 - dd * 36, 50), Vector2(55 - dd * 34, 64), Vector2(55 - dd * 14, 62)], govde, 2.0)
	_e(55, 58, 20, 13, govde)
	# Yakın kanat
	_poly([Vector2(55 + dd * 2, 52), Vector2(55 - dd * 14, 52 - 26.0 * cirp - 8), Vector2(55 - dd * 28, 54 - 16.0 * cirp), Vector2(55 + dd * 6, 60)], kanat, 2.0)
	var hx = 55.0 + dd * 17.0
	_e(hx, 46, 10, 9.5, govde)
	_poly([Vector2(hx + dd * 8, 43), Vector2(hx + dd * 19, 48), Vector2(hx + dd * 8, 51)], Color8(240, 170, 50), 1.8)
	_e(hx + dd * 3, 43, 3.0, 3.0, Color8(250, 250, 250), 1.2)
	_e(hx + dd * 4, 43.5, 1.3, 1.5, OUT, 0.0)

func _kopek():
	var bd = clampf(bakis * 3.0, -1.0, 1.0)
	var kahve = Color8(166, 115, 69)
	var koyu = Color8(90, 56, 31)
	var krem = Color8(237, 214, 166)
	_e(55, 90, 20, 4, Color(0, 0, 0, 0.2), 0.0)
	var bacaklar = [-14.0, -6.0, 6.0, 14.0]
	for k in range(4):
		var f = sin(faz + float(k) * 1.6)
		var lx = 55.0 + bacaklar[k] * bd + f * 3.0 * _hz
		if absf(bd) < 0.3:
			lx = 55.0 + bacaklar[k] * 0.6 + f * 3.0 * _hz
		_e(lx, 84.0 - maxf(0.0, f) * 3.0 * _hz, 4.0, 5.0, koyu)
	var kx = 55.0 - bd * 22.0
	_kapsul(Vector2(kx, 66), Vector2(kx - bd * 7.0, 52.0 + sin(zaman * 14.0) * 4.0), 2.8, kahve)
	_e(55, 70, 22, 13, kahve)
	_e(55, 76, 14, 6, krem, 0.0)
	var hx = 55.0 + bd * 20.0
	_e(hx - 8.0, 48, 4.5, 7, koyu)
	_e(hx + 8.0, 48, 4.5, 7, koyu)
	_e(hx, 58, 13, 12, kahve)
	_e(hx + bd * 9.0, 62, 7, 5, krem, 1.8)
	_e(hx + bd * 14.0, 60, 2.5, 2.0, OUT, 0.0)
	for s in [-1.0, 1.0]:
		_e(hx + bd * 3.0 + s * 5.0, 55, 2.2, 3.0, OUT, 0.0)
		_e(hx + bd * 3.0 + s * 5.0 - 0.6, 54, 0.8, 1.0, Color(1, 1, 1), 0.0)

func _taret(govde = Color8(80, 130, 190), kafa = Color8(150, 200, 240), uc = Color8(230, 150, 40)):
	_e(55, 88, 22, 11, Color8(110, 116, 128))
	_e(55, 85, 17, 7, Color8(150, 156, 168), 0.0)
	_e(55, 68, 14, 13, govde)
	_e(55, 64, 8, 6, kafa, 0.0)
	if sin(zaman * 6.0) > 0.0:
		_e(66, 74, 2.4, 2.4, Color8(230, 50, 50), 0.0)
	# Namlu hedefe döner, ateş edince geri teper
	var onceki_taban = _taban
	var onceki_ofset = _ofset
	_ofset = Vector2.ZERO
	_taban = onceki_taban * Transform2D(aci, Vector2(0.0, 8.0))
	var g = 4.0 * tepki
	_poly([Vector2(-g, -4.5), Vector2(26.0 - g, -3.5), Vector2(26.0 - g, 3.5), Vector2(-g, 4.5)], Color8(70, 76, 90), 2.4)
	_poly([Vector2(22.0 - g, -5.0), Vector2(30.0 - g, -5.0), Vector2(30.0 - g, 5.0), Vector2(22.0 - g, 5.0)], uc, 2.0)
	_taban = onceki_taban
	_ofset = onceki_ofset

# --- Silahlar: ateş ettiği yöne dönerler ---

func _silahlari_ciz():
	for w in silahlar:
		var f = clampf(bakis * 2.5, -1.0, 1.0)
		if absf(f) < 0.35:
			f = 0.35
			if bakis < 0.0:
				f = -0.35
		# Altı slot: elin durduğu yerler (gövdenin önü, yanları ve altı)
		var sx = 18.0 * f
		var syk = 8.0
		match int(w["slot"]):
			1:
				sx = -15.0 * f
			2:
				sx = 3.0 * f
				syk = 22.0
			3:
				sx = 27.0 * f
				syk = 20.0
			4:
				sx = -24.0 * f
				syk = 20.0
			5:
				sx = 3.0 * f
				syk = -2.0
		var sil_aci = w["aci"]
		var sil_tepki = w["tepki"]
		var yakin = YAKIN_SILAHLAR.has(w["id"])
		var salla = 0.0
		var geri = Vector2.ZERO
		if yakin:
			salla = -1.4 * sil_tepki * w["yon"]
		elif w["id"] == "mizrak":
			geri = Vector2(cos(sil_aci), sin(sil_aci)) * (10.0 * sil_tepki)
		else:
			geri = Vector2(cos(sil_aci), sin(sil_aci)) * (-4.0 * sil_tepki)
		var sy = 1.0
		if cos(sil_aci) < 0.0:
			sy = -1.0
		var kon = Vector2(sx, syk + _zip) + geri
		_ofset = Vector2.ZERO
		_taban = Transform2D(0.0, kon)
		var el_renk = ten
		var el_r = 4.5
		if KARAKTER_SIRA.has(id):
			el_renk = Color8(250, 248, 244)
			el_r = 5.0
		_e(0, 0, el_r, el_r, el_renk, 1.8)
		_taban = Transform2D(sil_aci + salla, kon) * Transform2D(Vector2(1.0, 0.0), Vector2(0.0, sy), Vector2.ZERO)
		_silah_sekli(w["id"])

func _silah_sekli(sid):
	match sid:
		"bicak":
			_poly([Vector2(-6, -2.4), Vector2(6, -2.4), Vector2(6, 2.4), Vector2(-6, 2.4)], Color8(120, 80, 50), 1.8)
			_poly([Vector2(6, -3.5), Vector2(26, -3), Vector2(34, 0), Vector2(26, 3.5), Vector2(6, 3.5)], Color8(215, 222, 232), 2.0)
		"ingiliz_anahtari":
			_poly([Vector2(-8, -2.4), Vector2(26, -2.4), Vector2(26, 2.4), Vector2(-8, 2.4)], Color8(120, 126, 138), 2.0)
			_poly([Vector2(26, -7), Vector2(38, -7), Vector2(38, -3), Vector2(32, -3), Vector2(32, 3), Vector2(38, 3), Vector2(38, 7), Vector2(26, 7)], Color8(150, 156, 168), 2.0)
		"sopa":
			_poly([Vector2(-4, -2.2), Vector2(12, -2.8), Vector2(30, -5), Vector2(32, 0), Vector2(30, 5), Vector2(12, 2.8), Vector2(-4, 2.2)], Color8(196, 138, 76), 2.2)
		"boks_eldiveni":
			_e(10, 0, 9, 9, Color8(215, 45, 45), 2.2)
			_poly([Vector2(-4, -5), Vector2(2, -5), Vector2(2, 5), Vector2(-4, 5)], Color8(245, 245, 245), 1.8)
		"pala":
			_poly([Vector2(-6, -2), Vector2(8, -2), Vector2(8, 2), Vector2(-6, 2)], Color8(120, 80, 50), 1.8)
			_poly([Vector2(8, -4), Vector2(32, -6), Vector2(40, 1), Vector2(32, 7), Vector2(8, 4)], Color8(205, 212, 222), 2.2)
		"tabanca":
			_poly([Vector2(-2, -3.5), Vector2(16, -3.5), Vector2(16, 1.5), Vector2(7, 1.5), Vector2(6, 9), Vector2(0, 9), Vector2(0, 1.5), Vector2(-2, 1.5)], Color8(80, 86, 98), 2.0)
		"uzi":
			_poly([Vector2(-3, -4), Vector2(22, -4), Vector2(22, 2), Vector2(13, 2), Vector2(12, 12), Vector2(7, 12), Vector2(7, 2), Vector2(-3, 2)], Color8(70, 76, 88), 2.0)
			_poly([Vector2(22, -2.5), Vector2(30, -2.5), Vector2(30, 0.5), Vector2(22, 0.5)], Color8(120, 126, 138), 1.6)
		"pompali":
			_poly([Vector2(-8, -2.5), Vector2(8, -3.5), Vector2(8, 3.5), Vector2(-8, 3.5)], Color8(150, 100, 60), 2.0)
			_poly([Vector2(8, -3), Vector2(36, -3), Vector2(36, 1), Vector2(8, 1)], Color8(120, 126, 138), 2.0)
			_poly([Vector2(16, -1), Vector2(26, -1), Vector2(26, 5), Vector2(16, 5)], Color8(150, 100, 60), 1.8)
		"tufek":
			_poly([Vector2(-9, -3), Vector2(8, -3.5), Vector2(8, 3.5), Vector2(-9, 4)], Color8(150, 100, 60), 2.0)
			_poly([Vector2(8, -4), Vector2(28, -4), Vector2(28, 3), Vector2(8, 3)], Color8(70, 76, 88), 2.0)
			_poly([Vector2(28, -2), Vector2(42, -2), Vector2(42, 1), Vector2(28, 1)], Color8(120, 126, 138), 1.8)
		"keskin":
			_poly([Vector2(-9, -3), Vector2(8, -3.5), Vector2(8, 3.5), Vector2(-9, 4)], Color8(150, 100, 60), 2.0)
			_poly([Vector2(8, -4), Vector2(30, -4), Vector2(30, 3), Vector2(8, 3)], Color8(70, 76, 88), 2.0)
			_poly([Vector2(30, -2), Vector2(52, -2), Vector2(52, 1), Vector2(30, 1)], Color8(120, 126, 138), 1.8)
			_poly([Vector2(12, -10), Vector2(26, -10), Vector2(26, -4), Vector2(12, -4)], Color8(60, 150, 200), 1.8)
		"roketatar":
			_poly([Vector2(-14, -8), Vector2(-8, -6), Vector2(-8, 6), Vector2(-14, 8)], Color8(70, 80, 70), 1.8)
			_poly([Vector2(-8, -5), Vector2(34, -5), Vector2(34, 5), Vector2(-8, 5)], Color8(90, 120, 70), 2.2)
			_e(36, 0, 5, 5.5, Color8(230, 80, 40), 2.0)
		"alev_makinesi":
			_poly([Vector2(-6, -4), Vector2(14, -4), Vector2(14, 4), Vector2(-6, 4)], Color8(190, 60, 50), 2.0)
			_poly([Vector2(14, -2.5), Vector2(32, -2.5), Vector2(32, 2.5), Vector2(14, 2.5)], Color8(90, 96, 108), 2.0)
			_e(-2, 9, 6.5, 6.5, Color8(230, 160, 60), 1.8)
			_poly([Vector2(32, -3), Vector2(39.0 + sin(zaman * 18.0) * 2.0, 0), Vector2(32, 3)], Color8(255, 150, 40), 1.4)
		"gatling":
			_poly([Vector2(-6, -6), Vector2(10, -6), Vector2(10, 6), Vector2(-6, 6)], Color8(70, 76, 88), 2.0)
			_poly([Vector2(10, -5), Vector2(34, -5), Vector2(34, -2), Vector2(10, -2)], Color8(120, 126, 138), 1.6)
			_poly([Vector2(10, -1.5), Vector2(34, -1.5), Vector2(34, 1.5), Vector2(10, 1.5)], Color8(120, 126, 138), 1.6)
			_poly([Vector2(10, 2), Vector2(34, 2), Vector2(34, 5), Vector2(10, 5)], Color8(120, 126, 138), 1.6)
			_poly([Vector2(-4, 6), Vector2(2, 6), Vector2(2, 14), Vector2(-4, 14)], Color8(150, 100, 60), 1.8)
		"mizrak":
			_poly([Vector2(-10, -1.8), Vector2(34, -1.8), Vector2(34, 1.8), Vector2(-10, 1.8)], Color8(150, 100, 60), 1.8)
			_poly([Vector2(34, -5.5), Vector2(54, 0), Vector2(34, 5.5)], Color8(205, 212, 222), 2.0)
		"firlatma_bicagi":
			_poly([Vector2(-6, -2), Vector2(4, -2), Vector2(4, 2), Vector2(-6, 2)], Color8(120, 80, 50), 1.8)
			_poly([Vector2(4, -3.5), Vector2(20, -3.5), Vector2(28, 0), Vector2(20, 3.5), Vector2(4, 3.5)], Color8(215, 222, 232), 2.0)
		"sok":
			_poly([Vector2(-2, -3.5), Vector2(14, -3.5), Vector2(14, 1.5), Vector2(6, 1.5), Vector2(5, 9), Vector2(-1, 9), Vector2(-1, 1.5), Vector2(-2, 1.5)], Color8(60, 110, 190), 2.0)
			_poly([Vector2(14, -2.5), Vector2(26, -2.5), Vector2(26, 1), Vector2(14, 1)], Color8(120, 126, 138), 1.8)
			_e(19, -4.5, 2.4, 4.0, Color8(255, 226, 80), 1.6)
			_e(28, -0.8, 3.0, 3.0, Color8(190, 230, 255), 1.4)
		"tirpan":
			_poly([Vector2(-10, -1.6), Vector2(44, -1.6), Vector2(44, 1.6), Vector2(-10, 1.6)], Color8(150, 100, 60), 1.8)
			_poly([Vector2(38, -2), Vector2(40, -14), Vector2(48, -24), Vector2(62, -28), Vector2(50, -16), Vector2(46, -8), Vector2(46, -2)], Color8(205, 212, 222), 2.0)
		"balyoz":
			_poly([Vector2(-6, -2), Vector2(26, -2), Vector2(26, 2), Vector2(-6, 2)], Color8(150, 100, 60), 1.8)
			_poly([Vector2(24, -10), Vector2(42, -10), Vector2(42, 10), Vector2(24, 10)], Color8(120, 126, 138), 2.2)
			_poly([Vector2(24, -3), Vector2(42, -3), Vector2(42, 3), Vector2(24, 3)], Color8(90, 96, 108), 1.4)
		"kurek":
			_poly([Vector2(-10, -1.6), Vector2(30, -1.6), Vector2(30, 1.6), Vector2(-10, 1.6)], Color8(150, 100, 60), 1.8)
			_poly([Vector2(28, -8), Vector2(40, -9), Vector2(50, 0), Vector2(40, 9), Vector2(28, 8)], Color8(150, 156, 168), 2.0)
		"molotof":
			_e(8, 0, 9, 6, Color8(90, 175, 100), 2.0)
			_poly([Vector2(14, -2.5), Vector2(24, -2.5), Vector2(24, 2.5), Vector2(14, 2.5)], Color8(90, 175, 100), 1.8)
			_poly([Vector2(24, -3.5), Vector2(31.0 + sin(zaman * 20.0) * 2.0, 0), Vector2(24, 3.5)], Color8(255, 150, 40), 1.4)
