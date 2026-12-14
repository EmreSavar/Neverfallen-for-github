extends Node2D

const OUT = Color(0.169, 0.114, 0.102)

var yon = Vector2.RIGHT
var hiz = 500.0
var hasar = 1.0
var kritik = false
var omur = 4.0
var dusman_mermisi = false
var menzil = 100000.0
var delici = 0
var alan = 0.0
var renk = Color(1.0, 0.9, 0.2)
var boyut = 8.0
var stil = "tabanca"
var yakar = false
var delici_azalma = 0.0

var gidilen = 0.0
var vurulanlar = []
var zaman = 0.0

func _ready():
	# Eski kare görünümünü gizle, mermiyi kodla çiz
	for c in get_children():
		if c is ColorRect:
			c.visible = false
	if dusman_mermisi:
		renk = Color(0.75, 0.9, 0.2)
		stil = "tukuruk"
	rotation = yon.angle()
	zaman = randf() * 6.0
	queue_redraw()

func _physics_process(delta):
	zaman += delta
	if stil == "roketatar" or stil == "alev_makinesi" or stil == "alev_taret" or stil == "firlatma_bicagi":
		queue_redraw()
	var adim = hiz * delta
	position += yon * adim
	gidilen += adim
	omur -= delta
	if omur <= 0.0 or gidilen >= menzil:
		# Roket menzilin sonunda da patlar
		if alan > 0.0 and not dusman_mermisi:
			patlat()
		queue_free()
		return

	if dusman_mermisi:
		oyuncuyu_kontrol()
	else:
		dusmanlari_kontrol()

# --- Görünüm: mermi +x yönüne bakar, düğüm yöne döndürülmüştür ---

func _kapsul(a, b, w, ic):
	draw_line(a, b, OUT, (w + 1.6) * 2.0)
	draw_circle(a, w + 1.6, OUT)
	draw_circle(b, w + 1.6, OUT)
	draw_line(a, b, ic, w * 2.0)
	draw_circle(a, w, ic)
	draw_circle(b, w, ic)

func _poly(pts, ic):
	var p = PackedVector2Array(pts)
	draw_colored_polygon(p, ic)
	var k = PackedVector2Array(p)
	k.append(p[0])
	draw_polyline(k, OUT, 2.0)

