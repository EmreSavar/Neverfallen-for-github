extends CharacterBody2D

const MERMI = preload("res://mermi.tscn")

const CIZIM = preload("res://cizim.gd")

const ZOMBI_AZAMI_HIZ = 210.0

# Zombi tablosu: can, hız, temas hasarı, malzeme (parça) ve ilk göründüğü dalga.
# can_artis ve hasar_artis: ilk göründüğü dalgadan sonra her dalga eklenen miktar.
# Sayıları denerken sadece buradan değiştir.
const ZOMBI_VERI = {
	"yakin": {"gorunum": "zombi", "ilk": 1, "can": 16.0, "can_artis": 3.0, "hiz": 95.0, "hasar": 6.0, "hasar_artis": 0.7, "malzeme": 1, "temas": 24.0, "vurulma": 19.0},
	"hizli": {"gorunum": "hizli", "ilk": 2, "can": 10.0, "can_artis": 2.0, "hiz": 190.0, "hasar": 4.0, "hasar_artis": 0.4, "malzeme": 1, "temas": 16.0, "vurulma": 13.0},
	"uzak": {"gorunum": "tukuruk", "ilk": 4, "can": 22.0, "can_artis": 7.0, "hiz": 85.0, "hasar": 6.0, "hasar_artis": 0.8, "malzeme": 2, "temas": 24.0, "vurulma": 19.0},
	"elit": {"gorunum": "elit", "ilk": 5, "can": 110.0, "can_artis": 18.0, "hiz": 105.0, "hasar": 16.0, "hasar_artis": 2.0, "malzeme": 6, "temas": 40.0, "vurulma": 34.0},
	"zirhli": {"gorunum": "zirhli", "ilk": 6, "can": 75.0, "can_artis": 14.0, "hiz": 58.0, "hasar": 10.0, "hasar_artis": 1.2, "malzeme": 3, "temas": 33.0, "vurulma": 28.0},
	"patlayici": {"gorunum": "patlayici", "ilk": 8, "can": 55.0, "can_artis": 10.0, "hiz": 95.0, "hasar": 18.0, "hasar_artis": 1.4, "malzeme": 4, "temas": 24.0, "vurulma": 19.0},
	"kirli": {"gorunum": "kirli", "ilk": 9, "can": 45.0, "can_artis": 8.0, "hiz": 150.0, "hasar": 10.0, "hasar_artis": 1.0, "malzeme": 3, "temas": 24.0, "vurulma": 19.0},
	"surunen": {"gorunum": "surunen", "ilk": 20, "can": 22.0, "can_artis": 0.0, "hiz": 45.0, "hasar": 5.0, "hasar_artis": 0.0, "malzeme": 0, "temas": 22.0, "vurulma": 17.0},
	"boss": {"gorunum": "boss", "ilk": 20, "can": 2400.0, "can_artis": 0.0, "hiz": 85.0, "hasar": 35.0, "hasar_artis": 0.0, "malzeme": 40, "temas": 44.0, "vurulma": 34.0},
}

var tur = "yakin"
var dalga_no = 1
var hedef = null
var hiz = 90.0
var can = 2.0
var maks_can = 3.0
var xp_degeri = 1
var oldu = false
var menzil = 250.0
var atis_arasi = 1.5
var atis_sayaci = 0.0
var mermi_hasari = 8.0
var temas_mesafesi = 24.0
var temas_hasari = 10.0
var vurulma_yaricapi = 19.0
var flas = 0.0
var ofke = false
var minyon_sayaci = 0.0

# Yeni türler: patlayıcı (fitil + patlama), tank yere vurma, kirli (zehir izi), bombacı
var patlama_hasari = 18.0
var patlama_yaricapi = 85.0
var fitil_suresi = 0.55
var fitil_sayaci = 0.0
var fitil_basladi = false
var uyari_dugumu = null
var vurus_hasari = 20.0
var zehir_sayaci = 0.0
var zehir_hasari = 12.0
var kirli_t = 0.0
var kirli_yon = 1.0

# Yanma (Alev Makinesi)
var yanma_sure = 0.0
var yanma_dps = 0.0
var yanma_sayac = 0.0

# Yavaşlatma (Dondurucu Sprey) ve geri savrulma (Geri Tepme Eldiveni)
var yavas_sure = 0.0
var yavas_carpani = 1.0
var itme = Vector2.ZERO
var dotlar = {}
var dot_sayac = 0.0
var sersem_sure = 0.0
var hiz_carpani = 1.0
var can_carpani = 1.0
var hasar_carpani = 1.0

