extends CharacterBody2D

const YARI_BOY = 16.0
const ZEMIN_BASLANGIC = Vector2(0, 0)
const ZEMIN_BOYUT = Vector2(1400, 1800)
const MERMI = preload("res://mermi.tscn")
const HASAR_ARASI = 1.0
const SILAH_AZAMI_SEVIYE = 5

# Silahlar (Dengeleme Dokümanı). hasar_sv / hiz_sv / fiyat_sv: Sv.1'den Sv.5'e değerler.
# hiz_sv: saniyede vuruş sayısı. menzil: dokümandaki sayı (oyunda aşağıdaki ölçeklerle çarpılır).
const YAKIN_MENZIL_OLCEGI = 1.15
const ATES_MENZIL_OLCEGI = 2.1
const SILAHLAR = {
	"ingiliz_anahtari": {"ad": "İngiliz Anahtarı", "tur": "yakin", "hasar": 12.0, "bekleme": 1.0, "menzil": 40.0, "fiyat": 22, "renk": Color(0.6, 0.8, 1.0, 0.3),
		"hasar_sv": [12.0, 18.0, 26.0, 38.0, 52.0], "hiz_sv": [1.00, 1.15, 1.30, 1.40, 1.50], "fiyat_sv": [22, 36, 55, 88, 140]},
	"boks_eldiveni": {"ad": "Boks Eldiveni", "tur": "yakin", "hasar": 10.0, "bekleme": 0.5, "menzil": 44.0, "fiyat": 10, "renk": Color(1.0, 0.3, 0.3, 0.3),
		"hasar_sv": [10.0, 17.0, 30.0, 55.0, 84.0], "hiz_sv": [2.0, 2.3, 2.6, 3.0, 3.5], "fiyat_sv": [10, 22, 40, 80, 145]},
	"pala": {"ad": "Satır", "tur": "yakin", "hasar": 15.0, "bekleme": 0.87, "menzil": 46.0, "fiyat": 15, "renk": Color(1.0, 0.7, 0.2, 0.3), "kanama": true,
		"hasar_sv": [15.0, 24.0, 39.0, 60.0, 90.0], "hiz_sv": [1.15, 1.30, 1.45, 1.60, 1.85], "fiyat_sv": [15, 28, 52, 95, 170]},
	"balyoz": {"ad": "Çekiç", "tur": "yakin", "sekil": "balyoz", "hasar": 18.0, "bekleme": 1.17, "menzil": 48.0, "itme": 420.0, "sersem": 0.7, "fiyat": 16, "renk": Color(0.95, 0.85, 0.6, 0.5),
		"hasar_sv": [18.0, 28.0, 45.0, 70.0, 110.0], "hiz_sv": [0.85, 0.95, 1.05, 1.15, 1.30], "fiyat_sv": [16, 32, 58, 105, 185]},
	"bicak": {"ad": "Bıçak", "tur": "yakin", "hasar": 16.0, "bekleme": 0.91, "menzil": 50.0, "fiyat": 15, "renk": Color(0.85, 0.9, 1.0, 0.35),
		"hasar_sv": [16.0, 25.0, 40.0, 62.0, 92.0], "hiz_sv": [1.10, 1.25, 1.40, 1.65, 2.00], "fiyat_sv": [15, 30, 55, 100, 180]},
	"sopa": {"ad": "Beyzbol Sopası", "tur": "yakin", "hasar": 14.0, "bekleme": 1.0, "menzil": 52.0, "fiyat": 12, "renk": Color(1.0, 1.0, 1.0, 0.3),
		"hasar_sv": [14.0, 22.0, 36.0, 64.0, 105.0], "hiz_sv": [1.0, 1.20, 1.35, 1.50, 1.80], "fiyat_sv": [12, 24, 44, 82, 160]},
	"kurek": {"ad": "Kürek", "tur": "yakin", "sekil": "kurek", "hasar": 13.0, "bekleme": 0.95, "menzil": 54.0, "fiyat": 13, "renk": Color(0.75, 0.85, 0.7, 0.35),
		"hasar_sv": [13.0, 21.0, 34.0, 54.0, 86.0], "hiz_sv": [1.05, 1.20, 1.35, 1.50, 1.70], "fiyat_sv": [13, 25, 46, 85, 155]},
	"mizrak": {"ad": "Mızrak", "tur": "yakin", "sekil": "saplama", "hasar": 12.0, "bekleme": 0.9, "menzil": 65.0, "genislik": 14.0, "fiyat": 14, "renk": Color(0.85, 0.93, 1.0, 0.9),
		"hasar_sv": [12.0, 19.0, 31.0, 50.0, 78.0], "hiz_sv": [1.10, 1.25, 1.40, 1.55, 1.75], "fiyat_sv": [14, 27, 49, 90, 165]},
	"alev_makinesi": {"ad": "Alev Silahı", "tur": "menzilli", "hasar": 9.0, "bekleme": 0.22, "menzil": 80.0, "hiz": 330.0, "yayilma": 24.0, "boyut": 7.0, "delici": 2, "yakar": true, "fiyat": 22, "renk": Color(1.0, 0.55, 0.15),
		"hasar_sv": [9.0, 14.0, 21.0, 31.0, 45.0], "hiz_sv": [4.5, 4.8, 5.2, 5.6, 6.2], "fiyat_sv": [22, 42, 74, 130, 230]},
	"pompali": {"ad": "Pompalı", "tur": "menzilli", "hasar": 7.0, "bekleme": 1.1, "menzil": 105.0, "hiz": 560.0, "mermi_sayisi": 4, "yayilma": 32.0, "boyut": 6.0, "fiyat": 18, "renk": Color(1.0, 0.7, 0.3),
		"hasar_sv": [7.0, 11.0, 16.0, 23.0, 32.0], "hiz_sv": [0.9, 1.0, 1.1, 1.2, 1.3], "fiyat_sv": [18, 36, 64, 115, 210]},
	"uzi": {"ad": "Uzi", "tur": "menzilli", "hasar": 6.0, "bekleme": 0.17, "menzil": 120.0, "hiz": 650.0, "yayilma": 10.0, "boyut": 6.0, "fiyat": 17, "renk": Color(1.0, 0.95, 0.5),
		"hasar_sv": [6.0, 9.0, 13.0, 18.0, 26.0], "hiz_sv": [6.0, 6.3, 6.8, 7.4, 8.0], "fiyat_sv": [17, 32, 58, 105, 190]},
	"gatling": {"ad": "Minigun", "tur": "menzilli", "hasar": 7.0, "bekleme": 0.13, "menzil": 135.0, "hiz": 760.0, "yayilma": 8.0, "boyut": 5.0, "fiyat": 24, "renk": Color(1.0, 0.95, 0.6),
		"hasar_sv": [7.0, 10.0, 15.0, 21.0, 30.0], "hiz_sv": [7.5, 8.2, 9.0, 9.8, 11.0], "fiyat_sv": [24, 44, 78, 135, 240]},
	"roketatar": {"ad": "Roketatar", "tur": "menzilli", "hasar": 32.0, "bekleme": 1.8, "menzil": 150.0, "hiz": 380.0, "alan": 75.0, "boyut": 12.0, "fiyat": 26, "renk": Color(1.0, 0.4, 0.1),
		"hasar_sv": [32.0, 48.0, 72.0, 108.0, 155.0], "hiz_sv": [0.55, 0.62, 0.70, 0.78, 0.88], "fiyat_sv": [26, 48, 85, 145, 255]},
	"tabanca": {"ad": "Tabanca", "tur": "menzilli", "hasar": 13.0, "bekleme": 0.55, "menzil": 155.0, "hiz": 600.0, "fiyat": 13, "renk": Color(1.0, 0.9, 0.2),
		"hasar_sv": [13.0, 20.0, 29.0, 45.0, 66.0], "hiz_sv": [1.82, 2.0, 2.2, 2.4, 2.6], "fiyat_sv": [13, 24, 45, 82, 150]},
	"tufek": {"ad": "Makineli Tüfek", "tur": "menzilli", "hasar": 11.0, "bekleme": 0.31, "menzil": 165.0, "hiz": 700.0, "yayilma": 4.0, "fiyat": 18, "renk": Color(0.9, 0.9, 0.6),
		"hasar_sv": [11.0, 17.0, 25.0, 38.0, 56.0], "hiz_sv": [3.2, 3.5, 3.8, 4.1, 4.5], "fiyat_sv": [18, 34, 62, 110, 195]},
	"keskin": {"ad": "Keskin Nişancı", "tur": "menzilli", "hasar": 36.0, "bekleme": 1.5, "menzil": 200.0, "hiz": 800.0, "delici": 3, "boyut": 10.0, "fiyat": 20, "renk": Color(0.5, 0.9, 1.0),
		"hasar_sv": [36.0, 54.0, 80.0, 118.0, 170.0], "hiz_sv": [0.65, 0.72, 0.80, 0.88, 0.98], "fiyat_sv": [20, 38, 70, 125, 225]},
}

const CIZIM = preload("res://cizim.gd")