func _draw():
	if stil == "roketatar":
		var alev = 5.0 + sin(zaman * 55.0) * 3.0
		_poly([Vector2(-10, -4), Vector2(-24 - alev, 0), Vector2(-10, 4)], Color(1.0, 0.55, 0.15))
		_poly([Vector2(-10, -2), Vector2(-18 - alev * 0.5, 0), Vector2(-10, 2)], Color(1.0, 0.92, 0.4))
		_poly([Vector2(-12, -5), Vector2(-19, -10), Vector2(-5, -5)], Color(0.85, 0.2, 0.15))
		_poly([Vector2(-12, 5), Vector2(-19, 10), Vector2(-5, 5)], Color(0.85, 0.2, 0.15))
		_kapsul(Vector2(-10, 0), Vector2(6, 0), 5.0, Color(0.78, 0.8, 0.84))
		_poly([Vector2(8, -5), Vector2(19, 0), Vector2(8, 5)], Color(0.92, 0.28, 0.16))
	elif stil == "pompali":
		draw_circle(Vector2.ZERO, boyut * 0.5 + 1.8, OUT)
		draw_circle(Vector2.ZERO, boyut * 0.5, renk)
		draw_circle(Vector2(-1, -1), boyut * 0.18, Color(1, 1, 1, 0.8))
	elif stil == "keskin":
		draw_line(Vector2(-70, 0), Vector2(-25, 0), Color(renk.r, renk.g, renk.b, 0.15), 3.0)
		draw_line(Vector2(-40, 0), Vector2(-8, 0), Color(renk.r, renk.g, renk.b, 0.4), 4.0)
		_kapsul(Vector2(-14, 0), Vector2(14, 0), 3.2, renk)
		draw_line(Vector2(-10, -0.5), Vector2(10, -0.5), Color(1, 1, 1, 0.85), 1.4)
	elif stil == "tukuruk":
		draw_circle(Vector2(-8, 0), 3.0, Color(renk.r, renk.g, renk.b, 0.45))
		draw_circle(Vector2.ZERO, 6.0 + 1.8, OUT)
		draw_circle(Vector2.ZERO, 6.0, renk)
		draw_circle(Vector2(-2, -2), 1.8, Color(1, 1, 1, 0.8))
	elif stil == "alev_makinesi" or stil == "alev_taret":
		var k = clampf(gidilen / 120.0, 0.0, 1.0)
		var r = 5.0 + 5.0 * k
		draw_circle(Vector2.ZERO, r, Color(1.0, 0.35, 0.1, 0.55 * (1.0 - 0.5 * k)))
		draw_circle(Vector2(1, 0), r * 0.65, Color(1.0, 0.65, 0.2, 0.8 * (1.0 - 0.4 * k)))
		draw_circle(Vector2(2, 0), r * 0.35, Color(1.0, 0.95, 0.6, 0.9))
	elif stil == "firlatma_bicagi":
		draw_set_transform(Vector2.ZERO, zaman * 22.0, Vector2.ONE)
		_poly([Vector2(-11, -2), Vector2(-3, -2), Vector2(-3, 2), Vector2(-11, 2)], Color(0.55, 0.36, 0.2))
		_poly([Vector2(-3, -3.5), Vector2(12, -3.5), Vector2(19, 0), Vector2(12, 3.5), Vector2(-3, 3.5)], Color(0.86, 0.89, 0.95))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif stil == "gatling":
		_kapsul(Vector2(-7, 0), Vector2(7, 0), 2.0, renk)
		draw_line(Vector2(-5, -0.5), Vector2(5, -0.5), Color(1, 1, 1, 0.9), 1.2)
	elif stil == "taret":
		draw_circle(Vector2.ZERO, 5.0, OUT)
		draw_circle(Vector2.ZERO, 3.4, renk)
	else:
		# Tabanca, uzi, tüfek: ışıklı kurşun
		var uz = boyut * 0.8
		_kapsul(Vector2(-uz, 0), Vector2(uz, 0), boyut * 0.28, renk)
		draw_line(Vector2(-uz * 0.6, -boyut * 0.1), Vector2(uz * 0.8, -boyut * 0.1), Color(1, 1, 1, 0.8), 1.2)

func oyuncuyu_kontrol():
	var o = get_tree().get_first_node_in_group("oyuncu")
	if o == null:
		return
	if position.distance_to(o.position) < 16.0:
		o.hasar_al(hasar)
		queue_free()

func dusmanlari_kontrol():
	for d in get_tree().get_nodes_in_group("dusman"):
		if d.oldu:
			continue
		if vurulanlar.has(d):
			continue
		if position.distance_to(d.position) < d.vurulma_yaricapi:
			if vur(d):
				return

# true dönerse mermi yok oldu demektir
func vur(d):
	if alan > 0.0:
		patlat()
		queue_free()
		return true
	d.hasar_al(hasar, kritik)
	if stil == "pompali" and d.has_method("geri_it"):
		d.geri_it(yon, 60.0)
	# Can çalma sadece oyuncunun doğrudan isabetlerinde (taret ve patlama sayılmaz)
	if stil != "taret" and stil != "alev_taret":
		var o = get_tree().get_first_node_in_group("oyuncu")
		if o != null:
			o.can_calma_uygula()
			o.vurus_etkisi(d, hasar, kritik, o.SILAHLAR.get(stil, {}))
	if yakar and d.has_method("yak"):
		d.yak(2.5, hasar * 1.5)
	vurulanlar.append(d)
	if delici_azalma > 0.0:
		hasar *= (1.0 - delici_azalma)
	if vurulanlar.size() > delici:
		queue_free()
		return true
	return false

func patlat():
	var merkez = position
	for d in get_tree().get_nodes_in_group("dusman"):
		if d.oldu:
			continue
		if merkez.distance_to(d.position) < alan + d.vurulma_yaricapi:
			d.hasar_al(hasar, kritik)
	var ebeveyn = get_parent()
	if ebeveyn.has_method("efekt_goster"):
		ebeveyn.efekt_goster(merkez, alan, Color(1.0, 0.5, 0.1, 0.5))
	if ebeveyn.has_method("ses_cal"):
		ebeveyn.ses_cal("patlama", -5.0)
	if ebeveyn.has_method("sars"):
		ebeveyn.sars(3.0)
