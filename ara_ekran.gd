extends Control

# Dalga arası ekranı: seviye atlama (vücut geliştirme), silah değiştirme ve market.
# Ana betik "ana" değişkeniyle bağlanır; her tıklamada ana.ara_modu'na göre yeniden çizilir.

const IKON = preload("res://ikon.gd")
const CIZIM = preload("res://cizim.gd")

const MOR = Color(0.20, 0.20, 0.16)
const MOR_KOYU = Color(0.14, 0.14, 0.11)
const KENAR_PLAKA = Color(0.58, 0.42, 0.27)
const KENAR = Color(0.58, 0.42, 0.27)
const SARI = Color(1.0, 0.82, 0.22)
const YESIL = Color(0.55, 0.80, 0.25)
const TURKUAZ = Color(0.95, 0.55, 0.15)

const VUCUT_TUR = {
	"bacak": "SAVUNMA", "kalp": "SAVUNMA", "goz": "SALDIRI", "kol": "SALDIRI", "parmak": "SALDIRI",
	"mide": "SAVUNMA", "dis": "SAVUNMA", "beyin": "DESTEK", "el": "DESTEK",
}
const TUR_RENK = {
	"SALDIRI": Color(1.0, 0.60, 0.45),
	"SAVUNMA": Color(0.55, 0.78, 1.0),
	"DESTEK": Color(0.60, 0.92, 0.50),
}

var ana
var kap = null
var sekme = 1
var kaydir = Vector2.ZERO
# Tam ekran bilgi: "" (kapalı), "istat", "silah", "esya"
var bilgi = ""

func _init():
	position = Vector2.ZERO
	size = Vector2(648, 1152)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Oyun dünyasındaki nesneler (karga, köpek, toplar) panelin üstüne çıkmasın
	z_index = 300

# --- Küçük yardımcılar ---

func _stil(bg, kenar, kalin, yaricap, alt = 0):
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = kenar
	s.set_border_width_all(kalin)
	if alt > 0:
		s.border_width_bottom = kalin + alt
	s.set_corner_radius_all(mini(yaricap, 9))
	return s

