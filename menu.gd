extends CanvasLayer

# Neverfallen menüleri: ana menü, karakter seçimi, silah seçimi, ayarlar,
# nasıl oynanır, duraklatma menüsü ve istatistikler. Hepsi kodla çizilir.

const CIZIM = preload("res://cizim.gd")
const W = 648.0
const H = 1152.0
const KOYU = Color(0.10, 0.07, 0.16)
const SARI = Color(1.0, 0.85, 0.2)
const YESIL = Color(0.50, 0.78, 0.22)
const MOR = Color(0.58, 0.38, 0.88)
const MAVI = Color(0.25, 0.55, 0.90)
const TURUNCU = Color(0.95, 0.55, 0.15)
const KIRMIZI = Color(0.85, 0.28, 0.30)
const GRI = Color(0.38, 0.35, 0.50)
const KART = Color(0.20, 0.17, 0.32)
const KART_SECILI = Color(0.27, 0.23, 0.42)
const PANEL = Color(0.15, 0.12, 0.25)

const KARAKTERLER = [
	{"id": "herhangi", "ad": "Herhangi Bir Adam", "can": 40, "hiz": 200, "silah": "tabanca",
		"artilar": ["Dengeli, özel bir yeteneği yok"], "eksiler": ["Özel bir yeteneği de yok"],
		"aciklama": "Sıradan biri. Hayatta kalmaya çalışıyor."},
	{"id": "doktor", "ad": "Doktor", "can": 40, "hiz": 200, "silah": "tabanca",
		"artilar": ["Can yenilenmesi +0.4/sn"], "eksiler": ["Atış hızı %15 düşük"],
		"aciklama": "Dayanıklı kalmayı sever, kendini iyileştirir."},
	{"id": "kosucu", "ad": "Koşucu", "can": 40, "hiz": 240, "silah": "uzi",
		"artilar": ["Hız %20 fazla"], "eksiler": ["Dururken zırhı -50"],
		"aciklama": "Zombilerden kaçmakta çok iyi, ama durunca savunmasız."},
	{"id": "boksor", "ad": "Boksör", "can": 40, "hiz": 200, "silah": "boks_eldiveni",
		"artilar": ["%10 kaçınma", "Vuruşlar %25 ihtimalle düşmanı iter"], "eksiler": ["Hasar %20 düşük", "Menzil -12"],
		"aciklama": "Yumruklarına güvenir, ateşli silahı sevmez."},
	{"id": "asker", "ad": "Asker", "can": 40, "hiz": 200, "silah": "tabanca",
		"artilar": ["Hasar %40 fazla", "Atış hızı %40 fazla", "Toplama menzili +20"], "eksiler": ["Düşmanlar %60 daha fazla gelir"],
		"aciklama": "Silahı bol, düşmanı bol."},
	{"id": "ihtiyar", "ad": "İhtiyar", "can": 40, "hiz": 180, "silah": "sopa",
		"artilar": ["Düşmanlar %20 daha az gelir"], "eksiler": ["Hız %10 düşük", "Hasar %10 düşük"],
		"aciklama": "Elinde bastonu var, acelesi yok."},
	{"id": "ciftci", "ad": "Çiftçi", "can": 34, "hiz": 200, "silah": "sopa",
		"artilar": ["Toplama menzili +45", "Her 30 malzemede %3 hasar", "Eşyalar %8 ucuz"], "eksiler": ["Maks. can %15 düşük"],
		"aciklama": "Toprağı sever, hasadı bol olur."},
	{"id": "muhendis", "ad": "Mühendis", "can": 40, "hiz": 200, "silah": "ingiliz_anahtari",
		"artilar": ["Taretle başlar", "Taretler birbirine yakın kurulur"], "eksiler": ["Hasar %30 düşük"],
		"aciklama": "Kendi işini makineler yapsın ister."},
	{"id": "profesor", "ad": "Profesör", "can": 40, "hiz": 200, "silah": "tabanca",
		"artilar": ["XP kazancı %30 fazla", "+10 şans"], "eksiler": ["Zırh -10"],
		"aciklama": "Bilgisi çok, dayanıklılığı az."},
	{"id": "gurultucu", "ad": "Gürültücü", "can": 40, "hiz": 200, "silah": "pompali",
		"artilar": ["Hasar %25 fazla", "Malzeme düşürme %20 fazla"], "eksiler": ["Düşmanlar %40 daha fazla gelir", "Alınan hasar %15 fazla"],
		"aciklama": "Bağırır, zombiler duyar."},
	{"id": "hayalet", "ad": "Hayalet", "can": 40, "hiz": 200, "silah": "uzi",
		"artilar": ["Kaçınma +%40 (en fazla %80)"], "eksiler": ["Zırh -80"],
		"aciklama": "Zor yakalanır, ama vurulunca acıtır."},
	{"id": "mazosist", "ad": "Mazoşist", "can": 50, "hiz": 200, "silah": "boks_eldiveni",
		"artilar": ["Her hasar yediğinde hasarı %5 artar", "+10 can, +2 can/sn, +8 zırh"], "eksiler": ["Hasar %70 düşük"],
		"aciklama": "Acı onu güçlendirir."},
]
const KILITLI_KARAKTER_SAYISI = 0

const SILAH_SIRASI = ["bicak", "boks_eldiveni", "sopa", "ingiliz_anahtari", "pala", "balyoz", "kurek", "mizrak", "alev_makinesi", "tabanca", "uzi", "pompali", "gatling", "tufek", "keskin", "roketatar"]
const SINIF_ADLARI = {"ates": "Ateşli", "yakin": "Yakın dövüş", "ozel": "Özel"}
const BASLANGIC_SILAHLARI = ["bicak", "boks_eldiveni", "sopa", "ingiliz_anahtari", "pala", "balyoz", "kurek", "mizrak", "alev_makinesi", "tabanca", "uzi", "pompali", "gatling", "tufek", "keskin", "roketatar"]
const SILAH_KISA = {"bicak": "Bıçak", "boks_eldiveni": "Boks Eld.", "sopa": "Sopa", "ingiliz_anahtari": "Anahtar",
	"tabanca": "Tabanca", "uzi": "Uzi", "pompali": "Pompalı", "pala": "Satır", "balyoz": "Çekiç", "kurek": "Kürek",
	"mizrak": "Mızrak", "alev_makinesi": "Alev", "gatling": "Minigun", "tufek": "Mak. Tüfek", "keskin": "Keskin", "roketatar": "Roketatar"}