var hiz = 200.0
const AZAMI_HIZ = 320.0
const TOPLAMA_OLCEGI = 1.5
const AZAMI_ATIS_HIZI = 3.0
const AZAMI_ZIRH_ORANI = 0.4
const AZAMI_KACINMA = 40.0
const KRITIK_CARPANI = 1.5
const AZAMI_CAN_CALMA = 20.0
var can_calma = 0.0
var can_calma_bekleme = 0.0
var yenilenme = 0.0
var toplama_menzili = 48.0
var maks_can = 40.0
var can = 40.0
var zirh_puani = 0.0
var muhendislik = 0.0
var kacinma = 0.0
var kacinma_azami = 40.0
var hasar_bekleme = 0.0
var kirmizi_sure = 0.0
var joy_yon = Vector2.ZERO
var itme_vektor = Vector2.ZERO
# Dengeleme dokümanı değişkenleri
var kritik_sans = 0.0
var kritik_carpani = 1.5
var itme_sansi = 0.0
var alinan_hasar_carpani = 1.0
var malzeme_bonus = 1.0
var alinan_hasar_toplam = 0.0
var dalga_hasar_aldi = false
var son_oldurme_hasari = 0.0
var overclock_seviyesi = 0
var civili_seviyesi = 0
var zehir_seviyesi = 0
var patlayici_seviyesi = 0
var miknatis_seviyesi = 0
var geri_don_seviyesi = 0
var vampir_seviyesi = 0
var sokbotu_seviyesi = 0
var sokbotu_bekleme = 0.0
var agirnamlu_seviyesi = 0
var telsiz_seviyesi = 0
var adrenalin_kalan = 0.0
var adrenalin_bekleme = 0.0
const ZEHIR_SANSI = [0.20, 0.30, 0.40, 0.50]
const ZEHIR_DPS = [6.0, 10.0, 15.0, 22.0]
const PATLAYICI_ORANI = [0.20, 0.30, 0.40, 0.50]
const CIVILI_ZIRH = [4.0, 7.0, 10.0, 14.0]
const CIVILI_YANSIMA = [0.8, 1.1, 1.4, 1.8]
const TESTERE_HASARI = [14.0, 20.0, 28.0, 38.0]
const BUZ_YAVASLATMA = [0.15, 0.22, 0.30, 0.38]
const MIKNATIS_ORANI = [0.5, 0.75, 1.0]

# Silah ayarları
var silahlar = [null, null, null, null, null, null]
var protez_seviyesi = 0
var toz_sayaci = 0.0
var alevtaret_seviyesi = 0
var sifataret_seviyesi = 0
var sadece_yakin = false
var hasar_carpani = 1.0
var atis_carpani = 1.0
var menzil_bonusu = 0.0
var yakin_menzil_bonusu = 0.0
var vurus_yonu = 1.0
var alevler = []

var sprite = null
var yurume_zamani = 0.0

# Market eşyaları: seviyeler
var taret_seviyesi = 0
var taret_sayisi = 0
var taret_hasari = 1.0
var taret_arasi = 1.0
var taret_menzili = 200.0
var taretler = []

var tuzak_seviyesi = 0
var tuzak_arasi = 7.0
var tuzak_hasari = 2.0
var tuzak_sayaci = 0.0
var tuzaklar = []

var siringa_seviyesi = 0
var siringa_arasi = 6.0
var siringa_miktari = 8.0
var siringa_sayaci = 0.0

var kalkan_seviyesi = 0
var kalkan_arasi = 12.0
var kalkan_sayaci = 0.0
var kalkan_hazir = false
var kalkan_puani = 0.0
var kalkan_sessiz = 0.0
var doping_seviyesi = 0
# Karakter özellikleri
var dururken_zirh = 0.0
var menzilli_hasar = 1.0
var malzeme_hasar_orani = 0.0
var alinca_hasar_artisi = 0.0
var esya_indirimi = 0.0
var taret_kume = false
var silah_gizli = false
var yakin_itme = 0.0
var iyilesme_toplam = 0.0
var durbun_seviyesi = 0
var kitap_seviyesi = 0
var statik_seviyesi = 0
const KALKAN_ORANLARI = [0.15, 0.25, 0.35, 0.50]
const STATIK_SANSI = [0.15, 0.22, 0.30, 0.40]
var kalkan_gorseli

var bomba_seviyesi = 0
var bomba_arasi = 8.0
var bomba_hasari = 4.0
var bomba_yaricapi = 95.0
var bomba_sayaci = 0.0
var patlamalar = []

var satir_seviyesi = 0
var yonca_seviyesi = 0
var sans = 0.0
var ayakkabi_seviyesi = 0
var zirh_seviyesi = 0
var canta_seviyesi = 0
var kart_seviyesi = 0
var eldiven_seviyesi = 0
var defib_hak = 0
var adrenalin_seviyesi = 0

var kopek_seviyesi = 0
var kopekler = []

var tel_seviyesi = 0
var tel_sayaci = 0.0

var testere_seviyesi = 0
var testere_acisi = 0.0
var testereler = []
var testere_vurulan = {}

var sprey_seviyesi = 0
var buz_gorseli

var karga_seviyesi = 0
var karga = null
var karga_acisi = 0.0
var karga_durum = "ara"
var karga_hedef = null
var karga_bekleme = 0.0

var kanli_seviyesi = 0

var isinma_seviyesi = 0
var isinma_zamani = 0.0

var mayin_seviyesi = 0
var mayin_arasi = 8.0
var mayin_hasari = 14.0
var mayin_yaricapi = 85.0
var mayin_sayaci = 0.0
var mayinlar = []

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	add_to_group("oyuncu")
	kalkan_gorseli = KalkanCizim.new()
	kalkan_gorseli.visible = false
	kalkan_gorseli.z_index = 3
	add_child(kalkan_gorseli)
	buz_gorseli = SpreyBulutu.new()
	buz_gorseli.visible = false
	buz_gorseli.z_index = -1
	add_child(buz_gorseli)

# --- Görünüm ---

func gorunum_olustur(id):
	var c = CIZIM.new()
	c.id = id
	return c

func gorunum_ayarla(id):
	# Eski kare görünümlerini gizle (efekt kareleri hariç)
	for c in get_children():
		if c is ColorRect and c != kalkan_gorseli and c != buz_gorseli:
			c.visible = false
	if sprite != null:
		sprite.queue_free()
	sprite = gorunum_olustur(id)
	sprite.scale = Vector2(0.68, 0.68)
	add_child(sprite)

func hasar_al(miktar, kaynak = null):
	if hasar_bekleme > 0.0:
		return
	hasar_bekleme = HASAR_ARASI
	var ebeveyn = get_parent()
	if randf() * 100.0 < minf(kacinma, kacinma_azami):
		hasar_bekleme = 0.3
		if ebeveyn.has_method("metin_goster"):
			ebeveyn.metin_goster(position, "KAÇTI", Color(0.8, 0.9, 1.0))
		return
	var net = max(1.0, miktar * (1.0 - zirh_orani()) * alinan_hasar_carpani)
	kalkan_sessiz = 0.0
	# Kalkan hasarı önce kendi üzerine alır, taşan kısım cana gider
	if kalkan_puani > 0.0:
		var emilen = minf(kalkan_puani, net)
		kalkan_puani -= emilen
		net -= emilen
		if ebeveyn.has_method("metin_goster"):
			ebeveyn.metin_goster(position, "KALKAN", Color(0.5, 0.8, 1.0))
		if net <= 0.0:
			return
	can -= net
	alinan_hasar_toplam += net
	dalga_hasar_aldi = true
	if alinca_hasar_artisi > 0.0:
		hasar_carpani += alinca_hasar_artisi
	# Çivili Zırh: temas eden düşmana zırhının bir kısmını geri yansıtır
	if civili_seviyesi > 0 and kaynak != null and is_instance_valid(kaynak) and not kaynak.oldu:
		kaynak.hasar_al(maxf(1.0, zirh_puani * CIVILI_YANSIMA[mini(civili_seviyesi, 4) - 1]), false, true)
	sok_dalgasi()
	kirmizi_sure = HASAR_ARASI
	if ebeveyn.has_method("oyuncu_vuruldu"):
		ebeveyn.oyuncu_vuruldu(position, net)

# Can çalma (Brotato gibi): her isabette %can_calma ihtimalle 1 can. En fazla saniyede 10 can.
func can_calma_uygula():
	var oran = can_calma
	if adrenalin_kalan > 0.0:
		oran += 5.0
	oran = minf(oran, AZAMI_CAN_CALMA)
	if oran <= 0.0 or can_calma_bekleme > 0.0:
		return
	if randf() * 100.0 < oran:
		can = min(can + 1.0, maks_can)
		can_calma_bekleme = 0.1

# Şok Dalgası Botu: hasar alınca etrafındakileri iter ve hasar verir
func sok_dalgasi():
	if sokbotu_seviyesi <= 0 or sokbotu_bekleme > 0.0:
		return
	sokbotu_bekleme = 4.0 - float(sokbotu_seviyesi - 1)
	var h = 20.0 + maxf(0.0, zirh_puani) * 1.5
	var eb = get_parent()
	for z in get_tree().get_nodes_in_group("dusman"):
		if z.oldu:
			continue
		if position.distance_to(z.position) < 130.0 + z.vurulma_yaricapi:
			z.hasar_al(h, false, true)
			z.geri_it((z.position - position).normalized(), 520.0)
	if eb.has_method("efekt_goster"):
		eb.efekt_goster(position, 130.0, Color(0.5, 0.8, 1.0, 0.45))
	if eb.has_method("sars"):
		eb.sars(2.0)

# Defibrilatör: ölünce bir hak harcayıp canın yarısıyla dirilir
func diril():
	if defib_hak <= 0:
		return false
	defib_hak -= 1
	can = maks_can * 0.5
	hasar_bekleme = 2.0
	kirmizi_sure = 0.0
	var ebeveyn = get_parent()
	if ebeveyn.has_method("metin_goster"):
		ebeveyn.metin_goster(position, "DİRİLDİN!", Color(1.0, 0.9, 0.4), 24)
	if ebeveyn.has_method("sars"):
		ebeveyn.sars(8.0)
	return true

# --- Hesaplanan değerler ---

# Düşman saldırıları oyuncuyu geri iter
func it(yon, guc):
	itme_vektor = yon * guc

func zirh_orani():
	# Her 5 zırh %1 hasar azaltır (en fazla %40); eksi zırh fazla hasar yedirir
	var zp = zirh_puani
	if velocity.length() < 10.0:
		zp += dururken_zirh
	return clampf(zp / 5.0 / 100.0 + 0.1 * zirh_seviyesi, -0.5, AZAMI_ZIRH_ORANI)

func kritik_orani():
	return clamp(kritik_sans, 0.0, 0.9)