func _yazi(eb, metin, x, y, w, boyut, renk, hiza = HORIZONTAL_ALIGNMENT_LEFT, h = 0.0, kontur = 4):
	var l = Label.new()
	l.text = metin
	l.position = Vector2(x, y)
	if h > 0.0:
		l.size = Vector2(w, h)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.clip_text = true
	else:
		l.size = Vector2(w, boyut * 1.4)
	l.horizontal_alignment = hiza
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", renk)
	if kontur > 0:
		l.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.06))
		l.add_theme_constant_override("outline_size", kontur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb.add_child(l)
	return l

func _panel(eb, x, y, w, h, stil):
	var p = Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.add_theme_stylebox_override("panel", stil)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb.add_child(p)
	return p

func _buton(eb, x, y, w, h, normal, ustte, metin = "", boyut = 24, renk = Color(1, 1, 1)):
	var b = Button.new()
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.text = metin
	b.add_theme_font_size_override("font_size", boyut)
	b.add_theme_color_override("font_color", renk)
	b.add_theme_color_override("font_hover_color", renk)
	b.add_theme_color_override("font_pressed_color", renk)
	b.add_theme_color_override("font_disabled_color", Color(0.68, 0.66, 0.56))
	b.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.06))
	b.add_theme_constant_override("outline_size", 4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", ustte)
	b.add_theme_stylebox_override("pressed", ustte)
	b.add_theme_stylebox_override("disabled", normal)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	eb.add_child(b)
	return b

func _ikon(eb, id, x, y, olcek = 1.0):
	var n = IKON.new()
	n.id = id
	n.position = Vector2(x, y)
	n.scale = Vector2(olcek, olcek)
	n.z_index = 1
	eb.add_child(n)
	return n

func _silah_cizimi(eb, id, x, y, olcek):
	var c = CIZIM.new()
	c.id = "silah_ikon"
	c.silah_id = id
	c.aralik = 100.0
	c.position = Vector2(x, y)
	c.scale = Vector2(olcek, olcek)
	c.z_index = 1
	eb.add_child(c)
	return c

# --- Ana çizim ---

func yenile():
	if kap != null:
		remove_child(kap)
		kap.queue_free()
	kap = Control.new()
	kap.size = size
	kap.position = kaydir
	add_child(kap)
	var bg = ColorRect.new()
	bg.color = Color(0.15, 0.14, 0.12, 0.97)
	bg.position = Vector2(-1500, -1500)
	bg.size = Vector2(3648, 4152)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	kap.add_child(bg)
	if bilgi != "":
		_bilgi_ekrani()
		if ana.secili_envanter != null:
			_envanter_ayrinti()
		return
	var mod = ana.ara_modu
	if mod == "degistir":
		_degistir_yeni()
	elif mod == "vucut":
		_vucut_yeni()
	else:
		_market_yeni()
		if ana.secili_envanter != null:
			_envanter_ayrinti()

func _ust(mod):
	var baslik = "SIĞINAK PAZARI"
	var alt = "Dalga %d temizlendi!" % ana.dalga
	var renk = SARI
	if mod == "vucut":
		baslik = "SEVİYE ATLADIN!"
		alt = "Seviye %d" % ana.seviye
		renk = Color(0.55, 0.80, 1.0)
	elif mod == "degistir":
		baslik = "SİLAH DEĞİŞTİR"
		alt = "Hangi silahın yerine geçsin?"
	var bant = SeritCizim.new()
	bant.w = 3648.0
	bant.h = 10.0
	bant.position = Vector2(-1500, 0)
	kap.add_child(bant)
	_yazi(kap, baslik, 16, 16, 420, 40, renk, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 8)
	_yazi(kap, alt, 18, 78, 400, 22, Color(1.00, 0.96, 0.82), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var hap = _panel(kap, 430, 22, 200, 60, _stil(Color(0.10, 0.09, 0.07), Color(0.10, 0.09, 0.07), 0, 30))
	_ikon(hap, "para", 34, 30, 0.9)
	_yazi(hap, str(ana.malzeme), 66, 8, 128, 36, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)

func _sekmeler():
	var adlar = ["SALDIRI", "SAVUNMA", "DESTEK"]
	for i in range(3):
		var secili = (i == sekme)
		var nrm = _stil(Color(0.20, 0.19, 0.16), TURKUAZ if secili else Color(0.30, 0.29, 0.24), 3, 14)
		var ust = _stil(Color(0.25, 0.24, 0.20), TURKUAZ, 3, 14)
		var rnk = Color(1, 1, 1) if secili else Color(0.71, 0.68, 0.58)
		var b = _buton(kap, 14.0 + 208.0 * i, 112, 200, 40, nrm, ust, adlar[i], 18, rnk)
		b.pressed.connect(sekme_sec.bind(i))

func sekme_sec(i):
	sekme = i
	yenile()

func _stat_listesi(bolum):
	var o = ana.get_node("Oyuncu")
	if bolum == 0:
		return [
			["HASAR", "%+d%%" % int(round((o.hasar_carpani - 1.0) * 100.0))],
			["ATIŞ HIZI", "%+d%%" % int(round((o.atis_carpani - 1.0) * 100.0))],
			["KRİTİK", "%%%d" % int(round(o.kritik_orani() * 100.0))],
			["MENZİL", "%+d" % int(o.menzil_bonusu)],
			["HASAR ALMA", "%%%d" % int(round(o.alinan_hasar_carpani * 100.0))],
			["ŞANS", str(int(o.sans))],
		]
	if bolum == 1:
		return [
			["MAKS. CAN", str(int(o.maks_can))],
			["ZIRH", "%%%d" % int(round(o.zirh_orani() * 100.0))],
			["YENİLEME", "%.1f" % o.yenilenme],
			["CAN ÇALMA", "%%%d" % int(round(o.can_calma))],
			["HIZ", str(int(o.hiz))],
			["KAÇINMA", "%%%d" % int(o.kacinma)],
		]
	return [
		["XP KAZANCI", "%%%d" % int(round(ana.xp_carpani * 100.0))],
		["TOPLAMA", str(int(o.toplama_menzili))],
		["PARÇA", "%+d%%" % int(round((o.parca_carpani() - 1.0) * 100.0))],
		["İNDİRİM", "%%%d" % (o.kart_seviyesi * 5)],
		["MÜHENDİSLİK", str(int(o.muhendislik))],
		["SEVİYE", str(ana.seviye)],
	]

func _istatistikler():
	var adlar = ["SALDIRI", "SAVUNMA", "DESTEK"]
	for i in range(3):
		var liste = _stat_listesi(i)
		var x = 14.0 + 208.0 * float(i)
		var k = _panel(kap, x, 108, 200, 186, _stil(Color(0.15, 0.15, 0.12), Color(0.07, 0.07, 0.05), 3, 9))
		_yazi(k, adlar[i], 0, 5, 200, 15, TUR_RENK[adlar[i]], HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)
		for j in range(liste.size()):
			var y = 30.0 + 25.0 * float(j)
			if j % 2 == 0:
				_panel(k, 6, y - 2.0, 188, 24, _stil(Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 0, 4))
			_yazi(k, liste[j][0], 10, y, 120, 13, Color(0.72, 0.72, 0.64), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 2)
			_yazi(k, liste[j][1], 100, y - 2.0, 90, 17, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 3)

# --- Kart iskeleti ---

func _kart(x, y, w, h, kenar_renk, etiket, etiket_renk, sag = ""):
	var k = _panel(kap, x, y, w, h, _stil(MOR, kenar_renk, 4, 22))
	var sus = KartSusu.new()
	sus.w = w
	sus.h = h
	k.add_child(sus)
	_yazi(k, etiket, 16, 14, w - 100.0, 14, etiket_renk, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
	if sag != "":
		_yazi(k, sag, w - 120.0, 14, 104, 14, Color(1.0, 0.90, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 3)
	var daire = _panel(k, w * 0.5 - 40.0, 34, 80, 80, _stil(Color(0.25, 0.24, 0.20), KENAR, 3, 40))
	daire.name = "daire"
	return k

# Metni verilen genişliğe göre satırlara böler (satır sonları elle konur, taşma olmaz)
func _satirla(metin, genislik, boyut):
	var font = ThemeDB.fallback_font
	var sonuc = []
	for parca in metin.split("\n"):
		var satir = ""
		for kelime in parca.split(" "):
			var deneme = kelime
			if satir != "":
				deneme = satir + " " + kelime
			if satir != "" and font.get_string_size(deneme, HORIZONTAL_ALIGNMENT_LEFT, -1, boyut).x > genislik:
				sonuc.append(satir)
				satir = kelime
			else:
				satir = deneme
		sonuc.append(satir)
	return sonuc

func _kart_metin(k, w, ad, aciklama, aciklama_renk, aciklama_boyut = 15):
	# Ad uzunsa yazı küçülür
	var ab = 24
	var font = ThemeDB.fallback_font
	while ab > 14 and font.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, ab).x > w - 40.0:
		ab -= 1
	_yazi(k, ad, 8, 122, w - 16.0, ab, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 6)
	if aciklama != "":
		var gen = w - 44.0
		var b = aciklama_boyut
		var satirlar = _satirla(aciklama, gen, b)
		while b > 11 and float(satirlar.size()) * float(b + 5) > 82.0:
			b -= 1
			satirlar = _satirla(aciklama, gen, b)
		_yazi(k, "\n".join(satirlar), 22, 152, gen, b, aciklama_renk, HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)

func _yesil_dugme(k, w, h, metin):
	var n = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 14, 6)
	var u = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 14, 6)
	return _buton(k, 14, h - 62.0, w - 28.0, 50, n, u, metin, 28, Color(1, 1, 1))

# =====================================================================
# YENİ DÜZEN: seviye atlama ve market (yatay satır kartlar)
# =====================================================================

func _dalga_metni():
	if ana.dalga > ana.TOPLAM_DALGA:
		return "SONSUZ  %d" % ana.dalga
	return "Dalga %d / %d" % [ana.dalga, ana.TOPLAM_DALGA]

# Üstteki özet şeridi: can, hasar, atış hızı, zırh, hız, şans
func _stat_cubugu(y, h = 92.0):
	var o = ana.get_node("Oyuncu")
	_panel(kap, 14, y, 620, h, _stil(Color(0.09, 0.09, 0.07), Color(0.04, 0.04, 0.03), 3, 14))
	var st = [
		["Can", str(int(o.maks_can))],
		["Hasar", "%+d%%" % int(round((o.hasar_carpani - 1.0) * 100.0))],
		["Atış hızı", "%+d%%" % int(round((o.atis_carpani - 1.0) * 100.0))],
		["Zırh", "%%%d" % int(round(o.zirh_orani() * 100.0))],
		["Hız", str(int(o.hiz))],
		["Şans", str(int(o.sans))],
	]
	var font = ThemeDB.fallback_font
	for i in range(st.size()):
		var x = 30.0 + 200.0 * float(i % 3)
		var yy = y + 14.0 + 36.0 * float(i / 3)
		var ad = st[i][0] + ": "
		_yazi(kap, ad, x, yy, 120, 19, Color(0.92, 0.90, 0.80), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
		var gen = font.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var renk = Color(0.55, 1.0, 0.45)
		if st[i][1].begins_with("-"):
			renk = Color(1.0, 0.45, 0.40)
		_yazi(kap, st[i][1], x + gen, yy, 100, 19, renk, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)

func _alt_serit():
	var y = 1108.0
	_panel(kap, -4, y, 656, 52, _stil(Color(0.07, 0.07, 0.06), Color(0.04, 0.04, 0.03), 2, 0))
	var yuzde = 0
	if ana.xp_gerekli > 0:
		yuzde = int(100.0 * float(ana.xp) / float(ana.xp_gerekli))
	_yazi(kap, _dalga_metni(), 16, y + 12.0, 220, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
	_yazi(kap, "Zorluk: %d" % ana.zorluk, 224, y + 12.0, 200, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
	_yazi(kap, "XP: %%%d" % yuzde, 430, y + 12.0, 200, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 4)

func _aciklama_yaz(k, x, y, w, metin, renk, boyut, azami_h):
	var b = boyut
	var satirlar = _satirla(metin, w, b)
	while b > 11 and float(satirlar.size()) * float(b + 5) > azami_h:
		b -= 1
		satirlar = _satirla(metin, w, b)
	_yazi(k, "\n".join(satirlar), x, y, w, b, renk, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)

func _isim_yaz(k, x, y, w, ad, boyut):
	var b = boyut
	var font = ThemeDB.fallback_font
	while b > 14 and font.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x > w:
		b -= 1
	_yazi(k, ad, x, y, w, b, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)

func _etiket(k, x, y, w, metin, renk):
	var t = _panel(k, x, y, w, 26, _stil(renk.darkened(0.45), renk, 2, 8))
	_yazi(t, metin, 0, 3, w, 16, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)

func _ikon_kutusu(k, x, y, boyut, renk):
	return _panel(k, x, y, boyut, boyut, _stil(Color(0.24, 0.23, 0.19), renk, 3, 9))

# --- Seviye atlama ---

func _vucut_yeni():
	_yazi(kap, _dalga_metni(), 0, 14, 648, 24, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 5)
	_yazi(kap, "SEVİYE ATLADIN!", 0, 44, 648, 54, SARI, HORIZONTAL_ALIGNMENT_CENTER, 0.0, 12)
	_yazi(kap, "Bir geliştirme seç  •  Seviye %d" % ana.seviye, 0, 114, 648, 24, Color(0.85, 0.93, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 5)
	_stat_cubugu(158.0)
	var w = 620.0
	var h = 152.0
	for i in range(ana.gecerli_secimler.size()):
		var sec = ana.gecerli_secimler[i]
		var id = sec["id"]
		var renk = ana.NADIRLIK_RENK[sec["n"]]
		var y = 264.0 + 160.0 * float(i)
		var zemin = Color(0.15, 0.15, 0.12).lerp(renk, 0.20)
		var k = _panel(kap, 14, y, w, h, _stil(zemin, renk, 4, 16))
		_etiket(k, 14, 10, 120, ana.NADIRLIK_AD[sec["n"]].to_upper(), renk)
		var kutu = _ikon_kutusu(k, 16, 44, 92, renk)
		_ikon(kutu, id, 46, 46, 1.15)
		_isim_yaz(k, 126, 42, 340, ana.PARCALAR[id]["ad"], 30)
		var yazi = ana.parca_yazisi(sec)
		if yazi != "":
			_aciklama_yaz(k, 126, 84, 340, yazi, Color(0.60, 0.92, 0.38), 21, 60.0)
		var n = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 14, 6)
		var u = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 14, 6)
		var b = _buton(k, 480, 44, 126, 66, n, u, "SEÇ", 30, Color(1, 1, 1))
		b.pressed.connect(ana.secim_tiklandi.bind(i))
	# Yenile
	var fiyat = ana.vucut_yenileme_fiyati()
	var yn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var yu = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var yb = _buton(kap, 164, 912, 320, 66, yn, yu)
	yb.disabled = ana.malzeme < fiyat
	yb.pressed.connect(ana.vucut_yenile)
	_yazi(yb, "Yenile", 44, 16, 130, 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_ikon(yb, "para", 214, 33, 0.55)
	_yazi(yb, str(fiyat), 240, 16, 70, 28, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_yazi(kap, "Birini seç: bedava!   Kalan hak: %d" % ana.bekleyen_secim, 0, 990, 648, 22, Color(0.72, 0.92, 0.30), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 5)
	# Karakter şeridi
	var kp = _panel(kap, 84, 1042, 480, 76, _stil(Color(0.09, 0.09, 0.07), Color(0.04, 0.04, 0.03), 3, 14))
	var rozet = _panel(kp, 10, 8, 60, 60, _stil(Color(0.24, 0.23, 0.19), KENAR, 2, 9))
	var c = CIZIM.new()
	c.id = ana.karakter_id
	c.aralik = 100.0
	c.position = Vector2(30, 32)
	c.scale = Vector2(0.5, 0.5)
	c.z_index = 1
	rozet.add_child(c)
	_yazi(kp, ana.karakter_adi, 84, 10, 380, 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_yazi(kp, "Devam etmek için birini seç", 84, 42, 380, 18, Color(0.75, 0.73, 0.64), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)

# --- Market ---

func _market_yeni():
	var o = ana.get_node("Oyuncu")
	_yazi(kap, "PAZAR", 16, 4, 200, 42, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 9)
	_yazi(kap, "Dalga %d temizlendi!" % ana.dalga, 170, 22, 260, 20, Color(1.0, 0.96, 0.82), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var hap = _panel(kap, 430, 6, 200, 50, _stil(Color(0.09, 0.09, 0.07), Color(0.04, 0.04, 0.03), 3, 28))
	_ikon(hap, "para", 34, 25, 0.9)
	_yazi(hap, str(ana.malzeme), 66, 8, 128, 32, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)
	# Tam ekran bilgi düğmeleri
	var bn = _stil(Color(0.20, 0.30, 0.42), Color(0.55, 0.78, 1.0), 3, 12)
	var bu = _stil(Color(0.26, 0.38, 0.52), Color(0.55, 0.78, 1.0), 3, 12)
	var b1 = _buton(kap, 14, 62, 305, 40, bn, bu, "İSTATİSTİK", 20, Color(1, 1, 1))
	b1.pressed.connect(ana.bilgi_ac.bind("istat"))
	var b2 = _buton(kap, 329, 62, 305, 40, bn, bu, "ENVANTER", 20, Color(1, 1, 1))
	b2.pressed.connect(ana.bilgi_ac.bind("esya"))
	_stat_cubugu(110.0, 84.0)
	_panel(kap, 14, 200, 620, 98, _stil(Color(0.09, 0.09, 0.07), Color(0.04, 0.04, 0.03), 3, 14))
	_envanter(204.0)
	for i in range(4):
		var id = ana.pazar_teklifleri[i]
		var y = 308.0 + 176.0 * float(i)
		if id == "":
			var bos = _panel(kap, 14, y, 620, 166, _stil(MOR_KOYU, Color(0.29, 0.28, 0.23), 4, 16))
			_yazi(bos, "SATILDI", 0, 65, 620, 32, Color(0.59, 0.57, 0.48), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
			continue
		if o.SILAHLAR.has(id):
			_silah_satiri(i, id, y)
		else:
			_esya_satiri(i, id, y)
	# Alt düğmeler
	var fiyat = ana.yenileme_fiyati()
	var n = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var u = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var yb = _buton(kap, 14, 1018, 230, 68, n, u)
	yb.disabled = ana.malzeme < fiyat
	yb.pressed.connect(ana.pazari_yenile)
	_yazi(yb, "Yenile", 22, 20, 110, 24, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_ikon(yb, "para", 148, 35, 0.5)
	_yazi(yb, str(fiyat), 172, 20, 50, 24, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var metin = "Sonraki dalga ▶"
	if ana.dalga + 1 == ana.TOPLAM_DALGA:
		metin = "Boss dalgası ▶"
	elif ana.dalga + 1 > ana.TOPLAM_DALGA:
		metin = "SONSUZ %d ▶" % (ana.dalga + 1)
	var gn = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 16, 6)
	var gu = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 16, 6)
	var sb = _buton(kap, 254, 1018, 380, 68, gn, gu, metin, 30, Color(1, 1, 1))
	sb.pressed.connect(ana.sonraki_dalga)
	_alt_serit()

# Satırın sağ tarafı: fiyat, AL ve kilit düğmeleri
func _satir_fiyat(k, i, fiyat, alinabilir, dolu = false):
	var fp = _panel(k, 444, 20, 162, 44, _stil(Color(0.10, 0.10, 0.08), Color(0.04, 0.04, 0.03), 2, 12))
	_ikon(fp, "para", 30, 22, 0.6)
	var renk = Color(1, 1, 1)
	if not alinabilir:
		renk = Color(1.0, 0.45, 0.40)
	_yazi(fp, str(fiyat), 54, 8, 100, 28, renk, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var sn = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 14, 6)
	var su = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 14, 6)
	if not alinabilir:
		sn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
		su = sn
	var al_metin = "AL"
	var al_boyut = 30
	if dolu:
		al_metin = "DOLU"
		al_boyut = 22
	var fb = _buton(k, 444, 80, 104, 66, sn, su, al_metin, al_boyut, Color(1, 1, 1))
	fb.disabled = not alinabilir
	fb.pressed.connect(ana.teklif_tikla.bind(i))
	var kn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var ku = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var kb = _buton(k, 554, 80, 52, 66, kn, ku)
	var ki = "kilit" if ana.kilitli[i] else "kilit_acik"
	_ikon(kb, ki, 26, 33, 0.55)
	kb.pressed.connect(ana.kilit_degistir.bind(i))

func _silah_satiri(i, id, y):
	var o = ana.get_node("Oyuncu")
	var sv = ana.pazar_seviye[i]
	var sag = "Yeni Sv.%d" % sv
	var vsv = sv
	var yer = ana.silah_alinabilir(id, sv)
	if o.bos_slot() < 0:
		if o.esles_slot(id, sv) >= 0:
			vsv = sv + 1
			sag = "Birleşir Sv.%d" % vsv
		else:
			sag = "Slot dolu: önce sat"
	var renk = Color(0.55, 0.78, 1.0)
	var k = _panel(kap, 14, y, 620, 166, _stil(Color(0.15, 0.17, 0.21), renk, 4, 16))
	_etiket(k, 14, 10, 100, "SİLAH", renk)
	_yazi(k, sag, 124, 13, 300, 18, Color(1.0, 0.90, 0.45), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
	var kutu = _ikon_kutusu(k, 16, 44, 112, renk)
	_silah_cizimi(kutu, id, 56, 56, 1.05)
	_isim_yaz(k, 148, 40, 280, o.SILAHLAR[id]["ad"], 28)
	_aciklama_yaz(k, 148, 80, 280, _silah_ozeti(id, vsv), Color(0.88, 0.92, 0.80), 17, 80.0)
	var fiyat = ana.silah_fiyati(id, sv)
	_satir_fiyat(k, i, fiyat, ana.malzeme >= fiyat and yer, not yer)

func _esya_satiri(i, id, y):
	var e = ana.ESYALAR[id]
	var sv = ana.esya_seviyesi(id)
	var sag = "Sv. %d → %d" % [sv, sv + 1]
	if sv == 0:
		sag = "YENİ"
	var renk = Color(0.60, 0.92, 0.50)
	var k = _panel(kap, 14, y, 620, 166, _stil(Color(0.15, 0.20, 0.14), renk, 4, 16))
	_etiket(k, 14, 10, 100, "EŞYA", renk)
	_yazi(k, sag, 124, 13, 300, 18, Color(1.0, 0.90, 0.45), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
	var kutu = _ikon_kutusu(k, 16, 44, 112, renk)
	_ikon(kutu, id, 56, 56, 1.45)
	_isim_yaz(k, 148, 40, 280, e["ad"], 28)
	_aciklama_yaz(k, 148, 80, 280, e["aciklama"], Color(0.60, 0.92, 0.38), 17, 80.0)
	var fiyat = ana.esya_fiyati(id)
	_satir_fiyat(k, i, fiyat, ana.malzeme >= fiyat)

# --- Seviye atlama: vücut geliştirme (eski düzen, kullanılmıyor) ---

func _kart_konumu(i):
	return Vector2(14.0 + 314.0 * float(i % 2), 306.0 + 308.0 * floorf(float(i) / 2.0))

func _vucut_kartlari():
	var w = 306.0
	var h = 300.0
	for i in range(ana.gecerli_secimler.size()):
		var sec = ana.gecerli_secimler[i]
		var id = sec["id"]
		var parcalar = [ana.PARCALAR[id]["ad"], ana.parca_yazisi(sec)]
		var tur = ana.NADIRLIK_AD[sec["n"]].to_upper()
		var renk = ana.NADIRLIK_RENK[sec["n"]]
		var p = _kart_konumu(i)
		var k = _kart(p.x, p.y, w, h, KENAR_PLAKA, tur, renk)
		_ikon(k.get_node("daire"), id, 40, 40, 1.0)
		var aciklama = ""
		if parcalar.size() > 1:
			aciklama = parcalar[1]
		_kart_metin(k, w, parcalar[0], aciklama, Color(0.60, 0.88, 0.35))
		var b = _yesil_dugme(k, w, h, "AL")
		b.pressed.connect(ana.secim_tiklandi.bind(i))
	# Alt şerit
	_yazi(kap, "Birini seç: bedava!", 14, 1060, 300, 26, Color(0.72, 0.92, 0.30), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)
	_yazi(kap, "Kalan hak: %d" % ana.bekleyen_secim, 14, 1096, 300, 18, Color(0.91, 0.88, 0.75), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
	var fiyat = ana.vucut_yenileme_fiyati()
	var n = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var u = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var yb = _buton(kap, 340, 1058, 290, 66, n, u)
	yb.disabled = ana.malzeme < fiyat
	yb.pressed.connect(ana.vucut_yenile)
	_yazi(yb, "Yenile", 40, 14, 130, 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_ikon(yb, "para", 190, 33, 0.5)
	_yazi(yb, str(fiyat), 214, 14, 70, 26, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)

# --- Silah kartı içeriği (market ve değiştirme için ortak) ---

func _menzil_adi(m):
	if m < 150.0:
		return "Kısa"
	if m < 300.0:
		return "Orta"
	return "Uzun"

func _silah_ozeti(id, sv):
	var o = ana.get_node("Oyuncu")
	var s = o.SILAHLAR[id]
	var d = {"id": id, "seviye": sv}
	var tur = "Yakın"
	if s["tur"] != "yakin":
		tur = "Menzilli"
	var t = "%s · %s\n%.1f hasar\n%.2f atış/sn" % [tur, _menzil_adi(o.silah_menzili(d)), o.silah_hasari(d, false), 1.0 / o.silah_beklemesi(d)]
	return t

# --- Silah değiştirme (yeni düzen: yatay satırlar) ---

func _degistir_yeni():
	var o = ana.get_node("Oyuncu")
	var yeni = o.SILAHLAR[ana.pazar_teklifleri[ana.degisecek_teklif]]["ad"] + " Sv." + str(ana.pazar_seviye[ana.degisecek_teklif])
	_yazi(kap, "SİLAH DEĞİŞTİR", 16, 8, 410, 40, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 9)
	_yazi(kap, "Yeni: %s" % yeni, 18, 60, 400, 20, Color(1.0, 0.96, 0.82), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var hap = _panel(kap, 430, 14, 200, 56, _stil(Color(0.09, 0.09, 0.07), Color(0.04, 0.04, 0.03), 3, 28))
	_ikon(hap, "para", 34, 28, 0.9)
	_yazi(hap, str(ana.malzeme), 66, 10, 128, 34, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)
	_yazi(kap, "Hangi silahın yerine geçsin?", 0, 100, 648, 24, Color(0.85, 0.93, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 5)
	var renk = Color(0.55, 0.78, 1.0)
	var n = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 14, 6)
	var u = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 14, 6)
	for i in range(o.silahlar.size()):
		var d = o.silahlar[i]
		var y = 140.0 + 114.0 * float(i)
		var k = _panel(kap, 14, y, 620, 104, _stil(Color(0.15, 0.17, 0.21), renk, 4, 16))
		if d == null:
			_yazi(k, "BOŞ", 0, 34, 620, 28, Color(0.59, 0.57, 0.48), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
			continue
		var kutu = _ikon_kutusu(k, 14, 12, 80, renk)
		_silah_cizimi(kutu, d["id"], 40, 40, 0.8)
		_isim_yaz(k, 108, 10, 320, o.SILAHLAR[d["id"]]["ad"] + "  Sv." + str(d["seviye"]), 24)
		_aciklama_yaz(k, 108, 48, 320, _silah_ozeti(d["id"], d["seviye"]).replace("\n", "  •  "), Color(0.80, 0.82, 0.74), 16, 46.0)
		var b = _buton(k, 440, 20, 166, 64, n, u, "DEĞİŞTİR (+%d)" % ana.silah_iadesi(i), 19, Color(1, 1, 1))
		b.pressed.connect(ana.secim_tiklandi.bind(i))
	var gy = 140.0 + 114.0 * float(o.silahlar.size()) + 6.0
	var gn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var gu = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var gb = _buton(kap, 14, gy, 620, 66, gn, gu, "VAZGEÇ (%s alınmasın)" % yeni, 24, Color(1, 1, 1))
	gb.pressed.connect(ana.secim_tiklandi.bind(o.silahlar.size()))
	_alt_serit()

# --- Silah değiştirme (eski düzen, kullanılmıyor) ---

func _degistir_kartlari():
	var o = ana.get_node("Oyuncu")
	var w = 306.0
	var h = 206.0
	var yeni = o.SILAHLAR[ana.pazar_teklifleri[ana.degisecek_teklif]]["ad"] + " Sv." + str(ana.pazar_seviye[ana.degisecek_teklif])
	var n = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var u = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 14, 6)
	for i in range(o.silahlar.size()):
		var d = o.silahlar[i]
		var x = 14.0 + 314.0 * float(i % 2)
		var y = 300.0 + 216.0 * floorf(float(i) / 2.0)
		var k = _panel(kap, x, y, w, h, _stil(MOR, KENAR_PLAKA, 4, 22))
		_yazi(k, "SLOT %d" % (i + 1), 16, 12, 120, 14, Color(0.7, 0.85, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
		_yazi(k, "Sv. %d" % d["seviye"], w - 120.0, 12, 104, 14, Color(1.0, 0.90, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 3)
		var daire = _panel(k, 14, 38, 64, 64, _stil(Color(0.25, 0.24, 0.20), KENAR, 3, 32))
		_silah_cizimi(daire, d["id"], 32, 32, 0.6)
		_yazi(k, o.SILAHLAR[d["id"]]["ad"], 90, 38, w - 100.0, 20, Color(0.97, 0.94, 0.80), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
		_yazi(k, _silah_ozeti(d["id"], d["seviye"]), 90, 64, w - 100.0, 14, Color(0.80, 0.78, 0.66), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
		var b = _yesil_dugme(k, w, h, "DEĞİŞTİR (+%d)" % ana.silah_iadesi(i))
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(ana.secim_tiklandi.bind(i))
	var gb = _buton(kap, 14, 950, 620, 72, n, u, "VAZGEÇ (%s alınmasın)" % yeni, 28, Color(1, 1, 1))
	gb.pressed.connect(ana.secim_tiklandi.bind(o.silahlar.size()))

# --- Market ---

func _market():
	var o = ana.get_node("Oyuncu")
	var w = 306.0
	var h = 300.0
	for i in range(4):
		var id = ana.pazar_teklifleri[i]
		var p = _kart_konumu(i)
		if id == "":
			var bos = _panel(kap, p.x, p.y, w, h, _stil(MOR_KOYU, Color(0.29, 0.28, 0.23), 4, 22))
			_yazi(bos, "SATILDI", 0, 120, w, 30, Color(0.59, 0.57, 0.48), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
			continue
		if o.SILAHLAR.has(id):
			_silah_karti(i, id, p, w, h)
		else:
			_esya_karti(i, id, p, w, h)
	_envanter()
	# Alt düğmeler
	var fiyat = ana.yenileme_fiyati()
	var n = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var u = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var yb = _buton(kap, 14, 1062, 230, 70, n, u)
	yb.disabled = ana.malzeme < fiyat
	yb.pressed.connect(ana.pazari_yenile)
	_yazi(yb, "Yenile", 22, 20, 110, 24, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	_ikon(yb, "para", 148, 35, 0.5)
	_yazi(yb, str(fiyat), 172, 20, 50, 24, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var metin = "Sonraki dalga ▶"
	if ana.dalga + 1 == ana.TOPLAM_DALGA:
		metin = "Boss dalgası ▶"
	var gn = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 16, 6)
	var gu = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 16, 6)
	var sb = _buton(kap, 254, 1062, 380, 70, gn, gu, metin, 30, Color(1, 1, 1))
	sb.pressed.connect(ana.sonraki_dalga)

func _fiyat_dugmesi(k, w, h, i, fiyat, alinabilir):
	# Soldaki kilit düğmesi + fiyat düğmesi
	var kn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var ku = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var kb = _buton(k, 14, h - 62.0, 54, 50, kn, ku)
	var kilitli = ana.kilitli[i]
	var ki = "kilit" if kilitli else "kilit_acik"
	_ikon(kb, ki, 27, 25, 0.55)
	kb.pressed.connect(ana.kilit_degistir.bind(i))
	var sn = _stil(SARI, Color(0.70, 0.52, 0.10), 0, 14, 6)
	var su = _stil(Color(1.0, 0.90, 0.40), Color(0.70, 0.52, 0.10), 0, 14, 6)
	var yazi_renk = Color(0.17, 0.16, 0.13)
	if not alinabilir:
		sn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
		su = sn
		yazi_renk = Color(1, 1, 1)
	var fb = _buton(k, 76, h - 62.0, w - 90.0, 50, sn, su)
	fb.disabled = not alinabilir
	fb.pressed.connect(ana.teklif_tikla.bind(i))
	var etiket = _yazi(fb, str(fiyat), 0, 7, w - 90.0, 28, yazi_renk, HORIZONTAL_ALIGNMENT_CENTER, 0.0, 0)
	etiket.position.x = 14.0
	_ikon(fb, "para", (w - 90.0) * 0.5 - 22.0 - 7.0 * float(str(fiyat).length() - 1), 25, 0.5)

func _silah_karti(i, id, p, w, h):
	var o = ana.get_node("Oyuncu")
	var sv = ana.pazar_seviye[i]
	var sag = "Yeni Sv.%d" % sv
	var vsv = sv
	if o.bos_slot() < 0 and o.esles_slot(id, sv) >= 0:
		vsv = sv + 1
		sag = "Birleşir Sv.%d" % vsv
	var k = _kart(p.x, p.y, w, h, KENAR_PLAKA, "SİLAH", Color(0.7, 0.85, 1.0), sag)
	_silah_cizimi(k.get_node("daire"), id, 40, 40, 0.8)
	_kart_metin(k, w, o.SILAHLAR[id]["ad"], _silah_ozeti(id, vsv), Color(0.97, 0.94, 0.80), 14)
	var fiyat = ana.silah_fiyati(id, sv)
	_fiyat_dugmesi(k, w, h, i, fiyat, ana.malzeme >= fiyat)

func _esya_karti(i, id, p, w, h):
	var e = ana.ESYALAR[id]
	var sv = ana.esya_seviyesi(id)
	var sag = "Sv. %d → %d" % [sv, sv + 1]
	if sv == 0:
		sag = "YENİ"
	var k = _kart(p.x, p.y, w, h, KENAR_PLAKA, "EŞYA", Color(0.60, 0.92, 0.50), sag)
	_ikon(k.get_node("daire"), id, 40, 40, 1.0)
	_kart_metin(k, w, e["ad"], e["aciklama"], Color(0.60, 0.88, 0.35), 14)
	var fiyat = ana.esya_fiyati(id)
	_fiyat_dugmesi(k, w, h, i, fiyat, ana.malzeme >= fiyat)

# Sahip olunan silahlar (solda) ve eşyalar (sağda, iki sıra). Sığmayanlar "+n" ile tam ekran envanteri açar
func _envanter(y0 = 204.0):
	var o = ana.get_node("Oyuncu")
	var n = o.silahlar.size()
	var dolu = 0
	for i in range(n):
		if o.silahlar[i] != null:
			dolu += 1
	_yazi(kap, "Silahlar %d/%d" % [dolu, n], 22, y0, 300, 15, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
	for i in range(n):
		var x = 22.0 + 54.0 * float(i)
		var d = o.silahlar[i]
		if d == null:
			var bos = _panel(kap, x, y0 + 24.0, 50, 56, _stil(Color(0.16, 0.16, 0.13), Color(0.44, 0.42, 0.35), 2, 10))
			_yazi(bos, "+", 0, 10, 50, 30, Color(0.61, 0.59, 0.50), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 0)
		else:
			var birlesir = o.birlesme_ortagi(i) >= 0
			var kenar = KENAR_PLAKA
			var kalin = 2
			if birlesir:
				kenar = Color(1.0, 0.85, 0.2)
				kalin = 4
			var kutu = _panel(kap, x, y0 + 24.0, 50, 56, _stil(Color(0.26, 0.25, 0.21), kenar, kalin, 10))
			_silah_cizimi(kutu, d["id"], 25, 26, 0.48)
			_yazi(kutu, "%d" % d["seviye"], 34, 38, 14, 14, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)
			var sb = _stil(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 10)
			var bb = _buton(kap, x, y0 + 24.0, 50, 56, sb, sb)
			bb.pressed.connect(ana.envanter_sec.bind("silah", i))
	# Eşyalar: 34x36'lık küçük kutular, iki sıra
	var bx = 22.0 + 54.0 * float(n) + 6.0
	var sutun = int((630.0 - bx) / 38.0)
	var yuva = sutun * 2
	var liste = []
	for id in ana.ESYALAR.keys():
		if ana.esya_seviyesi(id) > 0:
			liste.append(id)
	var goster = liste.size()
	var fazla = 0
	if liste.size() > yuva:
		goster = yuva - 1
		fazla = liste.size() - goster
	for k in range(goster):
		var id2 = liste[k]
		var x2 = bx + 38.0 * float(k % sutun)
		var y2 = y0 + 2.0 + 46.0 * float(k / sutun)
		var kutu2 = _panel(kap, x2, y2, 35, 42, _stil(Color(0.26, 0.25, 0.21), Color(0.56, 0.54, 0.45), 2, 8))
		_ikon(kutu2, id2, 17, 16, 0.42)
		_yazi(kutu2, str(ana.esya_seviyesi(id2)), 0, 26, 35, 12, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)
		var sb2 = _stil(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 8)
		var bb2 = _buton(kap, x2, y2, 35, 42, sb2, sb2)
		bb2.pressed.connect(ana.envanter_sec.bind("esya", id2))
	if fazla > 0:
		var k2 = goster
		var x3 = bx + 38.0 * float(k2 % sutun)
		var y3 = y0 + 2.0 + 46.0 * float(k2 / sutun)
		var fn = _stil(Color(0.20, 0.30, 0.42), Color(0.55, 0.78, 1.0), 2, 8)
		var fb = _buton(kap, x3, y3, 35, 42, fn, fn, "+%d" % fazla, 15, Color(1, 1, 1))
		fb.pressed.connect(ana.bilgi_ac.bind("esya"))

# --- Tam ekran bilgi: İstatistik | Silahlar | Eşyalar (market ve duraklatma menüsü ortak kullanır) ---

func bilgi_ac(sekme_adi):
	bilgi = sekme_adi
	ana.secili_envanter = null
	visible = true
	yenile()

func bilgi_kapat():
	bilgi = ""
	ana.secili_envanter = null
	if ana.durum == "dalga":
		# Duraklatma menüsünden açıldıysa menüye dön
		visible = false
		ana.menu.goster("duraklat")
	else:
		yenile()

func bilgi_sekme(adi):
	bilgi = adi
	ana.secili_envanter = null
	yenile()

func _bilgi_ekrani():
	var o = ana.get_node("Oyuncu")
	var adlar = [["istat", "İSTATİSTİK"], ["silah", "SİLAHLAR"], ["esya", "EŞYALAR"]]
	for i in range(3):
		var secili = (bilgi == adlar[i][0])
		var nrm = _stil(Color(0.20, 0.19, 0.16), TURKUAZ if secili else Color(0.30, 0.29, 0.24), 3, 12)
		var ust = _stil(Color(0.25, 0.24, 0.20), TURKUAZ, 3, 12)
		var rnk = Color(1, 1, 1) if secili else Color(0.71, 0.68, 0.58)
		var b = _buton(kap, 14.0 + 208.0 * float(i), 12, 200, 50, nrm, ust, adlar[i][1], 20, rnk)
		b.pressed.connect(bilgi_sekme.bind(adlar[i][0]))
	if bilgi == "istat":
		_bilgi_istatistik(o)
	elif bilgi == "silah":
		_bilgi_silahlar(o)
	else:
		_bilgi_esyalar()
	var kn = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var ku = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 16, 6)
	var kb = _buton(kap, 14, 1040, 620, 70, kn, ku, "KAPAT", 30, Color(1, 1, 1))
	kb.pressed.connect(bilgi_kapat)

func _bilgi_istatistik(o):
	var rozet = _panel(kap, 18, 76, 96, 96, _stil(Color(0.24, 0.23, 0.19), KENAR, 3, 9))
	var c = CIZIM.new()
	c.id = ana.karakter_id
	c.aralik = 100.0
	c.position = Vector2(48, 52)
	c.scale = Vector2(0.8, 0.8)
	c.z_index = 1
	rozet.add_child(c)
	_yazi(kap, ana.karakter_adi, 130, 84, 490, 34, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 7)
	var dm = "Dalga %d / %d" % [ana.dalga, ana.TOPLAM_DALGA]
	if ana.dalga > ana.TOPLAM_DALGA:
		dm = "Sonsuz: Dalga %d" % ana.dalga
	_yazi(kap, "Seviye %d  •  %s  •  Zorluk %d" % [ana.seviye, dm, ana.zorluk], 130, 128, 500, 20, Color(0.85, 0.93, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
	var satirlar = [
		["Can", "%d / %d" % [maxi(0, ceili(o.can)), int(o.maks_can)]],
		["Hasar", "%+d%%" % int(round((o.hasar_carpani - 1.0) * 100.0))],
		["Atış hızı", "%+d%%" % int(round((o.atis_carpani - 1.0) * 100.0))],
		["Kritik şansı", "%%%d" % int(round(o.kritik_orani() * 100.0))],
		["Menzil bonusu", "%+d" % int(o.menzil_bonusu)],
		["Yakın menzil bonusu", "%+d" % int(o.yakin_menzil_bonusu)],
		["Zırh", "%%%d" % int(round(o.zirh_orani() * 100.0))],
		["Alınan hasar", "%%%d" % int(round(o.alinan_hasar_carpani * 100.0))],
		["Kaçınma", "%%%d" % int(o.kacinma)],
		["Can yenilenmesi", "%.1f /sn" % o.yenilenme],
		["Can çalma", "%%%d" % int(round(o.can_calma))],
		["Hareket hızı", "%d" % int(o.hiz)],
		["Şans", "%d" % int(o.sans)],
		["XP kazancı", "%%%d" % int(round(ana.xp_carpani * 100.0))],
		["Toplama menzili", "%d" % int(o.toplama_menzili)],
		["Parça kazancı", "%+d%%" % int(round((o.parca_carpani() - 1.0) * 100.0))],
		["Market indirimi", "%%%d" % (o.kart_seviyesi * 5)],
		["Mühendislik", "%d" % int(o.muhendislik)],
	]
	var y = 190.0
	for j in range(satirlar.size()):
		if j % 2 == 0:
			_panel(kap, 14, y - 3.0, 620, 42, _stil(Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 0, 4))
		_yazi(kap, satirlar[j][0], 28, y + 3.0, 330, 22, Color(0.82, 0.80, 0.70), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
		var renk = Color(1, 1, 1)
		if satirlar[j][1].begins_with("-"):
			renk = Color(1.0, 0.45, 0.40)
		_yazi(kap, satirlar[j][1], 330, y + 1.0, 290, 26, renk, HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 4)
		y += 46.0

func _bilgi_silahlar(o):
	_yazi(kap, "Silahlar (dokun: ayrıntı)", 18, 76, 500, 22, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	var renk = Color(0.55, 0.78, 1.0)
	for i in range(o.silahlar.size()):
		var d = o.silahlar[i]
		var y = 108.0 + 154.0 * float(i)
		var k = _panel(kap, 14, y, 620, 146, _stil(Color(0.15, 0.17, 0.21), renk, 4, 16))
		if d == null:
			_yazi(k, "BOŞ SLOT", 0, 54, 620, 28, Color(0.59, 0.57, 0.48), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
			continue
		var kutu = _ikon_kutusu(k, 14, 18, 100, renk)
		_silah_cizimi(kutu, d["id"], 50, 50, 0.95)
		_isim_yaz(k, 130, 12, 470, o.SILAHLAR[d["id"]]["ad"] + "  Sv." + str(d["seviye"]), 28)
		_aciklama_yaz(k, 130, 54, 470, o.silah_bilgi_metni(d["id"], d["seviye"]), Color(0.86, 0.90, 0.80), 18, 80.0)
		var sb = _stil(Color(0, 0, 0, 0), Color(0.5, 0.5, 0.5, 0.12), 0, 16)
		var bb = _buton(k, 0, 0, 620, 146, sb, sb)
		bb.pressed.connect(ana.envanter_sec.bind("silah", i))

func _bilgi_esyalar():
	var liste = []
	for id in ana.ESYALAR.keys():
		if ana.esya_seviyesi(id) > 0:
			liste.append(id)
	_yazi(kap, "Eşyalar: %d  (dokun: ayrıntı)" % liste.size(), 18, 76, 500, 22, Color(0.60, 0.92, 0.50), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 5)
	if liste.is_empty():
		_yazi(kap, "Henüz eşyan yok.", 0, 400, 648, 28, Color(0.70, 0.68, 0.60), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 4)
		return
	var renk = Color(0.60, 0.92, 0.50)
	for k in range(liste.size()):
		var id = liste[k]
		var x = 14.0 + 126.0 * float(k % 5)
		var y = 106.0 + 154.0 * float(k / 5)
		var t = _panel(kap, x, y, 118, 146, _stil(Color(0.15, 0.20, 0.14), renk, 3, 12))
		_ikon(t, id, 59, 44, 1.1)
		var ad = ana.ESYALAR[id]["ad"]
		_yazi(t, ad, 4, 78, 110, 14, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_CENTER, 38.0, 3)
		_yazi(t, "Sv. %d" % ana.esya_seviyesi(id), 0, 120, 118, 18, Color(1, 0.9, 0.4), HORIZONTAL_ALIGNMENT_CENTER, 0.0, 3)
		var sb = _stil(Color(0, 0, 0, 0), Color(0.5, 0.5, 0.5, 0.12), 0, 12)
		var bb = _buton(t, 0, 0, 118, 146, sb, sb)
		bb.pressed.connect(ana.envanter_sec.bind("esya", id))

# --- Envanter ayrıntı paneli (silaha ya da eşyaya dokununca) ---

func _envanter_ayrinti():
	var o = ana.get_node("Oyuncu")
	var sec = ana.secili_envanter
	var arka = ColorRect.new()
	arka.color = Color(0.08, 0.07, 0.06, 1.0)
	arka.position = Vector2(0, 0)
	arka.size = Vector2(648, 1152)
	arka.mouse_filter = Control.MOUSE_FILTER_STOP
	kap.add_child(arka)
	var p = _panel(kap, 24, 330, 600, 540, _stil(MOR_KOYU, KENAR_PLAKA, 5, 22))
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var n = _stil(Color(0.29, 0.28, 0.23), Color(0.13, 0.12, 0.10), 0, 14, 6)
	var u = _stil(Color(0.36, 0.35, 0.29), Color(0.13, 0.12, 0.10), 0, 14, 6)
	if sec["tip"] == "silah":
		var d = o.silahlar[sec["slot"]]
		if d == null:
			ana.envanter_kapat()
			return
		var s = o.SILAHLAR[d["id"]]
		_silah_cizimi(p, d["id"], 70, 70, 1.2)
		_yazi(p, s["ad"], 140, 34, 440, 34, SARI, HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)
		_yazi(p, "Seviye %d / %d" % [d["seviye"], o.SILAH_AZAMI_SEVIYE], 140, 78, 440, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
		var hasar = o.silah_hasari(d, false)
		var vurus = 1.0 / o.silah_beklemesi(d)
		var adet = int(s.get("mermi_sayisi", 1))
		var hasar_metni = "%.1f" % hasar
		if adet > 1:
			hasar_metni += " x%d" % adet
		var satirlar = [
			["Hasar", hasar_metni],
			["Vuruş hızı", "%.2f /sn" % vurus],
			["Menzil", "%d" % int(o.silah_menzili(d))],
			["Saniyelik hasar", "%.1f" % (hasar * float(adet) * vurus)],
		]
		if d["id"] == "ingiliz_anahtari":
			satirlar.append(["Taret", "+1 (hasar %.0f)" % ((10.0 + o.muhendislik) * o.anahtar_carpani())])
		if d["seviye"] < o.SILAH_AZAMI_SEVIYE:
			var sonraki = {"id": d["id"], "seviye": d["seviye"] + 1}
			satirlar.append(["Sonraki seviye", "%.1f hasar, %.2f /sn" % [o.silah_hasari(sonraki, false), 1.0 / o.silah_beklemesi(sonraki)]])
		for j in range(satirlar.size()):
			var y = 130.0 + 40.0 * float(j)
			_yazi(p, satirlar[j][0], 40, y, 240, 22, Color(0.72, 0.72, 0.64), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 3)
			_yazi(p, satirlar[j][1], 250, y, 310, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_RIGHT, 0.0, 4)
		var ortak = o.birlesme_ortagi(sec["slot"])
		var by = 400.0
		var pazarda = (ana.durum != "dalga")
		if ortak >= 0 and pazarda:
			var gb = _stil(YESIL, Color(0.36, 0.58, 0.14), 0, 14, 6)
			var gu = _stil(Color(0.64, 0.88, 0.32), Color(0.36, 0.58, 0.14), 0, 14, 6)
			var bb = _buton(p, 24, by, 552, 56, gb, gu, "BİRLEŞTİR → Sv.%d" % (d["seviye"] + 1), 26, Color(1, 1, 1))
			bb.pressed.connect(ana.silah_elle_birlestir.bind(sec["slot"]))
			by += 66.0
		var dolu = 0
		for x in o.silahlar:
			if x != null:
				dolu += 1
		if pazarda:
			var sat = _buton(p, 24, by, 270, 56, n, u, "SAT (+%d)" % ana.silah_iadesi(sec["slot"]), 24, Color(1, 1, 1))
			sat.disabled = dolu <= 1
			sat.pressed.connect(ana.silah_sat.bind(sec["slot"]))
			var kb = _buton(p, 306, by, 270, 56, n, u, "KAPAT", 24, Color(1, 1, 1))
			kb.pressed.connect(ana.envanter_kapat)
		else:
			var kb3 = _buton(p, 24, by, 552, 56, n, u, "KAPAT", 24, Color(1, 1, 1))
			kb3.pressed.connect(ana.envanter_kapat)
	else:
		var id = sec["id"]
		var e = ana.ESYALAR[id]
		_ikon(p, id, 70, 76, 1.4)
		_yazi(p, e["ad"], 140, 34, 440, 34, Color(0.60, 0.92, 0.50), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 6)
		_yazi(p, ("Seviye %d / %d" % [ana.esya_seviyesi(id), e["azami"]]) if e["azami"] < 99 else ("Seviye %d" % ana.esya_seviyesi(id)), 140, 78, 440, 22, Color(1, 1, 1), HORIZONTAL_ALIGNMENT_LEFT, 0.0, 4)
		_yazi(p, e["aciklama"], 40, 150, 520, 24, Color(0.97, 0.94, 0.80), HORIZONTAL_ALIGNMENT_LEFT, 110.0, 4)
		var kb2 = _buton(p, 24, 400, 552, 56, n, u, "KAPAT", 24, Color(1, 1, 1))
		kb2.pressed.connect(ana.envanter_kapat)

# Tehlike şeridi: sarı-siyah çapraz çizgiler
class SeritCizim extends Node2D:
	var w = 100.0
	var h = 8.0

	func _draw():
		draw_rect(Rect2(0, 0, w, h), Color(0.09, 0.09, 0.07))
		var x = h
		while x + 12.0 <= w:
			draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 12.0, 0), Vector2(x + 12.0 - h, h), Vector2(x - h, h)]), Color(0.98, 0.78, 0.12))
			x += 24.0

# Kart süsü: üst tehlike şeridi, köşe perçinleri ve ince ışık çizgisi
class KartSusu extends Node2D:
	var w = 300.0
	var h = 300.0

	func _draw():
		draw_rect(Rect2(4, 4, w - 8.0, 7), Color(0.09, 0.09, 0.07))
		var x = 11.0
		while x + 12.0 <= w - 8.0:
			draw_colored_polygon(PackedVector2Array([Vector2(x, 4), Vector2(x + 12.0, 4), Vector2(x + 5.0, 11), Vector2(x - 7.0, 11)]), Color(0.98, 0.78, 0.12))
			x += 24.0
		draw_line(Vector2(6, 13), Vector2(w - 6.0, 13), Color(1, 1, 1, 0.10), 2.0)
		for p in [Vector2(12, h - 12.0), Vector2(w - 12.0, h - 12.0)]:
			draw_circle(p, 4.5, Color(0.07, 0.07, 0.06))
			draw_circle(p, 3.2, Color(0.60, 0.56, 0.50))
			draw_circle(p + Vector2(-1, -1), 1.1, Color(0.9, 0.88, 0.8))