const SILAH_ACIKLAMA = {
	"bicak": "Hızlı ve keskin. Seviye atladıkça çok hızlanır.",
	"boks_eldiveni": "Çok hızlı yumruklar, kısa menzil.",
	"sopa": "Çevrendeki zombilere birden vurur. Sağlam ve güvenilir.",
	"ingiliz_anahtari": "Her anahtar sana bir taret kurar. Taretler saniyede 2 kez ateş eder.",
	"tabanca": "Güvenilir atışlar, en yakın zombiyi vurur.",
	"uzi": "Çok hızlı ama her kurşun zayıf.",
	"pompali": "Yakın mesafede saçma yağmuru, zombileri biraz geri iter.",
	"pala": "Ağır vuruş, zombiyi kanatır (zamanla hasar).",
	"balyoz": "Çok sert vurur, geri iter ve sersemletir. Yavaştır.",
	"kurek": "Geniş süpürme, kalabalığa iyi gelir.",
	"mizrak": "Uzun menzilli saplama, öndeki herkese vurur.",
	"alev_makinesi": "Kısa menzilde alev püskürtür, zombileri yakar.",
	"gatling": "Çok hızlı ateş eden ağır silah.",
	"tufek": "Dengeli, hızlı ve uzun menzilli seri ateş.",
	"keskin": "Çok güçlü, zombilerin içinden geçen uzun menzilli atış.",
	"roketatar": "Yavaş ama patlama ile alana hasar verir.",
}

const AYAR_SATIRLARI = [["muzik", "Müzik"], ["efekt", "Efekt sesleri"], ["sarsinti", "Ekran sarsıntısı"], ["yazilar", "Hasar yazıları"]]

var ana = null
var ekranlar = {}
var aktif = ""
var sure = 0.0
var animli = []
var ayar_donus = "menu"
var secili_karakter = 0
var secili_silah = "sopa"

var menu_butonlari = {}
var zorluk_yazi = null
var zorluk_sol = null
var zorluk_sag = null
var kahraman_tutucu = null
var vitrin_ad = null
var vitrin_istat = null
var oyna_alt_yazi = null
var kar_hucreleri = []
var kar_sprite_listesi = []
var kar_ad_listesi = []
var kd_ileri
var kd_tutucu
var kd_ad
var kd_silah_yazi
var kd_silah_ikon_tutucu
var kd_istat

var silah_hucreleri = {}
var sd_tutucu
var sd_ad
var sd_tur
var sd_istat
var sd_uyari
var sd_basla

var ayar_butonlari = {}
var ist_icerik
var onay_kutusu

func _ready():
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_menu_kur()
	_karakter_kur()
	_silah_kur()
	_ayar_kur()
	_nasil_kur()
	_duraklat_kur()
	_istatistik_kur()

func _process(delta):
	sure += delta
	for a in animli:
		var n = a["n"]
		if not is_instance_valid(n):
			continue
		if not n.is_visible_in_tree():
			continue
		var h = absf(sin(sure * a["hiz"] + a["faz"]))
		n.position.y = a["y0"] - h * a["yuk"]
		var s = a["olcek"]
		n.scale = Vector2(s * (1.0 + 0.05 * (1.0 - h)), s * (1.0 - 0.06 * (1.0 - h)))
		if a["yon"] != 0.0:
			n.yon_x = a["yon"]
		else:
			n.yon_x = sin(sure * 0.7 + a["faz"]) * 0.9

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if aktif == "" or aktif == "duraklat":
			ana.duraklat_degistir()

# --- Gösterme ---

func goster(ad):
	for k in ekranlar.keys():
		ekranlar[k].visible = false
	aktif = ad
	if not ekranlar.has(ad):
		return
	ekranlar[ad].visible = true
	if ad == "menu":
		_menu_dizilim()
	elif ad == "karakter":
		_karakter_sec(secili_karakter)
	elif ad == "silah":
		_silah_ekrani_hazirla()
	elif ad == "ayarlar":
		_ayar_guncelle()
	elif ad == "istatistik":
		_istatistik_doldur()
	elif ad == "duraklat":
		onay_kutusu.visible = false

func gizle():
	for k in ekranlar.keys():
		ekranlar[k].visible = false
	aktif = ""

# --- Yardımcılar ---

func _kok(ad):
	var c = Control.new()
	c.size = Vector2(W, H)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.visible = false
	add_child(c)
	# Uzun ekranlarda kenarlar boş kalmasın diye geniş bir zemin
	var dg = Gradient.new()
	dg.offsets = PackedFloat32Array([0.0, 1500.0 / (H + 3000.0), (1500.0 + H) / (H + 3000.0), 1.0])
	dg.colors = PackedColorArray([Color(0.20, 0.15, 0.34), Color(0.20, 0.15, 0.34), Color(0.06, 0.05, 0.11), Color(0.06, 0.05, 0.11)])
	var dgt = GradientTexture2D.new()
	dgt.gradient = dg
	dgt.fill_from = Vector2(0.5, 0.0)
	dgt.fill_to = Vector2(0.5, 1.0)
	dgt.width = 16
	dgt.height = 128
	var dis = TextureRect.new()
	dis.texture = dgt
	dis.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dis.stretch_mode = TextureRect.STRETCH_SCALE
	dis.position = Vector2(-1500, -1500)
	dis.size = Vector2(W + 3000, H + 3000)
	dis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(dis)
	ekranlar[ad] = c
	return c

func _arkaplan(k):
	var g = Gradient.new()
	g.set_color(0, Color(0.20, 0.15, 0.34))
	g.set_color(1, Color(0.06, 0.05, 0.11))
	var gt = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 64
	gt.height = 64
	var doku_kutu = TextureRect.new()
	doku_kutu.texture = gt
	doku_kutu.size = Vector2(W, H)
	doku_kutu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doku_kutu.stretch_mode = TextureRect.STRETCH_SCALE
	doku_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(doku_kutu)

func _stil(renk, yaricap = 20, kenar = Color(0, 0, 0, 0), kenar_kalinlik = 0, alt = 0):
	var s = StyleBoxFlat.new()
	s.bg_color = renk
	s.set_corner_radius_all(yaricap)
	if kenar_kalinlik > 0:
		s.set_border_width_all(kenar_kalinlik)
		s.border_color = kenar
	elif alt > 0:
		s.border_width_bottom = alt
		s.border_color = renk.darkened(0.4)
	return s