func parca_carpani():
	return 1.0 + 0.12 * canta_seviyesi

func adrenalin_aktif():
	return adrenalin_kalan > 0.0

func adrenalin_bonusu():
	return 0.25

func etkin_hiz():
	if adrenalin_aktif():
		return minf(AZAMI_HIZ, hiz * (1.0 + adrenalin_bonusu()))
	return minf(AZAMI_HIZ, hiz)

# Adrenalin İğnesi: canın %35'in altına inince kısa süre hız, atış hızı ve can çalma verir
func adrenalin_isle(delta):
	if adrenalin_kalan > 0.0:
		adrenalin_kalan -= delta
	if adrenalin_bekleme > 0.0:
		adrenalin_bekleme -= delta
	if sokbotu_bekleme > 0.0:
		sokbotu_bekleme -= delta
	if adrenalin_seviyesi > 0 and adrenalin_kalan <= 0.0 and adrenalin_bekleme <= 0.0 and can < maks_can * 0.35:
		adrenalin_kalan = 5.0 + 2.5 * float(adrenalin_seviyesi - 1)
		adrenalin_bekleme = 15.0 - 3.0 * float(adrenalin_seviyesi - 1)
		var eb = get_parent()
		if eb.has_method("metin_goster"):
			eb.metin_goster(position, "ADRENALİN!", Color(1.0, 0.6, 0.3), 22)

# --- Silah slotları ---

func silah_ver(slot, id, seviye = 1):
	silahlar[slot] = {"id": id, "seviye": seviye, "sayac": 0.0}

# Aynı silahtan, aynı seviyede (ve en yüksek olmayan) slot varsa onu döndürür
func esles_slot(id, seviye):
	if seviye >= SILAH_AZAMI_SEVIYE:
		return -1
	for i in range(silahlar.size()):
		var d = silahlar[i]
		if d != null and d["id"] == id and d["seviye"] == seviye:
			return i
	return -1

# Slottaki silahı bir seviye yükseltir
func silah_birlestir(slot):
	# Sadece seçilen birleşir; zincirleme birleşme yok
	var d = silahlar[slot]
	d["seviye"] += 1

func silah_slotu(id):
	for i in range(silahlar.size()):
		if silahlar[i] != null and silahlar[i]["id"] == id:
			return i
	return -1

func bos_slot():
	for i in range(silahlar.size()):
		if silahlar[i] == null:
			return i
	return -1

func silah_hasari(d, gecici = true):
	var s = SILAHLAR[d["id"]]
	var carpan = hasar_carpani
	if kanli_seviyesi > 0:
		carpan += can_calma * 0.02
	if gecici and isinma_seviyesi > 0:
		carpan += isinma_bonusu()
	if s["tur"] != "yakin":
		carpan *= menzilli_hasar
	if malzeme_hasar_orani > 0.0:
		carpan += floorf(float(get_parent().malzeme) / 30.0) * malzeme_hasar_orani
	return s["hasar_sv"][d["seviye"] - 1] * carpan

# Birleşebilecek başka bir slot (aynı silah, aynı seviye, en yüksek seviye değil); yoksa -1
func birlesme_ortagi(slot):
	var d = silahlar[slot]
	if d == null or d["seviye"] >= SILAH_AZAMI_SEVIYE:
		return -1
	for i in range(silahlar.size()):
		if i != slot and silahlar[i] != null and silahlar[i]["id"] == d["id"] and silahlar[i]["seviye"] == d["seviye"]:
			return i
	return -1

# Elle birleştirme: ortak silah harcanır, silah bir seviye yükselir
func elle_birlestir(slot):
	var ortak = birlesme_ortagi(slot)
	if ortak < 0:
		return false
	silahlar[ortak] = null
	silah_birlestir(slot)
	return true

func anahtar_sayisi():
	var n = 0
	for d in silahlar:
		if d != null and d["id"] == "ingiliz_anahtari":
			n += 1
	return n

# En yüksek seviyeli anahtara göre taret hasarı çarpanı (Sv.1 = 1.0)
func anahtar_carpani():
	var en = 1.0
	for d in silahlar:
		if d != null and d["id"] == "ingiliz_anahtari":
			en = maxf(en, SILAHLAR["ingiliz_anahtari"]["hasar_sv"][d["seviye"] - 1] / SILAHLAR["ingiliz_anahtari"]["hasar_sv"][0])
	return en

func silah_sinifi(id):
	if SILAHLAR[id]["tur"] == "yakin":
		return "yakin"
	return "ates"

func sinif_bonusu(_id):
	return 0.0

# Isınma Motoru: başta hasar düşük, dalga boyunca her 5 saniyede artar
func isinma_bonusu():
	var adim = minf(floorf(isinma_zamani / 5.0), 12.0)
	return -0.12 + 0.03 * float(isinma_seviyesi) * adim

func silah_beklemesi(d):
	var s = SILAHLAR[d["id"]]
	var atis = atis_carpani
	if adrenalin_aktif():
		atis += 0.25
	var vurus = float(s["hiz_sv"][d["seviye"] - 1]) * clampf(atis, 0.2, AZAMI_ATIS_HIZI)
	return maxf(0.05, 1.0 / vurus)

func silah_menzili(d):
	var s = SILAHLAR[d["id"]]
	# Menzil bonusları (Göz, Dürbün, Boksör) dokümandaki birimdedir; silah türüne göre ölçeklenir
	var birim = maxf(10.0, s["menzil"] + menzil_bonusu)
	if s["tur"] == "yakin":
		return birim * YAKIN_MENZIL_OLCEGI
	return birim * ATES_MENZIL_OLCEGI

func silah_bilgi_metni(id, seviye):
	var d = {"id": id, "seviye": seviye}
	var s = SILAHLAR[id]
	var t = "Hasar %.1f" % silah_hasari(d, false)
	if s.get("mermi_sayisi", 1) > 1:
		t += " x%d" % s["mermi_sayisi"]
	t += "  |  %.1f /sn" % (1.0 / silah_beklemesi(d))
	t += "  |  Menzil %d" % int(silah_menzili(d))
	if s.get("sekil", "") == "sok":
		t += "  |  Zincir %d" % (3 + seviye - 1)
	if s.get("yakar", false):
		t += "  |  Yakar"
	if s.get("kanama", false):
		t += "  |  Kanatır"
	if s.get("sersem", 0.0) > 0.0:
		t += "  |  Sersemletir"
	if s.get("alev", false):
		t += "  |  Yanar"
	elif s.get("alan", 0.0) > 0.0:
		t += "  |  Alan"
	if s.get("delici", 0) > 0:
		t += "  |  Delici"
	return t

# Kritik vuruş zarı: [hasar, kritik_mi] döndürür
func hasar_zarla(d):
	var h = silah_hasari(d)
	if randf() < kritik_orani():
		return [h * kritik_carpani, true]
	return [h, false]

# --- Market eşyalarını yükseltme ---

# Taret: her alışta bir taret daha. Her dalga başında haritada rastgele bir yere kurulur
func taret_yukselt():
	taret_seviyesi += 1
	taret_sayisi = taret_seviyesi
	taret_menzili = 260.0
	taret_arasi = 1.0 / 1.5

func overclock_yukselt():
	overclock_seviyesi += 1
	muhendislik += 3.0

func civili_yukselt():
	civili_seviyesi += 1
	var onceki = 0.0
	if civili_seviyesi > 1:
		onceki = CIVILI_ZIRH[mini(civili_seviyesi - 1, 4) - 1]
	zirh_puani += CIVILI_ZIRH[mini(civili_seviyesi, 4) - 1] - onceki

func zehir_yukselt():
	zehir_seviyesi += 1

func patlayici_yukselt():
	patlayici_seviyesi += 1

func miknatis_yukselt():
	miknatis_seviyesi += 1
	toplama_menzili += 20.0

func geri_don_yukselt():
	geri_don_seviyesi += 1

func vampir_yukselt():
	vampir_seviyesi += 1
	can_calma += 2.0
	maks_can = maxf(1.0, maks_can - 3.0)
	can = minf(can, maks_can)

func sokbotu_yukselt():
	sokbotu_seviyesi += 1

func agirnamlu_yukselt():
	agirnamlu_seviyesi += 1
	kritik_sans += 0.08
	kritik_carpani += 0.15
	atis_carpani -= 0.04

func telsiz_yukselt():
	telsiz_seviyesi += 1

# Silah vuruşu etkileri: zehir, patlayıcı mermi, kanama, sersemletme
func vurus_etkisi(z, h, kritik, s = {}):
	if z == null or not is_instance_valid(z) or z.oldu:
		return
	if zehir_seviyesi > 0 and randf() < ZEHIR_SANSI[mini(zehir_seviyesi, 4) - 1]:
		z.dot_ekle("zehir", 3.0, ZEHIR_DPS[mini(zehir_seviyesi, 4) - 1])
	if s.get("kanama", false):
		z.dot_ekle("kanama", 3.0, maxf(1.0, h * 0.25))
	if s.get("sersem", 0.0) > 0.0:
		z.sersem_ver(s["sersem"])
	if kritik and patlayici_seviyesi > 0:
		var pd = h * PATLAYICI_ORANI[mini(patlayici_seviyesi, 4) - 1]
		var eb = get_parent()
		if eb.has_method("efekt_goster"):
			eb.efekt_goster(z.position, 70.0, Color(1.0, 0.6, 0.2, 0.45))
		for d in get_tree().get_nodes_in_group("dusman"):
			if d == z or d.oldu:
				continue
			if z.position.distance_to(d.position) < 70.0 + d.vurulma_yaricapi:
				d.hasar_al(pd, false, true)

func tuzak_yukselt():
	tuzak_seviyesi += 1
	tuzak_arasi = max(2.0, 7.0 * pow(0.8, tuzak_seviyesi - 1))
	tuzak_hasari = 2.0 + 0.5 * (tuzak_seviyesi - 1)