var sprite = null
var yurume_zamani = 0.0
var yurume_fazi = 0.0

var dash_durum = "yok"
var dash_arasi = 5.0
var dash_sayaci = 0.0
var dash_zaman = 0.0
var dash_yon = Vector2.ZERO

var gezinme_noktasi = Vector2.ZERO
var boss_tipi = "yakinci"
var boss_renk = Color(1, 1, 1)
var alan_sayaci = 0.0
var gezinme_sayaci = 0.0

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 0
	add_to_group("dusman")

	# Tüm sayılar ZOMBI_VERI tablosundan gelir (Temel Veri Kitapçığı)
	var v = ZOMBI_VERI.get(tur, ZOMBI_VERI["yakin"])
	var gorunum = v["gorunum"]
	var kademe = maxf(0.0, float(dalga_no - int(v["ilk"])))
	can = float(v["can"]) + float(v["can_artis"]) * kademe
	hiz = minf(float(v["hiz"]), ZOMBI_AZAMI_HIZ)
	var hasar = float(v["hasar"]) + float(v["hasar_artis"]) * kademe
	xp_degeri = int(v["malzeme"])
	temas_mesafesi = float(v["temas"])
	vurulma_yaricapi = float(v["vurulma"])
	temas_hasari = hasar
	mermi_hasari = hasar
	if tur == "uzak":
		atis_sayaci = randf_range(0.0, atis_arasi)
	elif tur == "surunen":
		dash_arasi = 9999.0
	elif tur == "elit":
		dash_arasi = 3.5
		vurus_hasari = hasar
	elif tur == "patlayici":
		temas_mesafesi = 0.0
		temas_hasari = 0.0
		patlama_hasari = hasar
		patlama_yaricapi = 85.0
		fitil_suresi = 0.55
	elif tur == "kirli":
		temas_mesafesi = 0.0
		temas_hasari = 0.0
		zehir_hasari = hasar
		if randf() < 0.5:
			kirli_yon = -1.0
		kirli_t = randf() * 6.0
	elif tur == "boss":
		atis_arasi = 1.5
		dash_arasi = 3.0
		if boss_tipi == "menzilli":
			can = 2200.0
			hiz = 100.0
			temas_hasari = 28.0
			mermi_hasari = 15.0
			atis_arasi = 2.5
	# Zorluk ve sonsuz mod çarpanları
	can *= can_carpani
	temas_hasari *= hasar_carpani
	mermi_hasari *= hasar_carpani
	vurus_hasari *= hasar_carpani
	patlama_hasari *= hasar_carpani
	zehir_hasari *= hasar_carpani
	hiz *= hiz_carpani
	hiz = minf(hiz, ZOMBI_AZAMI_HIZ)
	maks_can = can

	# Eski kare görünümünü gizle, yerine piksel çizimi koy
	for c in get_children():
		if c is ColorRect:
			c.visible = false
	# Zombiler ve boss kodla çizilir (cizim.gd)
	var olcek = 0.62
	if gorunum == "zirhli":
		olcek = 0.68
	elif gorunum == "elit" or gorunum == "elit_patlayici":
		olcek = 0.82
	elif gorunum == "boss":
		olcek = 0.9
	sprite = CIZIM.new()
	sprite.id = gorunum
	if tur == "boss" and boss_tipi == "menzilli":
		sprite.id = "boss_menzilli"
	sprite.aralik = 0.05
	sprite.scale = Vector2(olcek, olcek)
	add_child(sprite)
	if tur == "boss":
		if boss_tipi == "menzilli":
			boss_renk = Color(1.0, 1.0, 1.0)
		else:
			boss_renk = Color(1.0, 0.82, 0.82)
		tint_ayarla(boss_renk)
	yurume_fazi = randf() * 6.28

func tint_ayarla(renk):
	if sprite != null:
		sprite.self_modulate = renk

func ebeveyn_hazir():
	return get_parent() != null

func geri_it(yon, guc):
	if tur == "boss":
		return
	if tur == "elit":
		guc *= 0.25
	elif tur == "zirhli":
		guc *= 0.5
	elif tur == "elit_patlayici":
		guc *= 0.3
	itme = yon * guc