func _buton(metin, renk, w, h, font = 30):
	var b = Button.new()
	b.text = metin
	b.size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", font)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	b.add_theme_color_override("font_focus_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.4))
	b.add_theme_color_override("font_outline_color", KOYU)
	b.add_theme_constant_override("outline_size", 8)
	b.add_theme_stylebox_override("normal", _stil(renk, 22, Color(0, 0, 0, 0), 0, 7))
	b.add_theme_stylebox_override("hover", _stil(renk.lightened(0.08), 22, Color(0, 0, 0, 0), 0, 7))
	b.add_theme_stylebox_override("pressed", _stil(renk.darkened(0.1), 22, Color(0, 0, 0, 0), 0, 2))
	b.add_theme_stylebox_override("disabled", _stil(renk.darkened(0.55), 22, Color(0, 0, 0, 0), 0, 7))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func _yazi(ebeveyn, metin, x, y, w, boyut, renk = Color(1, 1, 1), hiza = HORIZONTAL_ALIGNMENT_CENTER, cizgi = 6):
	var l = Label.new()
	l.text = metin
	l.position = Vector2(x, y)
	l.size = Vector2(w, boyut + 14)
	l.horizontal_alignment = hiza
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", renk)
	if cizgi > 0:
		l.add_theme_color_override("font_outline_color", KOYU)
		l.add_theme_constant_override("outline_size", cizgi)
	ebeveyn.add_child(l)
	return l

func _daire(yaricap, renk):
	var p = Polygon2D.new()
	var nk = PackedVector2Array()
	for i in range(40):
		var a = TAU * float(i) / 40.0
		nk.append(Vector2(cos(a), sin(a)) * yaricap)
	p.polygon = nk
	p.color = renk
	return p

func _yildiz(yaricap, renk):
	var p = Polygon2D.new()
	var nk = PackedVector2Array()
	for i in range(10):
		var a = -PI / 2.0 + TAU * float(i) / 10.0
		var r = yaricap
		if i % 2 == 1:
			r = yaricap * 0.45
		nk.append(Vector2(cos(a), sin(a)) * r)
	p.polygon = nk
	p.color = renk
	return p

func _sprite(id, olcek, canli = true):
	var c = CIZIM.new()
	c.id = id
	c.scale = Vector2(olcek, olcek)
	if canli:
		c.aralik = 0.03
	else:
		c.aralik = 100.0
	return c

func _silah_ikonu(id, olcek, canli = false):
	var c = CIZIM.new()
	c.id = "silah_ikon"
	c.silah_id = id
	c.scale = Vector2(olcek, olcek)
	if canli:
		c.aralik = 0.05
	else:
		c.aralik = 100.0
	return c

func _anim(n, olcek, yuk, faz = 0.0, yon = 0.0, hiz = 3.0):
	animli = animli.filter(func(a): return is_instance_valid(a["n"]))
	animli.append({"n": n, "y0": n.position.y, "olcek": olcek, "yuk": yuk, "faz": faz, "yon": yon, "hiz": hiz})

func _panel(ebeveyn, x, y, w, h):
	var p = Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.add_theme_stylebox_override("panel", _stil(PANEL, 26, Color(0.30, 0.26, 0.46), 3))
	ebeveyn.add_child(p)
	return p

func _ust_serit(k, baslik, geri_ekran, rastgele = null):
	var g = _buton("X", GRI, 76, 76, 34)
	g.position = Vector2(22, 24)
	g.pressed.connect(goster.bind(geri_ekran))
	k.add_child(g)
	_yazi(k, baslik, 104, 38, 366, 36, SARI, HORIZONTAL_ALIGNMENT_CENTER, 10)
	if rastgele != null:
		var r = _buton("Rastgele", MOR, 150, 66, 24)
		r.position = Vector2(478, 28)
		r.pressed.connect(rastgele)
		k.add_child(r)

# --- Ana menü ---