func siringa_yukselt():
	siringa_seviyesi += 1
	siringa_arasi = max(2.5, 6.0 * pow(0.85, siringa_seviyesi - 1))
	siringa_miktari = 8.0 + 2.0 * (siringa_seviyesi - 1)

func kalkan_azami():
	if kalkan_seviyesi <= 0:
		return 0.0
	return maks_can * KALKAN_ORANLARI[mini(kalkan_seviyesi, KALKAN_ORANLARI.size()) - 1]

func kalkan_yukselt():
	kalkan_seviyesi += 1
	kalkan_puani = kalkan_azami()
	kalkan_sessiz = 0.0

func bomba_yukselt():
	bomba_seviyesi += 1
	bomba_arasi = max(3.0, 8.0 * pow(0.85, bomba_seviyesi - 1))
	bomba_hasari = 4.0 + 1.0 * (bomba_seviyesi - 1)

func satir_yukselt():
	satir_seviyesi += 1

func yonca_yukselt():
	yonca_seviyesi += 1
	sans += 20.0
	kacinma += 2.0

func doping_yukselt():
	doping_seviyesi += 1
	hasar_carpani += 0.06
	maks_can = maxf(1.0, maks_can - 2.0)
	can = minf(can, maks_can)

func durbun_yukselt():
	durbun_seviyesi += 1
	menzil_bonusu += 8.0

func kitap_yukselt():
	kitap_seviyesi += 1
	muhendislik += 2.0

func statik_yukselt():
	statik_seviyesi += 1

# Zombi ölünce şansa bağlı olarak yakındaki başka bir zombiye elektrik çarpar
func statik_zincir(konum):
	if statik_seviyesi <= 0:
		return
	if randf() >= STATIK_SANSI[mini(statik_seviyesi, STATIK_SANSI.size()) - 1]:
		return
	var hedef = null
	var en_kisa = 170.0
	for d in get_tree().get_nodes_in_group("dusman"):
		if d.oldu:
			continue
		var u = konum.distance_to(d.position)
		if u < en_kisa:
			en_kisa = u
			hedef = d
	if hedef == null:
		return
	var cizgi = Line2D.new()
	cizgi.width = 3.0
	cizgi.default_color = Color(0.6, 0.85, 1.0)
	cizgi.z_index = 6
	var yon = hedef.position - konum
	var yan = yon.orthogonal().normalized() * randf_range(-8.0, 8.0)
	cizgi.points = PackedVector2Array([konum, konum + yon * 0.5 + yan, hedef.position])
	get_parent().add_child(cizgi)
	var tw = cizgi.create_tween()
	tw.tween_property(cizgi, "modulate:a", 0.0, 0.2)
	tw.tween_callback(cizgi.queue_free)
	hedef.hasar_al(maxf(1.0, float(get_parent().son_oldurme_hasari) * 0.4), false, true)

func ayakkabi_yukselt():
	ayakkabi_seviyesi += 1
	hiz *= 1.08

func yelek_yukselt():
	zirh_seviyesi += 1

func kopek_yukselt():
	kopek_seviyesi += 1

func tel_yukselt():
	tel_seviyesi += 1

func testere_yukselt():
	testere_seviyesi += 1

func sprey_yukselt():
	sprey_seviyesi += 1
	buz_gorseli.visible = true

func adrenalin_yukselt():
	adrenalin_seviyesi += 1

func defib_ekle():
	defib_hak += 1

func canta_yukselt():
	canta_seviyesi += 1
	toplama_menzili += 10.0

func kart_yukselt():
	kart_seviyesi += 1

func karga_yukselt():
	karga_seviyesi += 1

func kanli_yukselt():
	kanli_seviyesi += 1
	can_calma += 4.0

func isinma_yukselt():
	isinma_seviyesi += 1

func protez_yukselt():
	protez_seviyesi += 1
	silahlar.append(null)

func alevtaret_yukselt():
	alevtaret_seviyesi += 1

func sifataret_yukselt():
	sifataret_seviyesi += 1

func alev_sayisi():
	if alevtaret_seviyesi <= 0:
		return 0
	return 1 + int(alevtaret_seviyesi >= 4)

func sifa_sayisi():
	if sifataret_seviyesi <= 0:
		return 0
	return 1 + int(sifataret_seviyesi >= 5)

func alev_menzili():
	return 150.0 + 10.0 * float(alevtaret_seviyesi)

func alev_hasari():
	return 0.5 + 0.2 * float(alevtaret_seviyesi)

func sifa_araligi():
	return maxf(3.0, 7.5 - 0.8 * float(sifataret_seviyesi))

# Şifa topu sadece taretin yakınındayken atılır
func sifa_menzili():
	return 190.0 + 12.0 * float(sifataret_seviyesi)

func sifa_miktari():
	return 4.0 + 2.0 * float(sifataret_seviyesi)

func mayin_yukselt():
	mayin_seviyesi += 1

func eldiven_yukselt():
	eldiven_seviyesi += 1

func _physics_process(delta):
	var yon = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		yon.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		yon.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		yon.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		yon.x += 1

	# Joystick varsa onu, yoksa klavyeyi kullan
	var hareket = yon.normalized()
	if joy_yon.length() > 0.0:
		hareket = joy_yon
	velocity = hareket * etkin_hiz() + itme_vektor
	itme_vektor = itme_vektor.move_toward(Vector2.ZERO, 1400.0 * delta)
	move_and_slide()

	# Koşarken ayak altından toz kalkar
	toz_sayaci -= delta
	if velocity.length() > 60.0 and toz_sayaci <= 0.0:
		toz_sayaci = 0.15
		var toz = TozBulutu.new()
		toz.position = position + Vector2(randf_range(-6.0, 6.0), 14.0)
		get_parent().add_child(toz)

	# Yürüme animasyonu ve bakış yönü Cizim betiğinde yapılır
	if sprite != null:
		if hareket.x < -0.1:
			sprite.yon_x = -1.0
		elif hareket.x > 0.1:
			sprite.yon_x = 1.0
		sprite.hareket_orani = velocity.length() / 250.0
		# Adrenalin açıkken karakter turuncumsu parlar
		if adrenalin_aktif():
			sprite.self_modulate = Color(1.0, 0.8, 0.55)
		else:
			sprite.self_modulate = Color(1, 1, 1)

	# Karakterin zeminden dışarı çıkmasını engelle
	position = position.clamp(
		ZEMIN_BASLANGIC + Vector2(YARI_BOY, YARI_BOY),
		ZEMIN_BASLANGIC + ZEMIN_BOYUT - Vector2(YARI_BOY, YARI_BOY)
	)

	# Yakın düşman temasında hasar al
	if hasar_bekleme > 0.0:
		hasar_bekleme -= delta
	for d in get_tree().get_nodes_in_group("dusman"):
		if position.distance_to(d.position) < d.temas_mesafesi:
			hasar_al(d.temas_hasari, d)
			break

	# Gerçek hasar alınca karakter kısa süre kırmızımsı görünür
	if kirmizi_sure > 0.0:
		kirmizi_sure -= delta
		modulate = Color(1, 0.4, 0.4)
	else:
		modulate = Color(1, 1, 1)

	if can_calma_bekleme > 0.0:
		can_calma_bekleme -= delta
	# Kanlı Eldiven: güç bedeli olarak sürekli can kaybı
	if kanli_seviyesi > 0:
		can = max(0.0, can - 0.35 * float(kanli_seviyesi) * delta)
	isinma_zamani += delta
	# Can yenilenmesi (mide)
	if yenilenme > 0.0:
		var once_can = can
		can = min(can + yenilenme * delta, maks_can)
		iyilesme_toplam += can - once_can

	adrenalin_isle(delta)
	silahlari_isle(delta)
	silah_gorunumu_guncelle(delta)
	alevleri_isle(delta)
	taretleri_isle(delta)

	if tuzak_seviyesi > 0:
		tuzak_sayaci += delta
		if tuzak_sayaci >= tuzak_arasi:
			tuzak_sayaci = 0.0
			tuzak_birak()
	tuzaklari_isle(delta)

	siringa_isle(delta)
	kalkan_isle(delta)
	bomba_isle(delta)
	tel_isle(delta)
	testereleri_isle(delta)
	sprey_isle()
	kopekleri_isle(delta)
	kargayi_isle(delta)
	mayin_isle(delta)

func en_yakin_dusman(nokta = null, en_uzak = 1000000.0):
	if nokta == null:
		nokta = position
	var en_yakin = null
	var en_kisa = en_uzak
	for d in get_tree().get_nodes_in_group("dusman"):
		var uzaklik = nokta.distance_to(d.position)
		if uzaklik < en_kisa:
			en_kisa = uzaklik
			en_yakin = d
	return en_yakin

# --- Silahlar ---

func silahlari_isle(delta):
	for d in silahlar:
		if d == null:
			continue
		var s = SILAHLAR[d["id"]]
		var bekleme = silah_beklemesi(d)
		d["sayac"] = min(d["sayac"] + delta, bekleme)
		if d["sayac"] < bekleme:
			continue
		var menzil = silah_menzili(d)
		if s["tur"] == "yakin":
			if s.get("sekil", "") == "saplama":
				saplama_vur(d, s, menzil)
			else:
				yakin_vur(d, s, menzil)
		else:
			# Sadece menzil içindeki en yakın düşmana ateş eder
			var hedef = en_yakin_dusman(position, menzil)
			if hedef != null:
				d["sayac"] = 0.0
				d["tepki"] = 1.0
				silah_sesi(d["id"])
				if s.get("sekil", "") == "sok":
					sok_vur(d, s, hedef)
				elif s.get("alev", false):
					molotof_at(hedef.position, d, s)
				else:
					mermi_at(d, s, hedef, menzil)