# Zehir, kanama gibi zamanla hasar: ad -> [kalan süre, saniyelik hasar]
func dot_ekle(ad, sure, dps):
	if oldu:
		return
	if dotlar.has(ad):
		dotlar[ad][0] = maxf(dotlar[ad][0], sure)
		dotlar[ad][1] = maxf(dotlar[ad][1], dps)
	else:
		dotlar[ad] = [sure, dps]

func sersem_ver(sure):
	if tur == "boss":
		return
	sersem_sure = maxf(sersem_sure, sure)

func yak(sure, dps):
	if yanma_sure <= 0.0:
		tint_ayarla(Color(1.0, 0.65, 0.45))
	yanma_sure = max(yanma_sure, sure)
	yanma_dps = max(yanma_dps, dps)

func hasar_al(miktar, kritik = false, sessiz = false):
	if oldu:
		return
	# Zırh: küçük vuruşlar çok az işler
	if tur == "zirhli" or tur == "elit_patlayici":
		miktar = max(miktar * 0.4, miktar - 1.0)
	can -= miktar
	if can <= 0.0 and ebeveyn_hazir():
		get_parent().set("son_oldurme_hasari", miktar)
	flas = 0.12
	if (tur == "boss" or tur == "elit") and not ofke and can < maks_can * 0.5 and can > 0.0:
		ofke = true
		var ob = get_parent()
		if tur == "elit":
			# Elit: yarı canda öfkelenir, hızlanır ve alan hasarı vurmaya başlar
			hiz *= 1.25
			dash_arasi = 2.5
			boss_renk = Color(1.0, 0.75, 0.7)
			tint_ayarla(boss_renk)
			if ob.has_method("metin_goster"):
				ob.metin_goster(position + Vector2(0.0, -80.0), "ÖFKELENDİ!", Color(1.0, 0.3, 0.25), 22)
		else:
			if boss_tipi == "yakinci":
				# Yakıncı boss: 3 sn kükrer, canı dolar ve ağzından sülük zombiler tükürür
				dash_durum = "kukreme"
				dash_zaman = 3.0
				minyon_sayaci = 0.0
				dash_arasi = 2.2
				hiz *= 1.15
				tint_ayarla(boss_renk)
			else:
				hiz *= 1.2
				atis_arasi = 1.6
			if ob.has_method("metin_goster"):
				ob.metin_goster(position + Vector2(0.0, -120.0), "BOSS ÖFKELENDİ!", Color(1.0, 0.3, 0.25), 30)
			if ob.has_method("sars"):
				ob.sars(6.0)
	var ebeveyn = get_parent()
	if ebeveyn.has_method("vurus_efekti") and not sessiz:
		ebeveyn.vurus_efekti(position, miktar, kritik)
	if can <= 0.0:
		oldu = true
		# Fitil ya da yere vurma uyarısı yarıda kesilir
		if uyari_dugumu != null and is_instance_valid(uyari_dugumu):
			uyari_dugumu.queue_free()
		if ebeveyn.has_method("leke_birak"):
			ebeveyn.leke_birak(position, tur)
		if tur == "boss":
			if ebeveyn.has_method("boss_oldu"):
				ebeveyn.boss_oldu()
		elif ebeveyn.has_method("xp_dusur"):
			ebeveyn.xp_dusur(position, xp_degeri)
		queue_free()