func _menu_kur():
	var k = _kok("menu")
	_arkaplan(k)
	var manzara = ManzaraCizim.new()
	k.add_child(manzara)

	# Üst şerit: ilerleme özeti
	var ust = Panel.new()
	ust.position = Vector2(0, 0)
	ust.size = Vector2(W, 62)
	ust.add_theme_stylebox_override("panel", _stil(Color(0.06, 0.05, 0.11, 0.92), 0, Color(0.30, 0.26, 0.46), 0, 4))
	k.add_child(ust)
	var zafer = _hap(ust, 14, 10, 190, 42)
	_yazi(zafer, "ZAFER  %d" % int(ana.ilerleme.get("kazan", 0)), 0, 6, 190, 22, SARI, HORIZONTAL_ALIGNMENT_CENTER, 4)
	var en_iyi = _hap(ust, 214, 10, 220, 42)
	_yazi(en_iyi, "EN İYİ DALGA  %d" % int(ana.ilerleme.get("max_dalga", 0)), 0, 6, 220, 22, Color(0.80, 0.92, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 4)
	var rekor = _hap(ust, 444, 10, 190, 42)
	_yazi(rekor, "SONSUZ  %d" % int(ana.ilerleme.get("sonsuz_rekor", 0)), 0, 6, 190, 22, Color(1.0, 0.62, 0.50), HORIZONTAL_ALIGNMENT_CENTER, 4)

	_yazi(k, "NEVERFALLEN", 0, 74, W, 72, SARI, HORIZONTAL_ALIGNMENT_CENTER, 16)
	_yazi(k, "Zombi kuşatmasından sağ çık", 0, 164, W, 20, Color(0.82, 0.76, 0.96), HORIZONTAL_ALIGNMENT_CENTER, 4)

	# Kahraman vitrini: oklarla karakter gez
	var parilti = _daire(165.0, Color(0.42, 0.33, 0.70, 0.30))
	parilti.position = Vector2(324, 372)
	k.add_child(parilti)
	kahraman_tutucu = Node2D.new()
	k.add_child(kahraman_tutucu)
	var sol = _buton("◀", GRI, 72, 96, 36)
	sol.position = Vector2(24, 328)
	sol.pressed.connect(_kar_gez.bind(-1))
	k.add_child(sol)
	var sag = _buton("▶", GRI, 72, 96, 36)
	sag.position = Vector2(552, 328)
	sag.pressed.connect(_kar_gez.bind(1))
	k.add_child(sag)
	var ad_hap = _hap(k, 164, 482, 320, 46)
	vitrin_ad = _yazi(ad_hap, "", 0, 7, 320, 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 6)
	var istat_hap = _hap(k, 114, 536, 420, 40)
	vitrin_istat = _yazi(istat_hap, "", 0, 7, 420, 20, Color(0.85, 0.82, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 4)
	_kahraman_guncelle()

	# Düğmeler
	var liste = [
		["devam", "DEVAM ET", TURUNCU, 592, 60, 30],
		["oyna", "", YESIL, 440, 104, 30],
		["karakter", "KARAKTER SEÇ", MOR, 296, 70, 25],
		["sonsuz", "SONSUZ MOD", KIRMIZI, 296, 70, 25],
		["nasil", "NASIL OYNANIR", MAVI, 296, 70, 25],
		["ayar", "AYARLAR", GRI, 296, 70, 25],
		["cikis", "ÇIKIŞ", KIRMIZI, 200, 52, 24],
	]
	for e in liste:
		var b = _buton(e[1], e[2], e[3], e[4], e[5])
		b.position = Vector2(24, 700)
		k.add_child(b)
		menu_butonlari[e[0]] = b
	var ob = menu_butonlari["oyna"]
	_yazi(ob, "OYNA", 0, 8, 592, 50, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 10)
	oyna_alt_yazi = _yazi(ob, "", 0, 66, 592, 20, Color(0.92, 1.0, 0.80), HORIZONTAL_ALIGNMENT_CENTER, 4)
	menu_butonlari["devam"].pressed.connect(func(): ana.kayit_yukle())
	menu_butonlari["oyna"].pressed.connect(_oyna_tikla)
	menu_butonlari["sonsuz"].pressed.connect(_sonsuz_tikla)
	menu_butonlari["karakter"].pressed.connect(_karakter_ekrani_ac)
	menu_butonlari["ayar"].pressed.connect(_ayar_ac_menu)
	menu_butonlari["nasil"].pressed.connect(func(): goster("nasil"))
	menu_butonlari["cikis"].pressed.connect(func(): get_tree().quit())

	# Zorluk seçici: ◀ Normal ▶
	zorluk_sol = _buton("◀", GRI, 64, 52, 26)
	zorluk_sol.position = Vector2(24, 604)
	k.add_child(zorluk_sol)
	zorluk_sol.pressed.connect(func(): _zorluk_degistir(-1))
	zorluk_sag = _buton("▶", GRI, 64, 52, 26)
	zorluk_sag.position = Vector2(560, 604)
	k.add_child(zorluk_sag)
	zorluk_sag.pressed.connect(func(): _zorluk_degistir(1))
	zorluk_yazi = _yazi(k, "", 96, 614, 456, 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 6)
	_zorluk_goster()

	_yazi(k, "Prototip sürümü", 0, 1118, W, 18, Color(0.6, 0.57, 0.72), HORIZONTAL_ALIGNMENT_CENTER, 0)

# Yuvarlak köşeli koyu hap şeklinde panel
func _hap(ebeveyn, x, y, w, h):
	var p = Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.add_theme_stylebox_override("panel", _stil(Color(0.12, 0.10, 0.20, 0.92), 18, Color(0.30, 0.26, 0.46), 3))
	ebeveyn.add_child(p)
	return p

func _kar_gez(yon):
	secili_karakter = posmod(secili_karakter + yon, KARAKTERLER.size())
	_kahraman_guncelle()

func _kahraman_guncelle():
	if kahraman_tutucu == null:
		return
	for c in kahraman_tutucu.get_children():
		c.queue_free()
	var d = KARAKTERLER[secili_karakter]
	var acik = ana.kilit_acik("karakter", d["id"])
	var s = _sprite(d["id"], 2.7)
	s.position = Vector2(324, 372)
	if not acik:
		s.modulate = Color(0.08, 0.06, 0.14, 0.95)
	kahraman_tutucu.add_child(s)
	_anim(s, 2.7, 22.0, 0.0, 0.0, 3.0)
	if acik:
		vitrin_ad.text = d["ad"]
		var silah_adi = ana.get_node("Oyuncu").SILAHLAR[d["silah"]]["ad"]
		vitrin_istat.text = "Can %d   Hız %d   Silah: %s" % [d["can"], d["hiz"], silah_adi]
	else:
		vitrin_ad.text = "Kilitli"
		vitrin_istat.text = ana.kilit_sarti_metni("karakter", d["id"])

func _oyna_tikla():
	ana.mod_sec(false)
	_vitrinden_basla()

func _sonsuz_tikla():
	ana.mod_sec(true)
	_vitrinden_basla()

# Vitrindeki karakter açıksa doğrudan silah seçimine, kilitliyse karakter ekranına gider
func _vitrinden_basla():
	if ana.kilit_acik("karakter", KARAKTERLER[secili_karakter]["id"]):
		goster("silah")
	else:
		goster("karakter")

func _karakter_ekrani_ac():
	ana.mod_sec(false)
	goster("karakter")

func _zorluk_degistir(yon):
	ana.zorluk = clampi(ana.zorluk + yon, 1, 5)
	ana.ayarlari_kaydet()
	_zorluk_goster()

func _zorluk_goster():
	if zorluk_yazi == null:
		return
	var z = ana.ZORLUK[ana.zorluk]
	zorluk_yazi.text = "ZORLUK %d  •  %s" % [ana.zorluk, z["ad"]]
	zorluk_yazi.add_theme_color_override("font_color", z["renk"].lightened(0.35))
	zorluk_sol.disabled = ana.zorluk <= 1
	zorluk_sag.disabled = ana.zorluk >= 5
	if oyna_alt_yazi != null:
		oyna_alt_yazi.text = "Dalga 1  •  Zorluk %d  %s" % [ana.zorluk, z["ad"]]

func _ayar_ac_menu():
	ayar_donus = "menu"
	goster("ayarlar")

func _ayar_ac_duraklat():
	ayar_donus = "duraklat"
	goster("ayarlar")

func _menu_dizilim():
	_zorluk_goster()
	_kahraman_guncelle()
	var y = 676.0
	var dev = menu_butonlari["devam"]
	dev.visible = ana.kayit_var()
	if dev.visible:
		dev.position = Vector2(28, y)
		y += 72.0
	menu_butonlari["oyna"].position = Vector2(28, y)
	y += 118.0
	menu_butonlari["karakter"].position = Vector2(28, y)
	menu_butonlari["sonsuz"].position = Vector2(324, y)
	y += 82.0
	menu_butonlari["nasil"].position = Vector2(28, y)
	menu_butonlari["ayar"].position = Vector2(324, y)
	y += 82.0
	var cik = menu_butonlari["cikis"]
	cik.visible = not OS.has_feature("web")
	cik.position = Vector2(224, y)

# --- Karakter seçimi ---

func _karakter_kur():
	var k = _kok("karakter")
	_arkaplan(k)
	_ust_serit(k, "KAHRAMANINI SEÇ", "menu", _karakter_rastgele)
	var toplam = KARAKTERLER.size() + KILITLI_KARAKTER_SAYISI
	for i in range(toplam):
		var x = 24.0 + float(i % 6) * 104.0
		var y = 116.0 + floorf(float(i) / 6.0) * 106.0
		var b = Button.new()
		b.position = Vector2(x, y)
		b.size = Vector2(96, 100)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		k.add_child(b)
		if i < KARAKTERLER.size():
			var s = _sprite(KARAKTERLER[i]["id"], 0.55, false)
			s.position = Vector2(48, 44)
			b.add_child(s)
			kar_sprite_listesi.append(s)
			var ad_boyut = 18
			if KARAKTERLER[i]["ad"].length() > 7:
				ad_boyut = 15
			var ad_yazi = _yazi(b, KARAKTERLER[i]["ad"], 0, 76, 96, ad_boyut, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 5)
			kar_ad_listesi.append(ad_yazi)
			b.pressed.connect(_karakter_sec.bind(i))
			kar_hucreleri.append(b)
		else:
			b.disabled = true
			var st = _stil(Color(0.13, 0.11, 0.21), 18)
			b.add_theme_stylebox_override("normal", st)
			b.add_theme_stylebox_override("disabled", st)
			_yazi(b, "?", 0, 8, 96, 54, Color(0.40, 0.37, 0.52), HORIZONTAL_ALIGNMENT_CENTER, 0)
			_yazi(b, "Yakında", 0, 74, 96, 16, Color(0.50, 0.47, 0.62), HORIZONTAL_ALIGNMENT_CENTER, 0)

	var p = _panel(k, 24, 436, 600, 690)
	var rozet = _daire(100.0, Color(0.09, 0.07, 0.17))
	rozet.position = Vector2(125, 135)
	p.add_child(rozet)
	kd_tutucu = Node2D.new()
	kd_tutucu.position = Vector2(125, 140)
	p.add_child(kd_tutucu)
	kd_ad = _yazi(p, "", 250, 34, 330, 48, SARI, HORIZONTAL_ALIGNMENT_LEFT, 10)
	_yazi(p, "Önerilen silah", 250, 100, 330, 18, Color(0.72, 0.68, 0.90), HORIZONTAL_ALIGNMENT_LEFT, 0)
	kd_silah_ikon_tutucu = Node2D.new()
	kd_silah_ikon_tutucu.position = Vector2(284, 160)
	p.add_child(kd_silah_ikon_tutucu)
	kd_silah_yazi = _yazi(p, "", 330, 138, 250, 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 5)
	kd_istat = RichTextLabel.new()
	kd_istat.bbcode_enabled = true
	kd_istat.fit_content = false
	kd_istat.scroll_active = false
	kd_istat.position = Vector2(30, 258)
	kd_istat.size = Vector2(540, 330)
	kd_istat.add_theme_font_size_override("normal_font_size", 24)
	p.add_child(kd_istat)
	var geri = _buton("Geri", GRI, 170, 78, 28)
	geri.position = Vector2(30, 598)
	geri.pressed.connect(func(): goster("menu"))
	p.add_child(geri)
	var ileri = _buton("SİLAH SEÇ", YESIL, 356, 78, 32)
	ileri.position = Vector2(214, 598)
	ileri.pressed.connect(func(): goster("silah"))
	p.add_child(ileri)
	kd_ileri = ileri

func _karakter_rastgele():
	var acik = []
	for j in range(KARAKTERLER.size()):
		if ana.kilit_acik("karakter", KARAKTERLER[j]["id"]):
			acik.append(j)
	if acik.is_empty():
		return
	_karakter_sec(acik[randi() % acik.size()])

func _karakter_sec(i):
	secili_karakter = i
	for j in range(kar_hucreleri.size()):
		var b = kar_hucreleri[j]
		var st
		if j == i:
			st = _stil(KART_SECILI, 18, SARI, 5)
		else:
			st = _stil(KART, 18, Color(0, 0, 0, 0), 0, 6)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
		var j_acik = ana.kilit_acik("karakter", KARAKTERLER[j]["id"])
		if j_acik:
			kar_sprite_listesi[j].modulate = Color(1, 1, 1, 1)
			kar_ad_listesi[j].text = KARAKTERLER[j]["ad"]
		else:
			kar_sprite_listesi[j].modulate = Color(0.05, 0.04, 0.09, 0.9)
			kar_ad_listesi[j].text = "Kilitli"
	var d = KARAKTERLER[i]
	var secili_acik = ana.kilit_acik("karakter", d["id"])
	kd_ileri.disabled = not secili_acik
	for c in kd_tutucu.get_children():
		c.queue_free()
	var s = _sprite(d["id"], 1.7)
	if not secili_acik:
		s.modulate = Color(0.08, 0.06, 0.14, 0.95)
	kd_tutucu.add_child(s)
	_anim(s, 1.7, 14.0, 0.0, 0.0, 3.0)
	kd_ad.text = d["ad"]
	for c in kd_silah_ikon_tutucu.get_children():
		c.queue_free()
	kd_silah_ikon_tutucu.add_child(_silah_ikonu(d["silah"], 1.0))
	kd_silah_yazi.text = ana.get_node("Oyuncu").SILAHLAR[d["silah"]]["ad"]
	var t = ""
	if not secili_acik:
		t += "[color=#ff7a7a]KİLİTLİ: %s[/color]\n\n" % ana.kilit_sarti_metni("karakter", d["id"])
	t += "Can [color=#ffffff]%d[/color]    Hız [color=#ffffff]%d[/color]\n" % [d["can"], d["hiz"]]
	for a in d["artilar"]:
		t += "[color=#8fe35a]+ %s[/color]\n" % a
	for e in d["eksiler"]:
		t += "[color=#ff7a7a]- %s[/color]\n" % e
	t += "\n[color=#b9b0dc]%s[/color]" % d["aciklama"]
	kd_istat.text = t

# --- Silah seçimi ---

func _silah_durumu(id):
	if not BASLANGIC_SILAHLARI.has(id) and not ana.kilit_acik("silah", id):
		return "kilit"
	return "acik"

func _silah_kur():
	var k = _kok("silah")
	_arkaplan(k)
	_ust_serit(k, "SİLAHINI SEÇ", "karakter", _silah_rastgele)
	for i in range(SILAH_SIRASI.size()):
		var id = SILAH_SIRASI[i]
		var b = Button.new()
		b.position = Vector2(24.0 + float(i % 6) * 104.0, 116.0 + floorf(float(i) / 6.0) * 106.0)
		b.size = Vector2(96, 100)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		k.add_child(b)
		var ikon = _silah_ikonu(id, 0.85)
		ikon.position = Vector2(48, 40)
		b.add_child(ikon)
		var ad = _yazi(b, SILAH_KISA[id], 0, 74, 96, 16, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 5)
		var rozet = _daire(13.0, Color(0.30, 0.70, 0.30))
		rozet.position = Vector2(18, 18)
		var yildiz = _yildiz(9.0, Color(1.0, 0.92, 0.35))
		yildiz.position = Vector2(18, 18)
		b.add_child(rozet)
		b.add_child(yildiz)
		b.pressed.connect(_silah_sec.bind(id))
		silah_hucreleri[id] = {"b": b, "ikon": ikon, "ad": ad, "rozet": rozet, "yildiz": yildiz}

	var p = _panel(k, 24, 436, 600, 690)
	var rozet2 = _daire(100.0, Color(0.09, 0.07, 0.17))
	rozet2.position = Vector2(125, 135)
	p.add_child(rozet2)
	sd_tutucu = Node2D.new()
	sd_tutucu.position = Vector2(125, 135)
	p.add_child(sd_tutucu)
	sd_ad = _yazi(p, "", 250, 34, 330, 48, SARI, HORIZONTAL_ALIGNMENT_LEFT, 10)
	sd_tur = _yazi(p, "", 250, 104, 330, 24, Color(0.72, 0.68, 0.90), HORIZONTAL_ALIGNMENT_LEFT, 0)
	sd_istat = RichTextLabel.new()
	sd_istat.bbcode_enabled = true
	sd_istat.scroll_active = false
	sd_istat.position = Vector2(30, 258)
	sd_istat.size = Vector2(540, 250)
	sd_istat.add_theme_font_size_override("normal_font_size", 24)
	p.add_child(sd_istat)
	sd_uyari = _yazi(p, "", 30, 530, 540, 22, Color(1.0, 0.48, 0.48), HORIZONTAL_ALIGNMENT_CENTER, 0)
	var geri = _buton("Geri", GRI, 170, 78, 28)
	geri.position = Vector2(30, 598)
	geri.pressed.connect(func(): goster("karakter"))
	p.add_child(geri)
	sd_basla = _buton("HADİ!", YESIL, 356, 78, 36)
	sd_basla.position = Vector2(214, 598)
	sd_basla.pressed.connect(_oyunu_baslat)
	p.add_child(sd_basla)

func _silah_ekrani_hazirla():
	var kar = KARAKTERLER[secili_karakter]
	secili_silah = kar["silah"]
	for id in SILAH_SIRASI:
		var h = silah_hucreleri[id]
		var durum = _silah_durumu(id)
		h["ikon"].modulate = Color(1, 1, 1, 1)
		if durum != "acik":
			h["ikon"].modulate = Color(1, 1, 1, 0.3)
		if durum == "kilit":
			h["ad"].text = "Kilitli"
		elif durum == "yasak":
			h["ad"].text = "Yasak"
		else:
			h["ad"].text = SILAH_KISA[id]
		var oneri = (id == kar["silah"])
		h["rozet"].visible = oneri
		h["yildiz"].visible = oneri
	_silah_sec(secili_silah)

func _silah_sec(id):
	secili_silah = id
	for sid in SILAH_SIRASI:
		var b = silah_hucreleri[sid]["b"]
		var st
		if sid == id:
			st = _stil(KART_SECILI, 18, SARI, 5)
		elif _silah_durumu(sid) != "acik":
			st = _stil(Color(0.14, 0.12, 0.22), 18)
		else:
			st = _stil(KART, 18, Color(0, 0, 0, 0), 0, 6)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
	var o = ana.get_node("Oyuncu")
	var s = o.SILAHLAR[id]
	for c in sd_tutucu.get_children():
		c.queue_free()
	var ikon = _silah_ikonu(id, 2.6)
	sd_tutucu.add_child(ikon)
	sd_ad.text = s["ad"]
	if s["tur"] == "yakin":
		sd_tur.text = "Yakın dövüş"
	else:
		sd_tur.text = "Ateşli silah"
	var m = s["menzil"]
	var menzil_adi = "Kısa"
	if m >= 300.0:
		menzil_adi = "Uzun"
	elif m >= 100.0:
		menzil_adi = "Orta"
	var hasar = "%.1f" % s["hasar_sv"][0]
	hasar = hasar.trim_suffix(".0")
	if s.get("mermi_sayisi", 1) > 1:
		hasar += " x%d" % s["mermi_sayisi"]
	var t = "Hasar [color=#ffffff]%s[/color]    Atış hızı [color=#ffffff]%.1f /sn[/color]\n" % [hasar, float(s["hiz_sv"][0])]
	t += "Menzil [color=#ffffff]%s[/color]    Sınıf [color=#ffffff]%s[/color]\n" % [menzil_adi, SINIF_ADLARI[o.silah_sinifi(id)]]
	if s.get("alev", false):
		t += "[color=#8fe35a]+ Zombiler yanar[/color]\n"
	elif s.get("alan", 0.0) > 0.0:
		t += "[color=#8fe35a]+ Alan hasarı[/color]\n"
	if s.get("delici", 0) > 0:
		t += "[color=#8fe35a]+ Zombileri delip geçer[/color]\n"
	t += "\n[color=#b9b0dc]%s[/color]" % SILAH_ACIKLAMA[id]
	sd_istat.text = t
	var durum = _silah_durumu(id)
	sd_uyari.text = ""
	sd_basla.disabled = false
	if durum == "kilit":
		sd_uyari.text = "Kilitli: " + ana.kilit_sarti_metni("silah", id)
		sd_basla.disabled = true
	elif durum == "yasak":
		sd_uyari.text = "Boksör sadece yakın dövüş silahı kullanır"
		sd_basla.disabled = true

func _silah_rastgele():
	var acik = []
	for id in SILAH_SIRASI:
		if _silah_durumu(id) == "acik":
			acik.append(id)
	_silah_sec(acik[randi() % acik.size()])

func _oyunu_baslat():
	if _silah_durumu(secili_silah) != "acik":
		return
	ana.oyunu_baslat(KARAKTERLER[secili_karakter]["id"], secili_silah)

# --- Ayarlar ---

func _ayar_kur():
	var k = _kok("ayarlar")
	_arkaplan(k)
	_yazi(k, "AYARLAR", 0, 60, W, 54, SARI, HORIZONTAL_ALIGNMENT_CENTER, 12)
	var p = _panel(k, 24, 160, 600, 480)
	var y = 40.0
	for e in AYAR_SATIRLARI:
		_yazi(p, e[1], 30, y + 14, 330, 32, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 6)
		var b = _buton("", YESIL, 200, 70, 28)
		b.position = Vector2(370, y)
		b.pressed.connect(_ayar_tikla.bind(e[0]))
		p.add_child(b)
		ayar_butonlari[e[0]] = b
		y += 108.0
	var geri = _buton("Geri", GRI, 260, 80, 32)
	geri.position = Vector2(194, 700)
	geri.pressed.connect(func(): goster(ayar_donus))
	k.add_child(geri)

func _ayar_tikla(ad):
	ana.ayar_degistir(ad)
	_ayar_guncelle()

func _ayar_guncelle():
	for e in AYAR_SATIRLARI:
		var b = ayar_butonlari[e[0]]
		var acik = ana.ayar_deger(e[0])
		var renk = YESIL
		b.text = "Açık"
		if not acik:
			renk = KIRMIZI
			b.text = "Kapalı"
		b.add_theme_stylebox_override("normal", _stil(renk, 22, Color(0, 0, 0, 0), 0, 7))
		b.add_theme_stylebox_override("hover", _stil(renk.lightened(0.08), 22, Color(0, 0, 0, 0), 0, 7))
		b.add_theme_stylebox_override("pressed", _stil(renk.darkened(0.1), 22, Color(0, 0, 0, 0), 0, 2))

# --- Nasıl oynanır ---

func _nasil_kur():
	var k = _kok("nasil")
	_arkaplan(k)
	_yazi(k, "NASIL OYNANIR", 0, 60, W, 54, SARI, HORIZONTAL_ALIGNMENT_CENTER, 12)
	var p = _panel(k, 24, 150, 600, 760)
	var l = Label.new()
	l.position = Vector2(30, 28)
	l.size = Vector2(540, 700)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 23)
	l.text = "Parmağını ekranda herhangi bir yere koy ve sürükle: karakterin o yöne yürür.\n\nSilahların en yakın zombiye otomatik ateş eder, sen sadece hareket et.\n\nZombilerden düşen mavi XP toplarını topla. Seviye atlayınca vücudunu geliştirirsin.\n\nHer dalga bitince malzemelerinle marketten silah ve eşya alabilirsin.\n\nAynı silahı tekrar alırsan seviyesi artar. Normalde 2 silah taşırsın; Protez Kol eşyası bir yuva daha açar.\n\nAynı sınıftan (ateşli, yakın dövüş) her ek silah, o sınıfın hasarını %12 artırır.\n\nDalgalar uzadıkça zombiler güçlenir, yeni türler gelir. 20. dalgada dev zombi seni bekliyor!\n\nİpucu: Hep hareket et, köşeye sıkışma."
	p.add_child(l)
	var geri = _buton("Geri", GRI, 260, 80, 32)
	geri.position = Vector2(194, 960)
	geri.pressed.connect(func(): goster("menu"))
	k.add_child(geri)

# --- Duraklatma menüsü ---

func _duraklat_kur():
	var k = _kok("duraklat")
	var karart = ColorRect.new()
	karart.color = Color(0.03, 0.02, 0.07, 0.82)
	karart.size = Vector2(W, H)
	karart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(karart)
	_yazi(k, "DURAKLATILDI", 0, 120, W, 60, SARI, HORIZONTAL_ALIGNMENT_CENTER, 12)
	var liste = [
		["DEVAM ET", YESIL, func(): ana.duraklat_degistir()],
		["İSTATİSTİKLER", MAVI, func(): ana.bilgi_ac("istat")],
		["AYARLAR", MOR, _ayar_ac_duraklat],
		["KAYDET VE ÇIK", TURUNCU, func(): ana.kaydet_ve_cik()],
		["ANA MENÜYE DÖN", KIRMIZI, func(): onay_kutusu.visible = true],
	]
	var y = 260.0
	for e in liste:
		var b = _buton(e[0], e[1], 440, 84, 32)
		b.position = Vector2(104, y)
		b.pressed.connect(e[2])
		k.add_child(b)
		y += 104.0
	_yazi(k, "İlerleme her dalganın başında otomatik kaydedilir", 0, 800, W, 18, Color(0.7, 0.66, 0.85), HORIZONTAL_ALIGNMENT_CENTER, 0)

	onay_kutusu = Control.new()
	onay_kutusu.size = Vector2(W, H)
	onay_kutusu.visible = false
	k.add_child(onay_kutusu)
	var perde = ColorRect.new()
	perde.color = Color(0, 0, 0, 0.6)
	perde.size = Vector2(W, H)
	onay_kutusu.add_child(perde)
	var op = _panel(onay_kutusu, 54, 420, 540, 290)
	var ol = Label.new()
	ol.text = "Ana menüye dönmek istiyor musun?\nBu dalgaya baştan devam edersin."
	ol.position = Vector2(20, 36)
	ol.size = Vector2(500, 100)
	ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ol.add_theme_font_size_override("font_size", 25)
	op.add_child(ol)
	var evet = _buton("EVET", KIRMIZI, 220, 80, 30)
	evet.position = Vector2(30, 170)
	evet.pressed.connect(func(): ana.ana_menuye_don())
	op.add_child(evet)
	var hayir = _buton("HAYIR", YESIL, 220, 80, 30)
	hayir.position = Vector2(290, 170)
	hayir.pressed.connect(func(): onay_kutusu.visible = false)
	op.add_child(hayir)

# --- İstatistikler ---

func _istatistik_kur():
	var k = _kok("istatistik")
	_arkaplan(k)
	_yazi(k, "İSTATİSTİKLER", 0, 40, W, 50, SARI, HORIZONTAL_ALIGNMENT_CENTER, 12)
	_panel(k, 20, 108, 608, 940)
	ist_icerik = Control.new()
	ist_icerik.position = Vector2(20, 108)
	k.add_child(ist_icerik)
	var geri = _buton("Geri", GRI, 260, 76, 32)
	geri.position = Vector2(194, 1064)
	geri.pressed.connect(func(): goster("duraklat"))
	k.add_child(geri)

func _istatistik_doldur():
	for c in ist_icerik.get_children():
		c.queue_free()
	var o = ana.get_node("Oyuncu")
	var rozet = _daire(48.0, Color(0.09, 0.07, 0.17))
	rozet.position = Vector2(80, 70)
	ist_icerik.add_child(rozet)
	var s = _sprite(ana.karakter_id, 0.8)
	s.position = Vector2(80, 76)
	ist_icerik.add_child(s)
	var ad = ana.karakter_adi
	_yazi(ist_icerik, ad, 150, 26, 440, 38, SARI, HORIZONTAL_ALIGNMENT_LEFT, 8)
	var dalga_metni = "Dalga %d / %d" % [ana.dalga, ana.TOPLAM_DALGA]
	if ana.sonsuz:
		dalga_metni = "Sonsuz: Dalga %d" % ana.dalga
	_yazi(ist_icerik, "Seviye %d  •  %s  •  Zorluk %d" % [ana.seviye, dalga_metni, ana.zorluk], 150, 74, 460, 24, Color(0.85, 0.80, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0)
	var satirlar = [
		["Can", "%d / %d" % [maxi(0, ceili(o.can)), int(o.maks_can)]],
		["Hasar", "%+d%%" % int(round((o.hasar_carpani - 1.0) * 100.0))],
		["Atış hızı", "%+d%%" % int(round((o.atis_carpani - 1.0) * 100.0))],
		["Hareket hızı", "%d" % int(o.hiz)],
		["Zırh", "%%%d" % int(round(o.zirh_orani() * 100.0))],
		["Kritik şansı", "%%%d" % int(round(o.kritik_orani() * 100.0))],
		["Şans", "%d" % int(o.sans)],
		["Can çalma", "%%%d" % int(o.can_calma)],
		["Can yenilenmesi", "%.1f /sn" % o.yenilenme],
		["XP kazancı", "%%%d" % int(round(ana.xp_carpani * 100.0))],
		["Toplama menzili", "%d" % int(o.toplama_menzili)],
	]
	var y = 130.0
	for sat in satirlar:
		_yazi(ist_icerik, sat[0], 30, y, 300, 22, Color(0.82, 0.78, 0.96), HORIZONTAL_ALIGNMENT_LEFT, 0)
		_yazi(ist_icerik, sat[1], 330, y, 250, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_RIGHT, 0)
		y += 33.0
	y += 8.0
	_yazi(ist_icerik, "SİLAHLAR", 30, y, 300, 26, SARI, HORIZONTAL_ALIGNMENT_LEFT, 6)
	y += 42.0
	for i in range(o.silahlar.size()):
		var kart = Panel.new()
		kart.position = Vector2(20, y)
		kart.size = Vector2(568, 108)
		kart.add_theme_stylebox_override("panel", _stil(KART, 18))
		ist_icerik.add_child(kart)
		var d = o.silahlar[i]
		if d == null:
			_yazi(kart, "(boş slot)", 0, 38, 568, 24, Color(0.6, 0.57, 0.72), HORIZONTAL_ALIGNMENT_CENTER, 0)
		else:
			var r2 = _daire(40.0, Color(0.09, 0.07, 0.17))
			r2.position = Vector2(60, 54)
			kart.add_child(r2)
			var ik = _silah_ikonu(d["id"], 1.1)
			ik.position = Vector2(60, 54)
			kart.add_child(ik)
			_yazi(kart, "%s   Sv.%d" % [o.SILAHLAR[d["id"]]["ad"], d["seviye"]], 118, 14, 440, 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 5)
			var bilgi = Label.new()
			bilgi.text = o.silah_bilgi_metni(d["id"], d["seviye"])
			bilgi.position = Vector2(118, 54)
			bilgi.size = Vector2(440, 46)
			bilgi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bilgi.add_theme_font_size_override("font_size", 17)
			bilgi.add_theme_color_override("font_color", Color(0.80, 0.76, 0.95))
			kart.add_child(bilgi)
		y += 118.0
	y += 4.0
	_yazi(ist_icerik, "EŞYALAR", 30, y, 300, 26, SARI, HORIZONTAL_ALIGNMENT_LEFT, 6)
	y += 40.0
	var esya_metni = ""
	for id in ana.ESYALAR.keys():
		var sv = ana.esya_seviyesi(id)
		if sv > 0:
			esya_metni += "%s Sv.%d     " % [ana.ESYALAR[id]["kisa"], sv]
	if esya_metni == "":
		esya_metni = "Henüz eşya yok"
	var el = Label.new()
	el.text = esya_metni
	el.position = Vector2(30, y)
	el.size = Vector2(548, 120)
	el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	el.add_theme_font_size_override("font_size", 20)
	ist_icerik.add_child(el)

# Ana menü manzarası: yıldızlar, ay ve uzaktaki yıkık şehir silueti (ekranın uzun kısımlarını doldurur)
class ManzaraCizim extends Node2D:
	func _draw():
		var rng = RandomNumberGenerator.new()
		rng.seed = 777
		for i in range(140):
			var p = Vector2(rng.randf_range(-400.0, 1050.0), rng.randf_range(-700.0, 520.0))
			draw_circle(p, rng.randf_range(0.8, 2.0), Color(1, 1, 1, rng.randf_range(0.15, 0.55)))
		draw_circle(Vector2(540, 58), 40.0, Color(0.90, 0.86, 0.98, 0.14))
		draw_circle(Vector2(540, 58), 30.0, Color(0.92, 0.89, 0.99, 0.20))
		var yer = 1152.0 + 80.0
		var x = -420.0
		while x < 1070.0:
			var w = rng.randf_range(44.0, 96.0)
			var h = rng.randf_range(80.0, 300.0)
			var ust = yer - h
			var renk = Color(0.11, 0.09, 0.19)
			draw_rect(Rect2(x, ust, w, h + 700.0), renk)
			if rng.randf() < 0.5:
				draw_colored_polygon(PackedVector2Array([Vector2(x, ust), Vector2(x + w * 0.4, ust - 18.0), Vector2(x + w, ust - 4.0), Vector2(x + w, ust)]), renk)
			for sy in range(int(ust) + 14, int(yer), 26):
				for sx in range(int(x) + 8, int(x + w) - 10, 18):
					if rng.randf() < 0.07:
						draw_rect(Rect2(float(sx), float(sy), 6.0, 9.0), Color(1.0, 0.82, 0.35, 0.45))
			x += w + rng.randf_range(-6.0, 12.0)