# Silahlar en yakın düşmana döner; düşman yoksa baktığın yöne bakar
func silah_gorunumu_guncelle(delta):
	if sprite == null:
		return
	if silah_gizli:
		sprite.silahlar = []
		return
	var liste = []
	for i in range(silahlar.size()):
		var d = silahlar[i]
		if d == null:
			continue
		# Silah sadece kendi menzilindeki düşmana döner; yoksa dinlenme konumuna döner
		var hedef = en_yakin_dusman(position, silah_menzili(d) + 30.0)
		var hedef_aci = 0.0
		if hedef != null:
			hedef_aci = (hedef.position - position).angle()
		elif sprite.bakis < 0.0:
			hedef_aci = PI
		d["aci"] = lerp_angle(d.get("aci", hedef_aci), hedef_aci, min(1.0, delta * 16.0))
		d["tepki"] = max(0.0, d.get("tepki", 0.0) - delta * 6.0)
		liste.append({"id": d["id"], "aci": d["aci"], "tepki": d["tepki"], "yon": d.get("yon", 1.0), "slot": i})
	sprite.silahlar = liste

func silah_sesi(id):
	var ebeveyn = get_parent()
	if ebeveyn.has_method("silah_sesi_cal"):
		ebeveyn.silah_sesi_cal(id)

# Yere konan yuvarlak alan (molotof alevi gibi)
func daire_alani(yaricap, renk):
	var p = Polygon2D.new()
	var noktalar = PackedVector2Array()
	for i in range(28):
		var a = TAU * float(i) / 28.0
		noktalar.append(Vector2(cos(a), sin(a)) * yaricap)
	p.polygon = noktalar
	p.color = renk
	p.z_index = -1
	return p

func yakin_vur(d, s, menzil):
	var vurulanlar = []
	for z in get_tree().get_nodes_in_group("dusman"):
		if position.distance_to(z.position) < menzil + z.vurulma_yaricapi:
			vurulanlar.append(z)
	if vurulanlar.is_empty():
		return
	d["sayac"] = 0.0
	d["tepki"] = 1.0
	d["yon"] = -d.get("yon", 1.0)
	silah_sesi(d["id"])
	for z in vurulanlar:
		var r = hasar_zarla(d)
		z.hasar_al(r[0], r[1])
		can_calma_uygula()
		vurus_etkisi(z, r[0], r[1], s)
		if s.get("sekil", "") == "tirpan" and z.oldu and randf() < 0.3:
			var tb = get_parent()
			if tb.has_method("xp_dusur"):
				tb.xp_dusur(z.position, 1, false)
		var itme = s.get("itme", 0.0)
		if itme > 0.0:
			z.geri_it((z.position - position).normalized(), itme)
		elif itme_sansi > 0.0 and randf() < itme_sansi:
			z.geri_it((z.position - position).normalized(), 300.0)
	var yakin_hedef = vurulanlar[0]
	for z in vurulanlar:
		if position.distance_to(z.position) < position.distance_to(yakin_hedef.position):
			yakin_hedef = z
	var bakis = (yakin_hedef.position - position).angle()
	if s.get("sekil", "") == "balyoz" or s.get("sekil", "") == "kurek":
		var eb = get_parent()
		if eb.has_method("efekt_goster"):
			eb.efekt_goster(position, menzil, s["renk"])
		if eb.has_method("sars"):
			eb.sars(4.0)
	else:
		kesik_izi_ciz(menzil, s["renk"], bakis)
	var sayi = 0
	for z in vurulanlar:
		if sayi >= 8:
			break
		parlama_ciz(z.position)
		sayi += 1

# Şok Tabancası: şimşek en yakın zombiye çarpar, yakındaki zombilere zıplar ve yavaşlatır
func sok_vur(d, _s, hedef):
	d["sayac"] = 0.0
	d["tepki"] = 1.0
	var zincir = 3 + (d["seviye"] - 1)
	var vurulan = []
	var noktalar = [position + Vector2(0, -8)]
	var simdiki = hedef
	for _i in range(zincir):
		if simdiki == null:
			break
		var r = hasar_zarla(d)
		simdiki.hasar_al(r[0], r[1])
		simdiki.yavas_sure = 1.2
		simdiki.yavas_carpani = 0.5
		vurulan.append(simdiki)
		noktalar.append(simdiki.position)
		var sonraki = null
		var en_az = 140.0
		for z in get_tree().get_nodes_in_group("dusman"):
			if z.oldu or vurulan.has(z):
				continue
			var m = simdiki.position.distance_to(z.position)
			if m < en_az:
				en_az = m
				sonraki = z
		simdiki = sonraki
	can_calma_uygula()
	var c = SokCizim.new()
	c.noktalar = noktalar
	get_parent().add_child(c)
	for z in vurulan:
		parlama_ciz(z.position)

# Mızrak: en yakın zombiye doğru önündeki çizgideki herkese saplar
func saplama_vur(d, s, menzil):
	var hedef = en_yakin_dusman(position, menzil + 10.0)
	if hedef == null:
		return
	var yon = (hedef.position - position).normalized()
	var yan_yon = yon.orthogonal()
	var genislik = s.get("genislik", 14.0)
	var vurulanlar = []
	for z in get_tree().get_nodes_in_group("dusman"):
		var fark = z.position - position
		var ileri = fark.dot(yon)
		if ileri < -10.0 or ileri > menzil + z.vurulma_yaricapi:
			continue
		if absf(fark.dot(yan_yon)) < genislik + z.vurulma_yaricapi:
			vurulanlar.append(z)
	if vurulanlar.is_empty():
		return
	d["sayac"] = 0.0
	d["tepki"] = 1.0
	silah_sesi(d["id"])
	var sayi = 0
	for z in vurulanlar:
		var r = hasar_zarla(d)
		z.hasar_al(r[0], r[1])
		can_calma_uygula()
		vurus_etkisi(z, r[0], r[1], s)
		if itme_sansi > 0.0 and randf() < itme_sansi:
			z.geri_it(yon, 300.0)
		if sayi < 8:
			parlama_ciz(z.position)
			sayi += 1
	saplama_izi_ciz(menzil, s["renk"], yon.angle())