func _physics_process(delta):
	if not dotlar.is_empty() and not oldu:
		dot_sayac -= delta
		var toplam = 0.0
		for ad in dotlar.keys():
			dotlar[ad][0] -= delta
			toplam += dotlar[ad][1]
			if dotlar[ad][0] <= 0.0:
				dotlar.erase(ad)
		if dot_sayac <= 0.0:
			dot_sayac = 0.5
			hasar_al(toplam * 0.5, false, true)
		if oldu:
			return
	if sersem_sure > 0.0:
		sersem_sure -= delta
	# Yanıyorsa belli aralıkla sessizce hasar alır
	if yanma_sure > 0.0 and not oldu:
		yanma_sure -= delta
		yanma_sayac -= delta
		if yanma_sayac <= 0.0:
			yanma_sayac = 0.5
			hasar_al(yanma_dps * 0.5, false, true)
		if yanma_sure <= 0.0:
			yanma_dps = 0.0
			if dash_durum != "hazir":
				tint_ayarla(Color(1, 1, 1))
	# Vurulunca kısa süre yarı saydam olup hafifçe şişer
	if flas > 0.0:
		flas -= delta
		modulate = Color(1, 1, 1, 0.55)
		scale = Vector2(1.12, 1.12)
	else:
		modulate = Color(1, 1, 1, 1)
		scale = Vector2(1, 1)

	if hedef == null:
		return

	var fark = hedef.position - position
	var mesafe = fark.length()
	var yon = fark.normalized()

	if tur == "boss":
		boss_davranisi(delta, yon)
	elif tur == "surunen":
		surunen_davranisi(delta, yon, mesafe)
	elif tur == "elit":
		elit_davranisi(delta, yon, mesafe)
	elif tur == "patlayici" or tur == "elit_patlayici":
		patlayici_davranisi(delta, yon, mesafe)
	elif tur == "kirli":
		kirli_davranisi(delta)
	elif tur == "uzak" or tur == "bombaci":
		if mesafe > menzil:
			velocity = yon * hiz
		else:
			velocity = Vector2.ZERO
			atis_sayaci += delta
			if atis_sayaci >= atis_arasi:
				atis_sayaci = 0.0
				ates_et(yon)
	else:
		velocity = yon * hiz

	# Yavaşlatma ve geri savrulma
	if yavas_sure > 0.0:
		yavas_sure -= delta
		velocity *= yavas_carpani
	if sersem_sure > 0.0:
		velocity = Vector2.ZERO
	velocity += itme
	itme = itme.move_toward(Vector2.ZERO, 1200.0 * delta)
	move_and_slide()

	if tur == "boss" or tur == "elit" or tur == "surunen":
		var alan0 = hedef.ZEMIN_BASLANGIC
		position = position.clamp(alan0 + Vector2(70, 70), alan0 + hedef.ZEMIN_BOYUT - Vector2(70, 70))

	# Hep oyuncuya doğru bakar; yürüme animasyonu Cizim betiğinde
	if sprite != null:
		sprite.yon_x = clamp(fark.x / 30.0, -1.0, 1.0)
		sprite.hareket_orani = velocity.length() / 130.0
		# Kalabalıkta ve ekran dışındayken çizimi seyrek yenile (kasmayı azaltır)
		var kalabalik = get_parent().get("dusman_sayisi")
		if kalabalik == null:
			kalabalik = 0
		var ar = 0.08 + 0.0025 * maxf(0.0, float(kalabalik) - 20.0)
		if mesafe > 650.0:
			ar = 0.5
		sprite.aralik = ar

# Sürünen: yavaş yaklaşır, yakına gelince çömelir (kırmızı), sonra bir yöne atlar
func surunen_davranisi(delta, yon, mesafe):
	if dash_durum == "hazir":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "atak"
			dash_zaman = 0.4
			dash_yon = yon
	elif dash_durum == "atak":
		velocity = dash_yon * 560.0
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "dinlen"
			dash_zaman = 1.0
			tint_ayarla(Color(1, 1, 1))
	elif dash_durum == "dinlen":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "yok"
			dash_sayaci = 0.0
			dash_arasi = randf_range(2.0, 3.5)
	else:
		velocity = yon * hiz
		dash_sayaci += delta
		if dash_sayaci >= dash_arasi and mesafe < 330.0 and mesafe > 90.0:
			dash_durum = "hazir"
			dash_zaman = 0.45
			tint_ayarla(Color(1.0, 0.45, 0.45))

# Elit: normalde kovalar, belli aralıklarla kısa bir hamle (dash) yapar.
# Yarı canda öfkelenir: yakınındayken durup yere vurur, alan hasarı verir ve seni geri iter.
func elit_davranisi(delta, yon, mesafe):
	if dash_durum == "hazir":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "atak"
			dash_zaman = 0.45
			dash_yon = yon
	elif dash_durum == "atak":
		velocity = dash_yon * 520.0
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "dinlen"
			dash_zaman = 0.5
			tint_ayarla(boss_renk)
	elif dash_durum == "alan":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "dinlen"
			dash_zaman = 0.7
			tint_ayarla(boss_renk)
			if sprite != null:
				sprite.ifade = ""
	elif dash_durum == "dinlen":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if dash_zaman <= 0.0:
			dash_durum = "yok"
			dash_sayaci = 0.0
	else:
		velocity = yon * hiz
		dash_sayaci += delta
		if ofke:
			alan_sayaci += delta
		if ofke and alan_sayaci >= 3.5 and mesafe < 190.0:
			alan_sayaci = 0.0
			dash_durum = "alan"
			dash_zaman = 0.8
			tint_ayarla(Color(1.0, 0.55, 0.45))
			if sprite != null:
				sprite.ifade = "vurus"
			var ve = get_parent()
			if ve.has_method("yer_hasari"):
				uyari_dugumu = ve.yer_hasari(position + Vector2(0.0, 12.0), 130.0, vurus_hasari, 0.8, "vurus", Vector2.ZERO, 420.0)
		elif dash_sayaci >= dash_arasi and mesafe > 140.0 and mesafe < 420.0:
			dash_durum = "hazir"
			dash_zaman = 0.5
			tint_ayarla(Color(1.0, 0.6, 0.5))

# Patlayıcı: koşar, yaklaşınca durup fitili yakar (kırmızı yanıp söner) ve patlar.
# Fitil yanarken öldürürsen patlamaz.
func patlayici_davranisi(delta, yon, mesafe):
	if fitil_basladi:
		velocity = Vector2.ZERO
		fitil_sayaci -= delta
		var parla = 0.5 + 0.5 * sin(fitil_sayaci * 30.0)
		tint_ayarla(Color(1.0, 0.45 + 0.55 * parla, 0.4 + 0.6 * parla))
		if fitil_sayaci <= 0.0:
			oldu = true
			queue_free()
		return
	velocity = yon * hiz
	var tetik = 60.0
	if tur == "elit_patlayici":
		tetik = 95.0
	if mesafe < tetik:
		fitil_basladi = true
		fitil_sayaci = fitil_suresi
		if sprite != null:
			sprite.ifade = "fitil"
		var pe = get_parent()
		if pe.has_method("yer_hasari"):
			uyari_dugumu = pe.yer_hasari(position + Vector2(0.0, 8.0), patlama_yaricapi, patlama_hasari, fitil_suresi, "patlama")

# Kirli: oyuncunun etrafında daire çizerek dolanır, saldırmaz, geçtiği yere zehirli duman bırakır
func kirli_davranisi(delta):
	kirli_t += delta
	var aci = kirli_t * 0.75 * kirli_yon
	var yaricap = 190.0 + 45.0 * sin(kirli_t * 0.5)
	var nokta = hedef.position + Vector2(cos(aci), sin(aci)) * yaricap
	var alan0 = hedef.ZEMIN_BASLANGIC
	nokta = nokta.clamp(alan0 + Vector2(70, 70), alan0 + hedef.ZEMIN_BOYUT - Vector2(70, 70))
	var f = nokta - position
	if f.length() > 10.0:
		velocity = f.normalized() * hiz
	else:
		velocity = Vector2.ZERO
	zehir_sayaci -= delta
	if zehir_sayaci <= 0.0 and velocity.length() > 10.0:
		zehir_sayaci = 0.45
		var ze = get_parent()
		if ze.has_method("zehir_birak"):
			ze.zehir_birak(position + Vector2(0.0, 12.0), zehir_hasari)

func boss_davranisi(delta, yon):
	if boss_tipi == "menzilli":
		boss_menzilli(delta)
	else:
		boss_yakinci(delta, yon)

# Yakıncı boss: sık sık üstüne atılır, indiği yerde alan hasarı verir.
# İlk kez canı yarıya inince 3 sn kükrer: canı dolar ve ağzından sülük zombiler tükürür.
func boss_yakinci(delta, yon):
	if dash_durum == "kukreme":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if sprite != null:
			sprite.ifade = "cagir"
		can = minf(maks_can, can + maks_can * 0.15 / 3.0 * delta)
		minyon_sayaci += delta
		if minyon_sayaci >= 0.4:
			minyon_sayaci = 0.0
			var mb = get_parent()
			if mb.has_method("dusman_dogur"):
				mb.dusman_dogur(position + Vector2(randf_range(-40.0, 40.0), randf_range(10.0, 50.0)), "surunen")
		if dash_zaman <= 0.0:
			dash_durum = "yok"
			dash_sayaci = 0.0
			if sprite != null:
				sprite.ifade = ""
	elif dash_durum == "hazir":
		velocity = Vector2.ZERO
		dash_zaman -= delta
		if sprite != null:
			sprite.ifade = "cagir"
		if dash_zaman <= 0.0:
			dash_durum = "atak"
			dash_zaman = 0.5
			dash_yon = yon
	elif dash_durum == "atak":
		velocity = dash_yon * 760.0
		dash_zaman -= delta
		if sprite != null:
			sprite.ifade = "dash"
		if dash_zaman <= 0.0:
			dash_durum = "yok"
			dash_sayaci = 0.0
			if sprite != null:
				sprite.ifade = ""
			tint_ayarla(boss_renk)
			# Vardığı yerde alan hasarı (kısa uyarıdan sonra) ve geri itme
			var ve = get_parent()
			if ve.has_method("yer_hasari"):
				ve.yer_hasari(position + Vector2(0.0, 12.0), 140.0, 30.0, 0.5, "vurus", Vector2.ZERO, 380.0)
	else:
		velocity = yon * hiz
		dash_sayaci += delta
		if dash_sayaci >= dash_arasi:
			dash_durum = "hazir"
			dash_zaman = 0.6
			tint_ayarla(Color(1.0, 0.35, 0.35))