func saplama_izi_ciz(uzunluk, renk, aci):
	var iz = Polygon2D.new()
	iz.polygon = PackedVector2Array([Vector2(0, -3), Vector2(uzunluk * 0.8, -4), Vector2(uzunluk + 12.0, 0), Vector2(uzunluk * 0.8, 4), Vector2(0, 3)])
	iz.color = Color(renk.r, renk.g, renk.b, 0.85)
	iz.z_index = 5
	iz.rotation = aci
	iz.scale = Vector2(0.5, 1.0)
	add_child(iz)
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(iz, "scale:x", 1.0, 0.06)
	tw.tween_property(iz, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(iz.queue_free)

# Yakın dövüş vuruşu: oyuncunun etrafında süpürülüp sönen yay şeklinde iz
func kesik_izi_ciz(menzil, renk, bakis):
	var iz = Polygon2D.new()
	var noktalar = PackedVector2Array()
	var parca = 14
	var yari_aci = 1.0
	for i in range(parca + 1):
		var t = -1.0 + 2.0 * float(i) / float(parca)
		noktalar.append(Vector2(cos(t * yari_aci), sin(t * yari_aci)) * menzil)
	for i in range(parca, -1, -1):
		var t = -1.0 + 2.0 * float(i) / float(parca)
		var ic = menzil - menzil * 0.45 * (1.0 - t * t)
		noktalar.append(Vector2(cos(t * yari_aci), sin(t * yari_aci)) * ic)
	iz.polygon = noktalar
	iz.color = Color(renk.r, renk.g, renk.b, 0.8)
	iz.z_index = 5
	var baslangic = bakis - 1.4 * vurus_yonu
	var bitis = bakis + 1.4 * vurus_yonu
	iz.rotation = baslangic
	add_child(iz)
	vurus_yonu = -vurus_yonu
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(iz, "rotation", bitis, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(iz, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(iz.queue_free)

# Vurulan düşmanın üstünde kısa bir parlama
func parlama_ciz(konum):
	var p = ColorRect.new()
	p.color = Color(1, 1, 1, 0.9)
	p.size = Vector2(10, 10)
	p.pivot_offset = Vector2(5, 5)
	p.position = konum - Vector2(5, 5)
	p.rotation = randf() * 3.14
	p.z_index = 6
	get_parent().add_child(p)
	var tw = p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "scale", Vector2(2.2, 2.2), 0.12)
	tw.tween_property(p, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(p.queue_free)

func mermi_at(d, s, hedef, menzil):
	var yon = (hedef.position - position).normalized()
	var adet = s.get("mermi_sayisi", 1)
	var yayilma = deg_to_rad(s.get("yayilma", 0.0))
	for k in range(adet):
		var aci = 0.0
		if adet > 1:
			aci = lerp(-yayilma / 2.0, yayilma / 2.0, float(k) / float(adet - 1))
		else:
			aci = randf_range(-yayilma / 2.0, yayilma / 2.0)
		var r = hasar_zarla(d)
		var m = MERMI.instantiate()
		m.position = position
		m.yon = yon.rotated(aci)
		m.hasar = r[0]
		m.kritik = r[1]
		m.hiz = s["hiz"]
		m.menzil = menzil
		m.delici = s.get("delici", 0)
		m.alan = s.get("alan", 0.0)
		m.renk = s["renk"]
		m.boyut = s.get("boyut", 8.0)
		m.stil = d["id"]
		m.yakar = s.get("yakar", false)
		m.delici_azalma = s.get("delici_azalma", 0.0)
		get_parent().add_child(m)

func molotof_at(konum, d, s):
	var yaricap = s["alan"]
	var r = daire_alani(yaricap, s["renk"])
	r.position = konum
	get_parent().add_child(r)
	alevler.append({"dugum": r, "omur": 3.0, "tik": 0.0, "konum": konum, "yaricap": yaricap, "hasar": silah_hasari(d)})

func alevleri_isle(delta):
	for i in range(alevler.size() - 1, -1, -1):
		var a = alevler[i]
		a["omur"] -= delta
		a["tik"] -= delta
		if a["tik"] <= 0.0:
			a["tik"] = 0.4
			for z in get_tree().get_nodes_in_group("dusman"):
				if a["konum"].distance_to(z.position) < a["yaricap"] + z.vurulma_yaricapi:
					z.hasar_al(a["hasar"])
		if a["omur"] <= 0.0:
			a["dugum"].queue_free()
			alevler.remove_at(i)

# --- Şırınga ---

func siringa_isle(delta):
	if siringa_seviyesi <= 0:
		return
	siringa_sayaci = min(siringa_sayaci + delta, siringa_arasi)
	# Süre dolsa bile can doluysa bekler, can azalınca hemen iğne yapar
	if siringa_sayaci >= siringa_arasi and can < maks_can:
		siringa_sayaci = 0.0
		var iyilesme = min(siringa_miktari, maks_can - can)
		can += iyilesme
		var ebeveyn = get_parent()
		if ebeveyn.has_method("metin_goster"):
			ebeveyn.metin_goster(position, "+" + str(int(round(iyilesme))), Color(0.4, 1.0, 0.5))

# --- Kalkan ---

func kalkan_isle(delta):
	if kalkan_seviyesi > 0:
		var azami = kalkan_azami()
		kalkan_puani = minf(kalkan_puani, azami)
		kalkan_sessiz += delta
		if kalkan_puani < azami and kalkan_sessiz >= 5.0:
			kalkan_puani = azami
	kalkan_gorseli.visible = kalkan_puani > 0.0

# --- El bombası ---

func bomba_isle(delta):
	patlamalari_isle(delta)
	if bomba_seviyesi <= 0:
		return
	bomba_sayaci += delta
	if bomba_sayaci < bomba_arasi:
		return
	var hedef = en_yakin_dusman(position, 450.0)
	if hedef == null:
		return
	bomba_sayaci = 0.0
	bomba_patlat(hedef.position)

func bomba_patlat(konum):
	var ebeveyn_efekt = get_parent()
	if ebeveyn_efekt.has_method("efekt_goster"):
		ebeveyn_efekt.efekt_goster(konum, bomba_yaricapi, Color(1.0, 0.55, 0.1, 0.5))
	if ebeveyn_efekt.has_method("ses_cal"):
		ebeveyn_efekt.ses_cal("patlama", -6.0)
	for d in get_tree().get_nodes_in_group("dusman"):
		if konum.distance_to(d.position) < bomba_yaricapi + d.vurulma_yaricapi:
			d.hasar_al(bomba_hasari)
	var ebeveyn = get_parent()
	if ebeveyn.has_method("sars"):
		ebeveyn.sars(3.0)

func patlamalari_isle(delta):
	for i in range(patlamalar.size() - 1, -1, -1):
		var p = patlamalar[i]
		p["omur"] -= delta
		if p["omur"] <= 0.0:
			p["dugum"].queue_free()
			patlamalar.remove_at(i)

# --- Dikenli tel: sana temas eden zombiler hasar alır ---

func tel_isle(delta):
	if tel_seviyesi <= 0:
		return
	tel_sayaci += delta
	if tel_sayaci < 0.5:
		return
	tel_sayaci = 0.0
	var hasar = 1.5 + 1.0 * (tel_seviyesi - 1)
	for z in get_tree().get_nodes_in_group("dusman"):
		if position.distance_to(z.position) < z.temas_mesafesi + 12.0:
			z.hasar_al(hasar)

# --- Dönen testere ---

func testereleri_kur():
	for t in testereler:
		t.queue_free()
	testereler.clear()
	testere_vurulan.clear()
	for i in range(testere_seviyesi):
		var r = TestereCizim.new()
		get_parent().add_child(r)
		testereler.append(r)

func testereleri_isle(delta):
	if testereler.is_empty():
		return
	testere_acisi += delta * 4.0
	for id in testere_vurulan.keys():
		testere_vurulan[id] -= delta
		if testere_vurulan[id] <= 0.0:
			testere_vurulan.erase(id)
	var hasar = TESTERE_HASARI[mini(testere_seviyesi, 4) - 1]
	for i in range(testereler.size()):
		var a = testere_acisi + TAU * float(i) / float(testereler.size())
		var konum = position + Vector2(cos(a), sin(a)) * 80.0
		testereler[i].position = konum
		for z in get_tree().get_nodes_in_group("dusman"):
			if z.oldu:
				continue
			if testere_vurulan.has(z.get_instance_id()):
				continue
			if konum.distance_to(z.position) < z.vurulma_yaricapi + 8.0:
				testere_vurulan[z.get_instance_id()] = 0.8
				z.hasar_al(hasar)

# --- Dondurucu sprey ---

func sprey_isle():
	if sprey_seviyesi <= 0:
		return
	var oran = 1.0 - BUZ_YAVASLATMA[mini(sprey_seviyesi, 4) - 1]
	for z in get_tree().get_nodes_in_group("dusman"):
		if z.tur == "boss":
			continue
		if position.distance_to(z.position) < 75.0 + z.vurulma_yaricapi:
			z.yavas_sure = 0.15
			z.yavas_carpani = oran

# --- Evcil köpek ---

func kopek_adedi():
	return mini(kopek_seviyesi, 1)

func kopekleri_kur():
	for i in range(kopek_adedi()):
		var n = Node2D.new()
		n.position = position + Vector2(-34.0 - 24.0 * i, 18.0)
		var s = gorunum_olustur("kopek")
		s.scale = Vector2(0.42, 0.42)
		n.add_child(s)
		get_parent().add_child(n)
		kopekler.append({"dugum": n, "sprite": s, "bekleme": 0.0, "faz": randf() * 6.28})

func kopekleri_isle(delta):
	if kopekler.is_empty():
		return
	var kosu_hizi = 300.0
	var isirma_hasari = 18.0
	var isirma_arasi = 1.0
	for i in range(kopekler.size()):
		var k = kopekler[i]
		var n = k["dugum"]
		k["bekleme"] = max(0.0, k["bekleme"] - delta)
		var hareket = Vector2.ZERO
		var hedef = en_yakin_dusman(n.position, 240.0)
		# Köpek senden çok uzaklaşmasın
		if hedef != null and position.distance_to(hedef.position) > 330.0:
			hedef = null
		if hedef != null:
			var fark = hedef.position - n.position
			if fark.length() > hedef.vurulma_yaricapi + 8.0:
				hareket = fark.normalized() * kosu_hizi
			elif k["bekleme"] <= 0.0:
				k["bekleme"] = isirma_arasi
				hedef.hasar_al(isirma_hasari)
		else:
			var nokta = position + Vector2(-34.0 - 24.0 * i, 18.0)
			var geri = nokta - n.position
			if geri.length() > 10.0:
				hareket = geri.normalized() * min(kosu_hizi, geri.length() * 5.0)
		n.position += hareket * delta
		n.position = n.position.clamp(
			ZEMIN_BASLANGIC + Vector2(10, 10),
			ZEMIN_BASLANGIC + ZEMIN_BOYUT - Vector2(10, 10)
		)
		var s = k["sprite"]
		if hareket.x < -1.0:
			s.yon_x = -1.0
		elif hareket.x > 1.0:
			s.yon_x = 1.0
		s.hareket_orani = hareket.length() / 300.0

# --- Karga: uçarak uzaktaki XP ve malzemeleri toplar ---

func kargayi_kur():
	if karga_seviyesi <= 0:
		return
	var n = Node2D.new()
	n.position = position + Vector2(0.0, -70.0)
	n.z_index = 8
	var s = gorunum_olustur("karga")
	s.scale = Vector2(0.42, 0.42)
	n.add_child(s)
	get_parent().add_child(n)
	karga = {"dugum": n, "sprite": s}

func kargayi_isle(delta):
	if karga == null:
		return
	var n = karga["dugum"]
	var s = karga["sprite"]
	var kosu = 230.0 + 50.0 * float(karga_seviyesi - 1)
	var menzil = 300.0 + 60.0 * float(karga_seviyesi)
	var orblar = get_parent().orblar
	var hareket = Vector2.ZERO
	if karga_bekleme > 0.0:
		karga_bekleme -= delta
	# Hedef geçersizse (oyuncu aldı, dalga bitti) baştan ara
	if karga_durum != "ara":
		if karga_hedef == null or not is_instance_valid(karga_hedef) or not orblar.has(karga_hedef):
			karga_durum = "ara"
			karga_hedef = null
		elif karga_durum == "git" and karga_hedef.has_meta("karga"):
			karga_durum = "ara"
			karga_hedef = null
	if karga_durum == "ara":
		if karga_bekleme <= 0.0:
			var en_kisa = 1000000.0
			for orb in orblar:
				if not is_instance_valid(orb) or orb.has_meta("karga"):
					continue
				var u = position.distance_to(orb.position + Vector2(4, 4))
				if u < menzil and u < en_kisa:
					en_kisa = u
					karga_hedef = orb
			if karga_hedef != null:
				karga_durum = "git"
		if karga_durum == "ara":
			# Boştayken oyuncunun çevresinde daire çizer
			karga_acisi += delta * 1.8
			var nokta = position + Vector2(cos(karga_acisi), sin(karga_acisi) * 0.6) * 85.0 + Vector2(0.0, -40.0)
			hareket = (nokta - n.position) * 4.0
			if hareket.length() > kosu:
				hareket = hareket.normalized() * kosu
	if karga_durum == "git":
		var fark = karga_hedef.position + Vector2(4, 4) - n.position
		if fark.length() < 16.0:
			# Tek parça alır ve geri döner
			karga_hedef.set_meta("karga", true)
			karga_durum = "don"
		else:
			hareket = fark.normalized() * kosu
	if karga_durum == "don":
		var dusuk = position + Vector2(0.0, -34.0)
		var fark2 = dusuk - n.position
		karga_hedef.position = n.position + Vector2(-4.0, 6.0)
		if fark2.length() < 28.0:
			karga_hedef.remove_meta("karga")
			get_parent().orb_topla(karga_hedef)
			# Bazen yanındaki ikinci parçayı da kapar
			if randf() < 0.5:
				for orb2 in get_parent().orblar:
					if is_instance_valid(orb2) and not orb2.has_meta("karga") and orb2.position.distance_to(n.position) < 60.0:
						get_parent().orb_topla(orb2)
						break
			karga_hedef = null
			karga_durum = "ara"
			karga_bekleme = maxf(0.15, 0.7 - 0.12 * float(karga_seviyesi))
		else:
			hareket = fark2.normalized() * kosu * 1.1
	n.position += hareket * delta
	if hareket.x < -2.0:
		s.yon_x = -1.0
	elif hareket.x > 2.0:
		s.yon_x = 1.0
	s.hareket_orani = 1.0

# --- Mayın ---

func mayin_isle(delta):
	if mayin_seviyesi <= 0:
		return
	mayin_sayaci += delta
	if mayin_sayaci >= 8.0:
		mayin_sayaci = 0.0
		mayin_birak()
	for i in range(mayinlar.size() - 1, -1, -1):
		var m = mayinlar[i]
		for z in get_tree().get_nodes_in_group("dusman"):
			if m.position.distance_to(z.position) < z.vurulma_yaricapi + 18.0:
				mayin_patlat(m.position)
				m.queue_free()
				mayinlar.remove_at(i)
				break

func mayin_birak():
	# Her mayın seviyesi için bir mayın, haritada rastgele yerlere
	for _i in range(mayin_seviyesi):
		if mayinlar.size() >= 40:
			return
		var m2 = MayinCizim.new()
		m2.position = Vector2(randf_range(60.0, ZEMIN_BOYUT.x - 60.0), randf_range(60.0, ZEMIN_BOYUT.y - 60.0))
		m2.z_index = -1
		get_parent().add_child(m2)
		mayinlar.append(m2)

func mayin_patlat(konum):
	var eb = get_parent()
	if eb.has_method("efekt_goster"):
		eb.efekt_goster(konum, mayin_yaricapi, Color(1.0, 0.5, 0.1, 0.5))
	if eb.has_method("ses_cal"):
		eb.ses_cal("patlama", -7.0)
	if eb.has_method("sars"):
		eb.sars(2.5)
	for d in get_tree().get_nodes_in_group("dusman"):
		if konum.distance_to(d.position) < mayin_yaricapi + d.vurulma_yaricapi:
			d.hasar_al(14.0 + muhendislik * 2.0)

# --- Yardımcı taretler ---

# Helikopter pistinin içinde mi? (pay: pistin çevresinde bırakılacak boşluk)
func pistte_mi(p, pay = 0.0):
	return p.distance_to(ZEMIN_BASLANGIC + ZEMIN_BOYUT / 2.0) < 190.0 + pay

# Taret için haritada, öncekilerden uzak ve pist dışında bir yer seçer
func taret_yeri(yerlesen, kume_merkez):
	var en_iyi = kume_merkez
	var en_iyi_uzaklik = -1.0
	var ara = 240.0
	if taret_kume:
		ara = 90.0
	for _d in range(30):
		var k = Vector2.ZERO
		if taret_kume:
			var a = randf() * TAU
			k = kume_merkez + Vector2(cos(a), sin(a)) * randf_range(70.0, 200.0)
		else:
			k = Vector2(randf_range(90.0, ZEMIN_BOYUT.x - 90.0), randf_range(90.0, ZEMIN_BOYUT.y - 90.0))
		k = k.clamp(Vector2(90.0, 90.0), ZEMIN_BOYUT - Vector2(90.0, 90.0))
		if pistte_mi(k, 50.0):
			continue
		if not taret_kume and k.distance_to(position) < 140.0:
			continue
		var en_yakin = 99999.0
		for y in yerlesen:
			en_yakin = minf(en_yakin, k.distance_to(y))
		if en_yakin >= ara:
			return k
		if en_yakin > en_iyi_uzaklik:
			en_iyi_uzaklik = en_yakin
			en_iyi = k
	return en_iyi

func yardimcilari_kur():
	yardimcilari_temizle()
	var tipler = []
	var yerlesen = []
	var kume_merkez = Vector2(randf_range(250.0, ZEMIN_BOYUT.x - 250.0), randf_range(250.0, ZEMIN_BOYUT.y - 250.0))
	for _i in range(12):
		if not pistte_mi(kume_merkez, 260.0):
			break
		kume_merkez = Vector2(randf_range(250.0, ZEMIN_BOYUT.x - 250.0), randf_range(250.0, ZEMIN_BOYUT.y - 250.0))
	for _i in range(taret_sayisi):
		tipler.append("taret")
	var anahtar_svler = []
	for ad in silahlar:
		if ad != null and ad["id"] == "ingiliz_anahtari":
			anahtar_svler.append(ad["seviye"])
			tipler.append("anahtar")
	for _i in range(alev_sayisi()):
		tipler.append("alev")
	for _i in range(sifa_sayisi()):
		tipler.append("sifa")
	for i in range(tipler.size()):
		var aci = TAU * float(i) / float(tipler.size()) + 0.5
		var konum = position + Vector2(cos(aci), sin(aci)) * 70.0
		if tipler[i] == "taret" or tipler[i] == "anahtar":
			# Taretler (anahtar taretleri de) haritada dağınık kurulur; Mühendis'te birbirine yakın ama dağınık
			konum = taret_yeri(yerlesen, kume_merkez)
			yerlesen.append(konum)
		var r = CIZIM.new()
		r.id = "taret"
		if tipler[i] == "alev":
			r.id = "alev_taret"
		elif tipler[i] == "sifa":
			r.id = "sifa_taret"
		r.scale = Vector2(0.45, 0.45)
		r.position = konum
		get_parent().add_child(r)
		var t_sv = 1
		if tipler[i] == "anahtar" and anahtar_svler.size() > 0:
			t_sv = anahtar_svler.pop_front()
		taretler.append({"dugum": r, "sayac": randf_range(0.0, taret_arasi), "tip": tipler[i], "sv": t_sv})
	testereleri_kur()
	kopekleri_kur()
	kargayi_kur()
	isinma_zamani = 0.0

func yardimcilari_temizle():
	for t in taretler:
		t["dugum"].queue_free()
	taretler.clear()
	get_tree().call_group("sifa_topu", "queue_free")
	for t in tuzaklar:
		t["dugum"].queue_free()
	tuzaklar.clear()
	for p in patlamalar:
		p["dugum"].queue_free()
	patlamalar.clear()
	for a in alevler:
		a["dugum"].queue_free()
	alevler.clear()
	for t in testereler:
		t.queue_free()
	testereler.clear()
	testere_vurulan.clear()
	for k in kopekler:
		k["dugum"].queue_free()
	kopekler.clear()
	if karga != null:
		karga["dugum"].queue_free()
		karga = null
	for m in mayinlar:
		m.queue_free()
	mayinlar.clear()
	mayin_sayaci = 0.0
	tuzak_sayaci = 0.0
	siringa_sayaci = 0.0
	bomba_sayaci = 0.0
	kalkan_sayaci = 0.0
	tel_sayaci = 0.0
	kalkan_puani = kalkan_azami()

func taretleri_isle(delta):
	for t in taretler:
		var tip = t.get("tip", "taret")
		if tip == "sifa":
			sifa_taret_isle(t, delta)
			continue
		var konum = t["dugum"].position
		var menzil = taret_menzili
		var ara = taret_arasi
		var t_hasar = taret_hasari
		if tip == "taret":
			ara = 1.0 / 1.5
			t_hasar = 10.0 + muhendislik * 2.0
		elif tip == "anahtar":
			ara = 1.0 / 1.5
			t_hasar = 12.0 + muhendislik * 2.0 + float(t.get("sv", 1) - 1) * 8.0
		ara /= (1.0 + 0.15 * float(overclock_seviyesi))
		if tip == "alev":
			menzil = alev_menzili()
			ara = 0.12
		var hedef = en_yakin_dusman(konum, menzil)
		# Namlu en yakın düşmana döner
		if hedef != null:
			t["dugum"].aci = lerp_angle(t["dugum"].aci, (hedef.position - konum).angle(), min(1.0, delta * 12.0))
		t["sayac"] += delta
		if t["sayac"] >= ara and hedef != null:
			t["sayac"] = 0.0
			var m = MERMI.instantiate()
			m.position = konum
			m.yon = (hedef.position - konum).normalized()
			if tip == "alev":
				t["dugum"].tepki = 0.5
				m.yon = m.yon.rotated(randf_range(-0.22, 0.22))
				m.position = konum + m.yon * 16.0
				m.hasar = alev_hasari()
				m.hiz = 330.0
				m.menzil = menzil + 10.0
				m.delici = 3
				m.yakar = true
				m.boyut = 7.0
				m.renk = Color(1.0, 0.55, 0.15)
				m.stil = "alev_taret"
			else:
				t["dugum"].tepki = 1.0
				# Hareket eden düşmanın gideceği yere nişan al (mermi hızı 500)
				var uzak = konum.distance_to(hedef.position)
				var gelecek = hedef.position + hedef.velocity * (uzak / 500.0)
				m.yon = (gelecek - konum).normalized()
				m.hasar = t_hasar
				m.hiz = 500.0
				m.menzil = taret_menzili + 30.0
				m.renk = Color(0.7, 0.8, 1.0)
				m.stil = "taret"
			get_parent().add_child(m)

# Şifa Tareti: canın eksikse sana yeşil bir şifa topu fırlatır
func sifa_taret_isle(t, delta):
	t["sayac"] += delta
	if t["sayac"] < sifa_araligi():
		return
	if can >= maks_can:
		return
	if t["dugum"].position.distance_to(position) > sifa_menzili():
		return
	if get_tree().get_nodes_in_group("sifa_topu").size() >= 3:
		return
	t["sayac"] = 0.0
	t["dugum"].tepki = 1.0
	var b = SifaTopu.new()
	b.position = t["dugum"].position
	b.hedef = self
	b.miktar = sifa_miktari()
	get_parent().add_child(b)

# --- Tuzaklar ---

func tuzak_birak():
	# Tuzaklar kaybolmaz, birikir; sadece sayı çok artarsa en eskisi silinir
	var azami = 10 + 2 * tuzak_seviyesi
	while tuzaklar.size() >= azami:
		tuzaklar[0]["dugum"].queue_free()
		tuzaklar.remove_at(0)
	var r = TuzakCizim.new()
	r.position = position
	r.z_index = -1
	get_parent().add_child(r)
	tuzaklar.append({"dugum": r, "tik": 0.0})

func tuzaklari_isle(delta):
	for i in range(tuzaklar.size() - 1, -1, -1):
		var t = tuzaklar[i]
		t["tik"] -= delta
		if t["tik"] <= 0.0:
			t["tik"] = 0.5
			var merkez = t["dugum"].position
			for d in get_tree().get_nodes_in_group("dusman"):
				if merkez.distance_to(d.position) < d.vurulma_yaricapi + 14.0:
					d.hasar_al(tuzak_hasari)
		# (tuzak süresi dolunca yok olmaz)


# --- Görünümler (kodla çizilen) ---

# Dönen testere: dişli çelik disk, kendi etrafında döner
class TestereCizim extends Node2D:
	func _draw():
		var koyu = Color(0.169, 0.114, 0.102)
		var dis = PackedVector2Array()
		var n = 9
		for i in range(n):
			var a = TAU * float(i) / float(n)
			var adim = TAU / float(n)
			dis.append(Vector2(cos(a), sin(a)) * 12.0)
			dis.append(Vector2(cos(a + adim * 0.75), sin(a + adim * 0.75)) * 19.0)
		draw_colored_polygon(dis, Color(0.78, 0.8, 0.86))
		var kenar = PackedVector2Array(dis)
		kenar.append(dis[0])
		draw_polyline(kenar, koyu, 2.5)
		draw_circle(Vector2.ZERO, 9.0, Color(0.55, 0.58, 0.66))
		draw_circle(Vector2.ZERO, 3.5, koyu)
		for i in range(3):
			var b = TAU * float(i) / 3.0
			draw_circle(Vector2(cos(b), sin(b)) * 6.5, 1.6, koyu)

	func _process(delta):
		rotation += delta * 12.0

# Çivili tuzak: koyu plaka üzerinde metal çiviler
class TuzakCizim extends Node2D:
	func _draw():
		var koyu = Color(0.169, 0.114, 0.102)
		draw_circle(Vector2.ZERO, 18.0, koyu)
		draw_circle(Vector2.ZERO, 15.5, Color(0.42, 0.36, 0.32))
		var yerler = [Vector2.ZERO]
		for i in range(6):
			var a = TAU * float(i) / 6.0
			yerler.append(Vector2(cos(a), sin(a)) * 9.5)
		for p in yerler:
			var uc = PackedVector2Array([p + Vector2(-4.0, 3.0), p + Vector2(4.0, 3.0), p + Vector2(0.0, -7.0), p + Vector2(-4.0, 3.0)])
			draw_colored_polygon(PackedVector2Array([uc[0], uc[1], uc[2]]), Color(0.82, 0.84, 0.9))
			draw_polyline(uc, koyu, 1.6)
			draw_circle(p + Vector2(0.0, -5.5), 1.2, Color(0.75, 0.15, 0.15))

# Mayın: koyu disk, ortasında yanıp sönen kırmızı ışık
class MayinCizim extends Node2D:
	var t = 0.0

	func _process(delta):
		t += delta
		queue_redraw()

	func _draw():
		var koyu = Color(0.169, 0.114, 0.102)
		for k in range(6):
			var a = TAU * float(k) / 6.0
			draw_line(Vector2(cos(a), sin(a)) * 12.0, Vector2(cos(a), sin(a)) * 18.0, koyu, 3.0)
		draw_circle(Vector2.ZERO, 14.0, koyu)
		draw_circle(Vector2.ZERO, 11.5, Color(0.32, 0.34, 0.38))
		var parlak = 0.35 + 0.65 * maxf(0.0, sin(t * 6.0))
		draw_circle(Vector2.ZERO, 4.5, Color(0.95, 0.15, 0.1, parlak))

# Kalkan: parlayan saydam balon
class KalkanCizim extends Node2D:
	var t = 0.0

	func _process(delta):
		if not visible:
			return
		t += delta
		queue_redraw()

	func _draw():
		var r = 54.0
		draw_circle(Vector2.ZERO, r, Color(0.35, 0.75, 1.0, 0.16))
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(0.55, 0.85, 1.0, 0.85), 3.0)
		draw_arc(Vector2.ZERO, r - 5.0, t * 1.5, t * 1.5 + 1.1, 12, Color(1, 1, 1, 0.75), 3.0)
		draw_arc(Vector2.ZERO, r - 5.0, t * 1.5 + PI, t * 1.5 + PI + 0.6, 8, Color(1, 1, 1, 0.5), 3.0)

# Dondurucu sprey: yavaşça kıvrılan mavi-gri saydam gaz bulutu
class SpreyBulutu extends Node2D:
	var t = 0.0
	var yaricap = 75.0

	func _process(delta):
		if not visible:
			return
		t += delta
		queue_redraw()

	func _draw():
		draw_circle(Vector2.ZERO, yaricap, Color(0.60, 0.74, 0.90, 0.07))
		for k in range(9):
			var yon = 1.0
			if k % 2 == 1:
				yon = -1.0
			var a = TAU * float(k) / 9.0 + t * 0.35 * yon
			var uzak = yaricap * (0.35 + 0.4 * absf(sin(t * 0.5 + float(k) * 1.7)))
			var r = yaricap * (0.22 + 0.08 * sin(t * 0.9 + float(k)))
			var merkez = Vector2(cos(a), sin(a)) * uzak
			draw_circle(merkez, r, Color(0.66, 0.78, 0.92, 0.11))
			draw_circle(merkez + Vector2(r * 0.2, -r * 0.2), r * 0.6, Color(0.82, 0.90, 1.0, 0.10))

# Şifa topu: oyuncuya doğru uçan yeşil, parlayan top
class SifaTopu extends Node2D:
	var hedef = null
	var miktar = 5.0
	var hiz = 120.0
	var t = 0.0

	func _ready():
		add_to_group("sifa_topu")
		z_index = 4

	func _process(delta):
		t += delta
		if hedef == null or not is_instance_valid(hedef):
			queue_free()
			return
		hiz = minf(380.0, hiz + 330.0 * delta)
		var fark = hedef.position - position
		if fark.length() < 16.0:
			hedef.can = minf(hedef.maks_can, hedef.can + miktar)
			var eb = hedef.get_parent()
			if eb.has_method("metin_goster"):
				eb.metin_goster(hedef.position + Vector2(0, -26), "+%d" % int(miktar), Color(0.4, 1.0, 0.5))
			if eb.has_method("ses_cal"):
				eb.ses_cal("sifa", -10.0)
			queue_free()
			return
		position += fark.normalized() * hiz * delta
		queue_redraw()

	func _draw():
		var p = 1.0 + 0.15 * sin(t * 14.0)
		draw_circle(Vector2.ZERO, 14.0 * p, Color(0.3, 1.0, 0.4, 0.18))
		draw_circle(Vector2.ZERO, 9.0 * p, Color(0.3, 0.95, 0.4, 0.45))
		draw_circle(Vector2.ZERO, 6.0, Color(0.12, 0.45, 0.2))
		draw_circle(Vector2.ZERO, 4.6, Color(0.5, 1.0, 0.55))
		draw_rect(Rect2(-1.2, -3.4, 2.4, 6.8), Color(1, 1, 1, 0.95))
		draw_rect(Rect2(-3.4, -1.2, 6.8, 2.4), Color(1, 1, 1, 0.95))

# Ayak tozu: küçük, solan toprak bulutu
class TozBulutu extends Node2D:
	var t = 0.0

	func _ready():
		z_index = -1

	func _process(delta):
		t += delta
		if t >= 0.5:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var k = t / 0.5
		draw_circle(Vector2.ZERO, 4.0 + 8.0 * k, Color(0.78, 0.74, 0.66, 0.32 * (1.0 - k)))
		draw_circle(Vector2(4.0 * k, -3.0 * k), 2.5 + 5.0 * k, Color(0.85, 0.81, 0.73, 0.25 * (1.0 - k)))

# Şok Tabancası şimşeği: kısa süre görünür, sonra söner
class SokCizim extends Node2D:
	var noktalar = []
	var t = 0.0

	func _ready():
		z_index = 6

	func _process(delta):
		t += delta
		if t > 0.2:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var a = clampf(1.0 - t / 0.2, 0.0, 1.0)
		for i in range(noktalar.size() - 1):
			var p0 = noktalar[i]
			var p1 = noktalar[i + 1]
			var yon = p1 - p0
			var uz = yon.length()
			if uz < 1.0:
				continue
			var dik = Vector2(-yon.y, yon.x) / uz
			var parca = maxi(3, int(uz / 18.0))
			var hat = PackedVector2Array()
			hat.append(p0)
			for k in range(1, parca):
				var u = float(k) / float(parca)
				hat.append(p0 + yon * u + dik * randf_range(-9.0, 9.0))
			hat.append(p1)
			draw_polyline(hat, Color(0.4, 0.7, 1.0, 0.45 * a), 7.0)
			draw_polyline(hat, Color(0.92, 0.98, 1.0, a), 2.5)
			draw_circle(p1, 7.0 * a + 2.0, Color(0.7, 0.9, 1.0, 0.6 * a))