# Menzilli boss: haritada gezinir ve rastgele yerlere tükürük yağmuru yağdırır
func boss_menzilli(delta):
	gezinme_sayaci -= delta
	var nokta_farki = gezinme_noktasi - position
	if gezinme_sayaci <= 0.0 or nokta_farki.length() < 20.0:
		var alan0 = hedef.ZEMIN_BASLANGIC
		gezinme_noktasi = hedef.position + Vector2(randf_range(-300.0, 300.0), randf_range(-450.0, 450.0))
		gezinme_noktasi = gezinme_noktasi.clamp(alan0 + Vector2(90, 90), alan0 + hedef.ZEMIN_BOYUT - Vector2(90, 90))
		gezinme_sayaci = randf_range(1.5, 3.0)
		nokta_farki = gezinme_noktasi - position
	velocity = nokta_farki.normalized() * hiz
	atis_sayaci += delta
	if atis_sayaci >= atis_arasi:
		atis_sayaci = 0.0
		tukuruk_yagmuru()

func tukuruk_yagmuru():
	if sprite != null and sprite.has_method("ozel_kare"):
		sprite.ozel_kare("at", 0.35)
	var eb = get_parent()
	if not eb.has_method("tukuruk_at") or hedef == null:
		return
	var adet = 5
	if ofke:
		adet = 8
	var alan0 = hedef.ZEMIN_BASLANGIC
	for k in range(adet):
		var nokta = hedef.position + hedef.velocity * 0.3
		if k > 0:
			nokta = hedef.position + Vector2(randf_range(-380.0, 380.0), randf_range(-520.0, 520.0))
		nokta = nokta.clamp(alan0 + Vector2(40, 40), alan0 + hedef.ZEMIN_BOYUT - Vector2(40, 40))
		eb.tukuruk_at(position + Vector2(0.0, -14.0), nokta, mermi_hasari)

func ates_et(yon):
	if sprite != null and sprite.has_method("ozel_kare"):
		sprite.ozel_kare("at", 0.35)
	# Bombacı: yay çizen bomba atar, düşeceği yer önceden işaretlenir
	if tur == "bombaci":
		var be = get_parent()
		if be.has_method("yer_hasari") and hedef != null:
			var nokta_b = hedef.position + hedef.velocity * 0.45
			be.yer_hasari(nokta_b, 62.0, mermi_hasari * 1.4, 1.35, "bomba", position + Vector2(0.0, -14.0))
			if be.has_method("ses_cal"):
				be.ses_cal("molotof", -16.0)
		return
	# Tükürük: önce yere yeşil bir çember çıkar, sonra tükürük oraya düşer
	var eb = get_parent()
	if tur == "boss" and eb.has_method("tukuruk_at") and hedef != null:
		# Boss üç (öfkeliyken beş) yere birden tükürür
		var adet_t = 3
		if ofke:
			adet_t = 5
		for k in range(adet_t):
			var nokta = hedef.position + hedef.velocity * 0.3
			if k > 0:
				nokta += Vector2(randf_range(-170.0, 170.0), randf_range(-170.0, 170.0))
			eb.tukuruk_at(position + Vector2(0.0, -14.0), nokta, mermi_hasari)
		return
	if eb.has_method("tukuruk_at") and hedef != null:
		eb.tukuruk_at(position + Vector2(0.0, -14.0), hedef.position + hedef.velocity * 0.3, mermi_hasari)
		return
	var m = MERMI.instantiate()
	m.position = position
	m.yon = yon
	m.dusman_mermisi = true
	m.hiz = 260.0
	m.hasar = mermi_hasari
	get_parent().add_child(m)
