extends Node2D

const DUSMAN = preload("res://dusman.tscn")
const DUNYA = preload("res://dunya.gd")
const MENU = preload("res://menu.gd")
const ARA = preload("res://ara_ekran.gd")
const CIZIM = preload("res://cizim.gd")
const KAYIT_YOLU = "user://neverfallen_kayit.json"
const AYAR_YOLU = "user://neverfallen_ayar.cfg"
const ILERLEME_YOLU = "user://neverfallen_ilerleme.cfg"

# Deneme için true yaparsan tüm karakterler ve silahlar baştan açık olur
const KILIT_HEPSI_ACIK = false

# Deneme: ilk dalgada her zombi türünden bir tane çıkar. Denemeyi bitirince false yap
const DENEME_ILK_TUR = false

# Kilit şartları: [ilerleme alanı, gereken sayı]
const KILIT_SARTLARI = {
	"karakter": {
		"doktor": ["max_iyilesme", 150], "kosucu": ["max_hiz", 260],
		"asker": ["kazan_zorluk3", 2], "ihtiyar": ["oldurme", 350], "ciftci": ["malzeme", 1000],
		"muhendis": ["malzeme", 100], "profesor": ["kazan_muhendis", 1], "gurultucu": ["dalga_oldurme", 60],
		"hayalet": ["hasarsiz_dalga", 2], "mazosist": ["hasar_alinan", 500],
	},
	"silah": {},
}
const KILIT_ACIKLAMA = {
	"max_dalga": "%d. dalgaya ulaş",
	"oldurme": "Toplam %d zombi öldür",
	"kazan": "Oyunu %d kez kazan",
	"kazan_zorluk3": "Zorluk 3 veya üstünde oyunu %d kez kazan",
	"max_esya": "Tek oyunda %d farklı eşya al",
	"max_iyilesme": "Tek oyunda %d can yenile",
	"max_hiz": "Hareket hızını %d'e çıkar",
	"malzeme": "Toplam %d malzeme topla",
	"kazan_muhendis": "Mühendis ile oyunu %d kez kazan",
	"dalga_oldurme": "Tek dalgada %d zombi öldür",
	"hasarsiz_dalga": "Hasar almadan %d dalga bitir",
	"hasar_alinan": "Toplam %d hasar al",
}

# Kayıttan dönerken eşya seviyelerini yeniden uygulamak için yükseltme fonksiyonları
const ESYA_YUKSELT = {
	"taret": "taret_yukselt", "mayin": "mayin_yukselt", "overclock": "overclock_yukselt", "kalkan": "kalkan_yukselt",
	"statik": "statik_yukselt", "testere": "testere_yukselt", "buz": "sprey_yukselt", "civili": "civili_yukselt",
	"zehir": "zehir_yukselt", "patlayici": "patlayici_yukselt", "yonca": "yonca_yukselt", "doping": "doping_yukselt",
	"durbun": "durbun_yukselt", "kitap": "kitap_yukselt", "kart": "kart_yukselt", "kopek": "kopek_yukselt",
	"karga": "karga_yukselt", "canta": "canta_yukselt", "miknatis": "miknatis_yukselt", "geridonusum": "geri_don_yukselt",
	"vampir": "vampir_yukselt", "sokbotu": "sokbotu_yukselt", "agirnamlu": "agirnamlu_yukselt",
	"adrenalin": "adrenalin_yukselt", "telsiz": "telsiz_yukselt",
}

# Dalga yapısı (Brotato gibi): 1. dalga 20 sn, her dalga 5 sn uzar, en fazla 60 sn. Son dalga boss
const TOPLAM_DALGA = 20
const ILK_DALGA_SURESI = 20.0
const SURE_ARTISI = 5.0
const EN_UZUN_DALGA = 50.0

# Düşman sıklığı: saniyede kaç düşman çıkar (dalga arttıkça artar)
const SPAWN_TEMEL = 1.4
const SPAWN_ARTIS = 0.25
const SPAWN_ARTIS_GEC = 0.55
const MAKS_DUSMAN = 70

# DALGA TABLOSU: her dalgada kaç zombi çıkacağı (türler ilk göründükleri dalgadan başlar)
# Zombiler dalga süresinin ilk %85'i boyunca 2-4'lük gruplar halinde, karışık sırayla gelir.
# "elit" dalganın başında bir anda çıkar. Karakter etkileri (Asker %60 fazla vb.) elit hariç sayıları çarpar.
const DALGA_TABLOSU = {
	1: {"yakin": 22},
	2: {"yakin": 27, "hizli": 10},
	3: {"yakin": 24, "hizli": 24},
	4: {"yakin": 24, "hizli": 25, "uzak": 6},
	5: {"yakin": 22, "hizli": 26, "uzak": 10, "elit": 1},
	6: {"yakin": 22, "hizli": 26, "uzak": 10, "zirhli": 6},
	7: {"yakin": 24, "hizli": 30, "uzak": 10, "zirhli": 8},
	8: {"yakin": 30, "hizli": 30, "uzak": 10, "zirhli": 8, "patlayici": 8, "elit": 2},
	9: {"yakin": 30, "hizli": 20, "uzak": 10, "zirhli": 8, "patlayici": 10, "kirli": 6},
	10: {"yakin": 25, "hizli": 22, "uzak": 12, "zirhli": 10, "patlayici": 10, "kirli": 8},
	11: {"yakin": 35, "hizli": 22, "uzak": 12, "zirhli": 10, "patlayici": 12, "kirli": 8, "elit": 3},
	12: {"yakin": 35, "hizli": 24, "uzak": 12, "zirhli": 12, "patlayici": 12, "kirli": 10},
	13: {"yakin": 36, "hizli": 26, "uzak": 14, "zirhli": 14, "patlayici": 12, "kirli": 10},
	14: {"yakin": 36, "hizli": 26, "uzak": 14, "zirhli": 14, "patlayici": 14, "kirli": 10, "elit": 4},
	15: {"yakin": 36, "hizli": 28, "uzak": 14, "zirhli": 16, "patlayici": 14, "kirli": 10},
	16: {"yakin": 34, "hizli": 28, "uzak": 16, "zirhli": 18, "patlayici": 16, "kirli": 14},
	17: {"yakin": 34, "hizli": 30, "uzak": 16, "zirhli": 18, "patlayici": 18, "kirli": 16, "elit": 5},
	18: {"yakin": 32, "hizli": 32, "uzak": 18, "zirhli": 20, "patlayici": 18, "kirli": 18},
	19: {"yakin": 32, "hizli": 32, "uzak": 18, "zirhli": 22, "patlayici": 20, "kirli": 18, "elit": 6},
	20: {"yakin": 20, "hizli": 12, "uzak": 8},
}
const ISARET_SURESI = 0.8

# ZORLUK (1-5): 3 = oyunun normal dengesi. Sayılar zombi canı, zombi hasarı, zombi sayısı ve zombi hızı çarpanıdır.
const ZORLUK = {
	1: {"ad": "Çok Kolay", "can": 0.70, "hasar": 0.60, "sayi": 0.75, "hiz": 0.92, "renk": Color(0.50, 0.78, 0.22), "odul": 1.00},
	2: {"ad": "Kolay", "can": 0.85, "hasar": 0.80, "sayi": 0.90, "hiz": 0.96, "renk": Color(0.35, 0.72, 0.55), "odul": 1.00},
	3: {"ad": "Normal", "can": 1.00, "hasar": 1.00, "sayi": 1.00, "hiz": 1.00, "renk": Color(0.25, 0.55, 0.90), "odul": 1.00},
	4: {"ad": "Zor", "can": 1.30, "hasar": 1.25, "sayi": 1.15, "hiz": 1.04, "renk": Color(0.95, 0.55, 0.15), "odul": 1.15},
	5: {"ad": "Kâbus", "can": 1.70, "hasar": 1.60, "sayi": 1.30, "hiz": 1.08, "renk": Color(0.85, 0.28, 0.30), "odul": 1.30},
}

# SONSUZ MOD (21. dalgadan sonra): her dalga bir öncekinden %5 daha kalabalık. Sayıları buradan ayarla.
const SONSUZ_CAN_ARTIS = 0.05
const SONSUZ_HASAR_ARTIS = 0.03
const SONSUZ_HIZ_ARTIS = 0.006
const SONSUZ_HIZ_AZAMI = 1.15
const SONSUZ_MAKS_DUSMAN = 80
const SONSUZ_OLAY_AD = {
	"suru": "HIZLI SÜRÜ!", "bomba": "BOMBA YAĞMURU!", "elit": "ELİT BASKINI!", "zehir": "ZEHİR BULUTU!",
}

const VURUS_SARSINTISI = 1.0
const OYUNCU_SARSINTISI = 6.0
const SES_HIZI = 12000

# Silah sesleri (ses yüksekliği dB, küçüldükçe kısılır)
const SILAH_SESLERI = {"sopa": -14.0, "boks_eldiveni": -14.0, "pala": -13.0, "tabanca": -10.0, "uzi": -16.0, "pompali": -7.0, "tufek": -10.0, "keskin": -6.0, "roketatar": -9.0, "molotof": -9.0}
const SILAH_SES_ADLARI = ["tabanca", "uzi", "pompali", "tufek", "keskin", "roketatar", "patlama", "molotof", "sopa", "boks_eldiveni", "pala", "kutu_dustu", "kutu_kirildi", "sifa", "sok", "kilit", "para", "rotor"]
const MUZIK_HIZI = 8000

# Dikey ekran (648x1152): oyuncunun başlangıç noktası, joystick ve çubuk boyları
const OYUNCU_BASLANGIC = Vector2(700, 900)
const KAMERA_YAKINLIK = 1.15
const KAMERA_TASMA = 220
const JOY_YARICAP = 70.0
const CAN_GENISLIK = 400.0
const BOSS_GENISLIK = 552.0

const KARAKTER_SIRASI = ["herhangi", "doktor", "kosucu", "boksor", "asker", "ihtiyar", "ciftci", "muhendis", "profesor", "gurultucu", "hayalet", "mazosist"]

const KARAKTERLER = {
	"herhangi": "HERHANGİ BİR ADAM\nÖzel bir yeteneği yok  |  Can 40",
	"doktor": "DOKTOR\nCan yenilenmesi +0.4/sn  |  Atış hızı %15 düşük",
	"kosucu": "KOŞUCU\nHız %20 fazla  |  Dururken zırhı -50",
	"boksor": "BOKSÖR\n%10 kaçınma, vuruşlar düşmanı iter  |  Hasar %20 düşük, menzil -12",
	"asker": "ASKER\nHasar ve atış hızı %40 fazla, toplama menzili +20  |  Düşmanlar %60 daha fazla gelir",
	"ihtiyar": "İHTİYAR\nDüşmanlar %20 daha az gelir  |  Hız ve hasar %10 düşük",
	"ciftci": "ÇİFTÇİ\nToplama menzili +45, her 30 malzemede %3 hasar, eşyalar %8 ucuz  |  Maks. can %15 düşük",
	"muhendis": "MÜHENDİS\nTaretle başlar, taretler birbirine yakın kurulur  |  Hasar %30 düşük",
	"profesor": "PROFESÖR\nXP kazancı %30 fazla, +10 şans  |  Zırh -10",
	"gurultucu": "GÜRÜLTÜCÜ\nHasar %25 fazla, malzeme %20 fazla  |  Düşmanlar %40 fazla, alınan hasar %15 fazla",
	"hayalet": "HAYALET\nKaçınma +%40 (en fazla %80)  |  Zırh -80",
	"mazosist": "MAZOŞİST\nHer hasar yediğinde hasarın %5 artar, +10 can, +2 can/sn, +8 zırh  |  Hasar %70 düşük",
}

# Seviye atlayınca gelen ücretsiz vücut parçaları (4 nadirlik: Sıradan, Nadir, Destansı, Efsanevi)
const NADIRLIK_AD = ["Sıradan", "Nadir", "Destansı", "Efsanevi"]
const NADIRLIK_DALGA = [1, 5, 10, 14]
const NADIRLIK_AGIRLIK = [60.0, 25.0, 11.0, 4.0]
const NADIRLIK_RENK = [Color(0.85, 0.85, 0.85), Color(0.45, 0.75, 1.0), Color(0.75, 0.5, 1.0), Color(1.0, 0.75, 0.2)]
const PARCALAR = {
	"kalp": {"ad": "Kalp", "yazi": "+%d Maksimum Can", "deg": [6, 8, 10, 12]},
	"goz": {"ad": "Göz", "yazi": "+%d Menzil", "deg": [4, 7, 10, 14]},
	"el": {"ad": "El", "yazi": "+%%%d Atış / vuruş hızı", "deg": [6, 9, 12, 16]},
	"bacak": {"ad": "Bacak", "yazi": "+%d Hareket hızı", "deg": [15, 22, 30, 40]},
	"dis": {"ad": "Diş", "yazi": "+%%%.1f Can çalma", "deg": [1.0, 1.5, 2.0, 2.5]},
	"kas": {"ad": "Kas", "yazi": "+%%%d Hasar", "deg": [6, 9, 12, 16]},
	"deri": {"ad": "Deri", "yazi": "+%d Zırh", "deg": [4, 6, 9, 12]},
	"kulak": {"ad": "Kulak", "yazi": "+%%%d Kaçınma", "deg": [3, 5, 7, 9]},
	"mide": {"ad": "Mide", "yazi": "+%.1f Can yenileme puanı", "deg": [1.5, 2.5, 3.5, 5.0]},
	"beyin": {"ad": "Beyin", "yazi": "+%%%d XP kazancı", "deg": [8, 12, 16, 22]},
	"damar": {"ad": "Damar", "yazi": "+%%%d Kritik şansı", "deg": [4, 6, 9, 12]},
}

# Marketten malzemeyle alınan eşyalar (silahlar Oyuncu betiğinde)
const ESYALAR = {
	"taret": {"ad": "Taret", "kisa": "Taret", "aciklama": "Her dalga başında haritada rastgele yere kurulur (1.5 atış/sn). Her alışta +1 taret", "fiyat": 18, "azami": 99},
	"mayin": {"ad": "Mayın", "kisa": "Mayın", "aciklama": "8 sn'de bir haritaya rastgele mayın koyar. Her alışta +1 mayın", "fiyat": 16, "azami": 99},
	"overclock": {"ad": "Overclock Çipi", "kisa": "Çip", "aciklama": "Taretlerin atış hızı +%15 ve +3 mühendislik", "fiyat": 21, "azami": 3},
	"kalkan": {"ad": "Kalkan", "kisa": "Kalkan", "aciklama": "Maks. canının %15 / %25 / %35 / %50'si kadar kalkan verir. 5 sn hasar almazsan yenilenir", "fiyat": 12, "azami": 4, "fiyat_sv": [12, 20, 32, 50]},
	"statik": {"ad": "Statik Elektrik", "kisa": "Statik", "aciklama": "Zombi ölünce %15 / %22 / %30 / %40 ihtimalle yakındakine, öldüren vuruşun %40'ı kadar elektrik çarpar", "fiyat": 12, "azami": 4, "fiyat_sv": [12, 16, 22, 30]},
	"testere": {"ad": "Dönen Testere", "kisa": "Testere", "aciklama": "Etrafında dönen testere (en fazla 4). Hasar 14 / 20 / 28 / 38", "fiyat": 18, "azami": 4, "fiyat_sv": [18, 32, 55, 90]},
	"buz": {"ad": "Buz Çekirdeği", "kisa": "Buz", "aciklama": "Yakındaki zombileri yavaşlatır: %15 / %22 / %30 / %38", "fiyat": 15, "azami": 4, "fiyat_sv": [15, 26, 44, 72]},
	"civili": {"ad": "Çivili Zırh", "kisa": "Çivili", "aciklama": "+4 / 7 / 10 / 14 zırh. Sana vuran zombiye zırhının %80 / 110 / 140 / 180'i kadar hasar yansıtır", "fiyat": 14, "azami": 4, "fiyat_sv": [14, 25, 42, 70]},
	"zehir": {"ad": "Zehirli Şişe", "kisa": "Zehir", "aciklama": "Vuruşlarda %20 / 30 / 40 / 50 ihtimalle 3 sn zehir (6 / 10 / 15 / 22 hasar/sn)", "fiyat": 15, "azami": 4, "fiyat_sv": [15, 27, 46, 75]},
	"patlayici": {"ad": "Patlayıcı Mermi", "kisa": "Patlayıcı", "aciklama": "Kritik vuruşta çevreye kritik hasarın %20 / 30 / 40 / 50'si kadar patlama", "fiyat": 16, "azami": 4, "fiyat_sv": [16, 28, 48, 78]},
	"yonca": {"ad": "4 Yapraklı Yonca", "kisa": "Yonca", "aciklama": "+20 şans ve +%2 kaçınma", "fiyat": 22, "azami": 5},
	"doping": {"ad": "Doping", "kisa": "Doping", "aciklama": "+%6 hasar ama -2 maks. can", "fiyat": 16, "azami": 8},
	"durbun": {"ad": "Dürbün", "kisa": "Dürbün", "aciklama": "+8 menzil", "fiyat": 20, "azami": 6},
	"kitap": {"ad": "Kitap", "kisa": "Kitap", "aciklama": "+2 mühendislik (taret, mayın hasarı)", "fiyat": 17, "azami": 10},
	"kart": {"ad": "Hediye Çeki", "kisa": "Çek", "aciklama": "Marketteki fiyatlar %5 ucuzlar", "fiyat": 25, "azami": 5},
	"kopek": {"ad": "Köpek", "kisa": "Köpek", "aciklama": "Yakındaki zombileri saniyede bir 18 hasarla ısırır (sadece 1 tane)", "fiyat": 24, "azami": 1},
	"karga": {"ad": "Karga", "kisa": "Karga", "aciklama": "Her seferinde 1-2 parça toplayıp sana getirir (sadece 1 tane)", "fiyat": 16, "azami": 1},
	"canta": {"ad": "Yağmacı Çantası", "kisa": "Çanta", "aciklama": "+%12 malzeme geliri ve +10 toplama menzili", "fiyat": 24, "azami": 3},
	"miknatis": {"ad": "Mıknatıs Çekirdeği", "kisa": "Mıknatıs", "aciklama": "+20 toplama menzili. Dalga sonunda yerde kalan parçaların %50 (Sv.3'te %100)'ünü çeker", "fiyat": 16, "azami": 3},
	"geridonusum": {"ad": "Geri Dönüşüm Kutusu", "kisa": "Geri Dön.", "aciklama": "Silah satış iadesi +%15 ve her dalga başında +4 malzeme", "fiyat": 22, "azami": 3},
	"vampir": {"ad": "Vampir Dişi", "kisa": "Vampir", "aciklama": "+%2 can çalma ama -3 maks. can", "fiyat": 19, "azami": 4},
	"sokbotu": {"ad": "Şok Dalgası Botu", "kisa": "Şok Botu", "aciklama": "Hasar alınca çevreye şok dalgası: 20 + zırh x1.5 hasar, iter. Bekleme 4 sn", "fiyat": 20, "azami": 2},
	"agirnamlu": {"ad": "Ağır Namlu", "kisa": "Namlu", "aciklama": "+%8 kritik şansı, +0.15 kritik çarpanı, -%4 atış hızı", "fiyat": 20, "azami": 4},
	"adrenalin": {"ad": "Adrenalin İğnesi", "kisa": "Adrenalin", "aciklama": "Can %35'in altına inince 5 sn +%25 hız, +%25 atış hızı, +%5 can çalma (bekleme 15 sn)", "fiyat": 18, "azami": 2},
	"telsiz": {"ad": "Telsiz", "kisa": "Telsiz", "aciklama": "Gökten malzeme kutusu düşme şansı +%50", "fiyat": 18, "azami": 3},
}

# Sahne yeniden yüklenince hangi ekranın açılacağı: "menu", "karakter" veya "devam"
static var sonraki_ekran = "menu"

var durum = "menu"
var zorluk = 3
var sonsuz = false
var pazar_kayit = false
static var sonsuz_secili = false
var karakter_id = ""
var menu = null
var duraklatildi = false
var son_kayit = {}
var duraklat_butonu
var ana_menu_butonu
var dalga = 1
var kalan = ILK_DALGA_SURESI
var boss = null
var karakter_adi = ""
var xp_carpani = 1.0
var spawn_carpani = 1.0
var dalga_kuyrugu = []
var secili_envanter = null
var dalga_toplam = 0
var sonraki_grup = 3
var dusman_hiz_carpani = 1.0
var ortam = null
var dusman_sayisi = 0
var spawn_birikim = 0.0
var bekleyen_spawnlar = []

var xp = 0.0
var xp_gerekli = 5
var seviye = 1
var malzeme = 0
var malzeme_birikim = 0.0
var bekleyen_secim = 0
var orblar = []

var sayilar = []
var efektler = []
var sarsinti = 0.0

var ara_modu = "vucut"
var pazar_teklifleri = []
var pazar_yenileme = 0
var degisecek_teklif = 0
var pazar_seviye = [1, 1, 1, 1]
var kutu_sayaci = 12.0

# İlerleme (kilitler): oyunlar arasında saklanır
var ilerleme = {"max_dalga": 0, "oldurme": 0, "kazan": 0, "max_esya": 0, "max_iyilesme": 0, "max_hiz": 0, "malzeme": 0, "kazan_muhendis": 0, "dalga_oldurme": 0, "hasarsiz_dalga": 0, "hasar_alinan": 0, "sonsuz_rekor": 0, "kazan_zorluk3": 0}
var dalga_oldurme = 0
var hasarsiz_seri = 0
var iyilesme_run = 0
var son_oldurme_hasari = 0.0
var malzeme_toplanan = 0

# Eski kayıtlardaki kaldırılmış karakterler yenisine çevrilir
const ESKI_KARAKTER = {"ogretmen": "herhangi", "sansli": "profesor", "bakici": "herhangi"}
var oldurme_birikim = 0
var kilit_katman = null
var rotor_oynatici = null

# Ses
var muzik_acik = true
var efekt_acik = true
var sarsinti_acik = true
var yazilar_acik = true
var muzik_oynatici
var ses_havuzu = []
var ses_akislari = {}
var ses_siradaki = 0
var son_ses_zamani = {}
var kamera

# Sanal joystick
var joy_aktif = false
var joy_merkez = Vector2.ZERO
var joy_taban
var joy_topuz
var yeniden_butonu

var can_cubugu
var can_yazisi
var xp_cubugu
var seviye_yazisi
var malzeme_yazisi
var silah_yazisi
var dalga_yazisi
var oyun_bitti_yazisi
var boss_arka
var boss_cubugu
var ara_paneli
var katman = null
var vucut_yenileme = 0

# Final sahnesi (boss ölünce helikopter gelir)
var final_t = 0.0
var final_olay = 0
var final_pist = Vector2.ZERO
var final_heli = null
var enkaz_heli = null
var geri_sayim_yazisi = null
var geri_sayim_aktif = false
var geri_sayim_son = 99
var final_askerler = []
var final_asker_hedef = []
var final_balon = null
var final_karartma = null
var final_gec_butonu = null
var final_zoom = 1.15
var final_kalkis = 17.0
var final_kurban = 0
var final_kurban_t = 0.0
var final_oyuncu_hedef = Vector2.ZERO
var final_yuru_hiz = 300.0
var kilitli = [false, false, false, false]
var gecerli_secimler = []

func _ready():
	RenderingServer.set_default_clear_color(Color(0.07, 0.07, 0.09))
	var zemin = get_node_or_null("Zemin")
	if zemin != null:
		zemin.visible = false
	var dunya = DUNYA.new()
	dunya.kur($Oyuncu.ZEMIN_BASLANGIC, $Oyuncu.ZEMIN_BOYUT)
	add_child(dunya)
	move_child(dunya, 0)
	$Oyuncu.position = OYUNCU_BASLANGIC
	kamera_kur()
	arayuz_olustur()
	ses_kur()
	ayarlari_yukle()
	ilerleme_yukle()
	menu = MENU.new()
	menu.ana = self
	add_child(menu)
	var ekran = sonraki_ekran
	sonraki_ekran = "menu"
	durum = "menu"
	get_tree().paused = true
	ses_guncelle()
	get_viewport().size_changed.connect(ekrani_uyarla)
	ekrani_uyarla()
	if ekran == "devam" and kayit_var():
		kayit_yukle()
	else:
		menu.goster(ekran)

# Uzun telefon ekranlarında (Proje Ayarları'nda Aspect = Expand) menü ve ara ekranı ortalar
func ekrani_uyarla():
	var boyut = get_viewport().get_visible_rect().size
	var ekstra = Vector2(maxf(0.0, boyut.x - 648.0), maxf(0.0, boyut.y - 1152.0)) / 2.0
	if menu != null:
		menu.offset = ekstra
	if kilit_katman != null:
		kilit_katman.offset = ekstra
	if ara_paneli != null:
		ara_paneli.kaydir = ekstra
		if ara_paneli.visible:
			ara_paneli.yenile()

# Kamera oyuncuyu takip eder, harita sınırında durur
func kamera_kur():
	kamera = Camera2D.new()
	kamera.zoom = Vector2(KAMERA_YAKINLIK, KAMERA_YAKINLIK)
	kamera.position_smoothing_enabled = true
	kamera.position_smoothing_speed = 9.0
	var a0 = $Oyuncu.ZEMIN_BASLANGIC
	var a1 = a0 + $Oyuncu.ZEMIN_BOYUT
	kamera.limit_left = int(a0.x) - KAMERA_TASMA
	kamera.limit_top = int(a0.y) - KAMERA_TASMA
	kamera.limit_right = int(a1.x) + KAMERA_TASMA
	kamera.limit_bottom = int(a1.y) + KAMERA_TASMA
	$Oyuncu.add_child(kamera)
	kamera.make_current()

func arayuz_olustur():
	katman = CanvasLayer.new()
	katman.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(katman)

	# Ekran kenarlarında hafif karartı (vinyet) ve dalgaya göre değişen ortam rengi
	var vgr = Gradient.new()
	vgr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	vgr.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.5)])
	var vtex = GradientTexture2D.new()
	vtex.gradient = vgr
	vtex.fill = GradientTexture2D.FILL_RADIAL
	vtex.fill_from = Vector2(0.5, 0.5)
	vtex.fill_to = Vector2(0.95, 0.95)
	vtex.width = 128
	vtex.height = 128
	var vin = TextureRect.new()
	vin.texture = vtex
	vin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vin.stretch_mode = TextureRect.STRETCH_SCALE
	vin.set_anchors_preset(Control.PRESET_FULL_RECT)
	vin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(vin)
	ortam = CanvasModulate.new()
	add_child(ortam)

	# Üstteki bilgi şeridi
	var serit = ColorRect.new()
	serit.color = Color(0, 0, 0, 0.35)
	serit.position = Vector2(0, 0)
	serit.size = Vector2(648, 146)
	serit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(serit)

	var arka = ColorRect.new()
	arka.color = Color(0.2, 0.2, 0.2)
	arka.position = Vector2(16, 14)
	arka.size = Vector2(CAN_GENISLIK, 30)
	arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(arka)

	can_cubugu = ColorRect.new()
	can_cubugu.color = Color(0.9, 0.2, 0.2)
	can_cubugu.position = Vector2(16, 14)
	can_cubugu.size = Vector2(CAN_GENISLIK, 30)
	can_cubugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(can_cubugu)

	can_yazisi = Label.new()
	can_yazisi.text = ""
	can_yazisi.position = Vector2(16, 14)
	can_yazisi.size = Vector2(CAN_GENISLIK, 30)
	can_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	can_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	can_yazisi.add_theme_font_size_override("font_size", 20)
	can_yazisi.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	can_yazisi.add_theme_constant_override("outline_size", 4)
	katman.add_child(can_yazisi)

	var xp_arka = ColorRect.new()
	xp_arka.color = Color(0.2, 0.2, 0.2)
	xp_arka.position = Vector2(16, 48)
	xp_arka.size = Vector2(CAN_GENISLIK, 10)
	xp_arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(xp_arka)

	xp_cubugu = ColorRect.new()
	xp_cubugu.color = Color(0.3, 0.6, 1.0)
	xp_cubugu.position = Vector2(16, 48)
	xp_cubugu.size = Vector2(0, 10)
	xp_cubugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(xp_cubugu)

	seviye_yazisi = Label.new()
	seviye_yazisi.text = "Seviye 1"
	seviye_yazisi.position = Vector2(16, 62)
	seviye_yazisi.add_theme_font_size_override("font_size", 20)
	katman.add_child(seviye_yazisi)

	malzeme_yazisi = Label.new()
	malzeme_yazisi.text = "Malzeme: 0"
	malzeme_yazisi.position = Vector2(200, 62)
	malzeme_yazisi.add_theme_font_size_override("font_size", 20)
	katman.add_child(malzeme_yazisi)

	silah_yazisi = Label.new()
	silah_yazisi.text = ""
	silah_yazisi.position = Vector2(16, 88)
	silah_yazisi.add_theme_font_size_override("font_size", 17)
	katman.add_child(silah_yazisi)

	dalga_yazisi = Label.new()
	dalga_yazisi.text = ""
	dalga_yazisi.position = Vector2(0, 108)
	dalga_yazisi.size = Vector2(648, 38)
	dalga_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dalga_yazisi.add_theme_font_size_override("font_size", 28)
	dalga_yazisi.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	dalga_yazisi.add_theme_constant_override("outline_size", 6)
	katman.add_child(dalga_yazisi)

	geri_sayim_yazisi = Label.new()
	geri_sayim_yazisi.position = Vector2(0, 360)
	geri_sayim_yazisi.size = Vector2(648, 220)
	geri_sayim_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	geri_sayim_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	geri_sayim_yazisi.add_theme_font_size_override("font_size", 120)
	geri_sayim_yazisi.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	geri_sayim_yazisi.add_theme_constant_override("outline_size", 14)
	geri_sayim_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	geri_sayim_yazisi.visible = false
	katman.add_child(geri_sayim_yazisi)

	boss_arka = ColorRect.new()
	boss_arka.color = Color(0.2, 0.2, 0.2)
	boss_arka.position = Vector2(48, 156)
	boss_arka.size = Vector2(BOSS_GENISLIK, 14)
	boss_arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_arka.visible = false
	katman.add_child(boss_arka)

	boss_cubugu = ColorRect.new()
	boss_cubugu.color = Color(0.3, 0.7, 0.3)
	boss_cubugu.position = Vector2(48, 156)
	boss_cubugu.size = Vector2(BOSS_GENISLIK, 14)
	boss_cubugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_cubugu.visible = false
	katman.add_child(boss_cubugu)

	# Sanal joystick (parmağını bastığın yerde belirir)
	joy_taban = daire_olustur(JOY_YARICAP, Color(1, 1, 1, 0.16))
	katman.add_child(joy_taban)
	joy_topuz = daire_olustur(JOY_YARICAP * 0.45, Color(1, 1, 1, 0.45))
	katman.add_child(joy_topuz)

	oyun_bitti_yazisi = Label.new()
	oyun_bitti_yazisi.text = ""
	oyun_bitti_yazisi.position = Vector2(24, 420)
	oyun_bitti_yazisi.size = Vector2(600, 200)
	oyun_bitti_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	oyun_bitti_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	oyun_bitti_yazisi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	oyun_bitti_yazisi.add_theme_font_size_override("font_size", 36)
	oyun_bitti_yazisi.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	oyun_bitti_yazisi.add_theme_constant_override("outline_size", 8)
	oyun_bitti_yazisi.visible = false
	katman.add_child(oyun_bitti_yazisi)

	yeniden_butonu = Button.new()
	yeniden_butonu.text = "Tekrar Oyna"
	yeniden_butonu.position = Vector2(164, 650)
	yeniden_butonu.size = Vector2(320, 90)
	yeniden_butonu.add_theme_font_size_override("font_size", 30)
	yeniden_butonu.visible = false
	yeniden_butonu.pressed.connect(yeniden_baslat)
	katman.add_child(yeniden_butonu)

	ana_menu_butonu = Button.new()
	ana_menu_butonu.text = "Ana Menü"
	ana_menu_butonu.position = Vector2(164, 760)
	ana_menu_butonu.size = Vector2(320, 90)
	ana_menu_butonu.add_theme_font_size_override("font_size", 30)
	ana_menu_butonu.visible = false
	ana_menu_butonu.pressed.connect(ana_menuye_don)
	katman.add_child(ana_menu_butonu)

	# Dalga arası ekran (kartlar ara_ekran.gd içinde çizilir)
	ara_paneli = ARA.new()
	ara_paneli.ana = self
	katman.add_child(ara_paneli)

	# Duraklat düğmesi (sağ üst)
	duraklat_butonu = Button.new()
	duraklat_butonu.position = Vector2(556, 22)
	duraklat_butonu.size = Vector2(76, 76)
	duraklat_butonu.add_theme_stylebox_override("normal", duraklat_stili(Color(0.30, 0.24, 0.50), 6))
	duraklat_butonu.add_theme_stylebox_override("hover", duraklat_stili(Color(0.36, 0.30, 0.58), 6))
	duraklat_butonu.add_theme_stylebox_override("pressed", duraklat_stili(Color(0.24, 0.19, 0.42), 2))
	duraklat_butonu.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	duraklat_butonu.visible = false
	duraklat_butonu.pressed.connect(duraklat_degistir)
	katman.add_child(duraklat_butonu)
	for x in [24.0, 43.0]:
		var cubuk = ColorRect.new()
		cubuk.color = Color(1, 1, 1)
		cubuk.position = Vector2(x, 20)
		cubuk.size = Vector2(10, 34)
		cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		duraklat_butonu.add_child(cubuk)

func duraklat_stili(renk, alt):
	var s = StyleBoxFlat.new()
	s.bg_color = renk
	s.set_corner_radius_all(20)
	s.border_width_bottom = alt
	s.border_color = renk.darkened(0.4)
	return s

# --- Sanal joystick ---

func daire_olustur(yaricap, renk):
	var p = Polygon2D.new()
	var noktalar = PackedVector2Array()
	for i in range(32):
		var a = TAU * float(i) / 32.0
		noktalar.append(Vector2(cos(a), sin(a)) * yaricap)
	p.polygon = noktalar
	p.color = renk
	p.visible = false
	return p

func _input(event):
	if durum != "dalga":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if duraklat_butonu.get_global_rect().has_point(event.position):
				return
			joy_aktif = true
			joy_merkez = event.position
			joy_taban.position = joy_merkez
			joy_topuz.position = joy_merkez
			joy_taban.visible = true
			joy_topuz.visible = true
			joystick_guncelle(event.position)
		else:
			joystick_sifirla()
	elif event is InputEventMouseMotion and joy_aktif:
		joystick_guncelle(event.position)

func joystick_guncelle(nokta):
	var fark = nokta - joy_merkez
	var uzunluk = fark.length()
	if uzunluk > JOY_YARICAP:
		fark = fark / uzunluk * JOY_YARICAP
	joy_topuz.position = joy_merkez + fark
	var v = fark / JOY_YARICAP
	if v.length() < 0.12:
		v = Vector2.ZERO
	$Oyuncu.joy_yon = v

func joystick_sifirla():
	joy_aktif = false
	if joy_taban != null:
		joy_taban.visible = false
		joy_topuz.visible = false
	$Oyuncu.joy_yon = Vector2.ZERO

func yeniden_baslat():
	sonraki_ekran = "karakter"
	get_tree().paused = false
	get_tree().reload_current_scene()

func ana_menuye_don():
	sonraki_ekran = "menu"
	get_tree().paused = false
	get_tree().reload_current_scene()

# Kaydet ve çık: ilerleme her dalganın başında zaten kaydedilir
func kaydet_ve_cik():
	if OS.has_feature("web"):
		ana_menuye_don()
	else:
		get_tree().quit()

# --- Duraklatma ---

func duraklat_degistir():
	if geri_sayim_aktif:
		return
	if duraklatildi:
		# Bilgi ekranı açıksa önce o kapanır
		if ara_paneli != null and ara_paneli.bilgi != "":
			ara_paneli.bilgi_kapat()
			return
		devam_et_sayimli()
	elif durum == "dalga":
		duraklatildi = true
		joystick_sifirla()
		duraklat_butonu.visible = false
		get_tree().paused = true
		menu.goster("duraklat")

# Duraklatmadan dönüş: "HAZIR OL!" ve 3-2-1 sayımından sonra oyun devam eder
func devam_et_sayimli():
	geri_sayim_aktif = true
	menu.gizle()
	geri_sayim_goster("HAZIR OL!", Color(1.0, 0.9, 0.3), 64)
	await get_tree().create_timer(0.9).timeout
	for n in [3, 2, 1]:
		geri_sayim_goster(str(n), Color(1, 1, 1), 150)
		ses_cal("para", -10.0)
		await get_tree().create_timer(0.8).timeout
	geri_sayim_gizle()
	geri_sayim_aktif = false
	duraklatildi = false
	get_tree().paused = false
	duraklat_butonu.visible = true

func geri_sayim_goster(metin, renk, boyut):
	if geri_sayim_yazisi == null:
		return
	geri_sayim_yazisi.text = metin
	geri_sayim_yazisi.add_theme_font_size_override("font_size", boyut)
	geri_sayim_yazisi.add_theme_color_override("font_color", renk)
	geri_sayim_yazisi.visible = true
	geri_sayim_yazisi.pivot_offset = geri_sayim_yazisi.size * 0.5
	geri_sayim_yazisi.scale = Vector2(1.6, 1.6)
	geri_sayim_yazisi.modulate.a = 1.0
	var tw = geri_sayim_yazisi.create_tween()
	tw.tween_property(geri_sayim_yazisi, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func geri_sayim_gizle():
	if geri_sayim_yazisi != null:
		geri_sayim_yazisi.visible = false
	geri_sayim_son = 99

# Marketten ya da duraklatma menüsünden açılan tam ekran bilgi (istatistik, silah, eşya)
func bilgi_ac(sekme):
	if duraklatildi:
		menu.gizle()
	ara_paneli.bilgi_ac(sekme)

# --- Ayarlar ---

func ayar_deger(ad):
	match ad:
		"muzik":
			return muzik_acik
		"efekt":
			return efekt_acik
		"sarsinti":
			return sarsinti_acik
		"yazilar":
			return yazilar_acik
	return false

func ayar_degistir(ad):
	match ad:
		"muzik":
			muzik_acik = not muzik_acik
		"efekt":
			efekt_acik = not efekt_acik
		"sarsinti":
			sarsinti_acik = not sarsinti_acik
		"yazilar":
			yazilar_acik = not yazilar_acik
	ayarlari_kaydet()
	ses_guncelle()

func ayarlari_yukle():
	var c = ConfigFile.new()
	if c.load(AYAR_YOLU) == OK:
		muzik_acik = c.get_value("ayar", "muzik", true)
		efekt_acik = c.get_value("ayar", "efekt", true)
		sarsinti_acik = c.get_value("ayar", "sarsinti", true)
		yazilar_acik = c.get_value("ayar", "yazilar", true)
		zorluk = clampi(int(c.get_value("ayar", "zorluk", 3)), 1, 5)

func ayarlari_kaydet():
	var c = ConfigFile.new()
	c.set_value("ayar", "muzik", muzik_acik)
	c.set_value("ayar", "efekt", efekt_acik)
	c.set_value("ayar", "sarsinti", sarsinti_acik)
	c.set_value("ayar", "yazilar", yazilar_acik)
	c.set_value("ayar", "zorluk", zorluk)
	c.save(AYAR_YOLU)

func ilerleme_yukle():
	var c = ConfigFile.new()
	if c.load(ILERLEME_YOLU) == OK:
		for k in ilerleme.keys():
			ilerleme[k] = int(c.get_value("ilerleme", k, 0))
	kilit_katman = CanvasLayer.new()
	kilit_katman.layer = 60
	kilit_katman.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(kilit_katman)

func ilerleme_kaydet():
	var c = ConfigFile.new()
	for k in ilerleme.keys():
		c.set_value("ilerleme", k, ilerleme[k])
	c.save(ILERLEME_YOLU)

func kilit_acik(tip, id):
	if KILIT_HEPSI_ACIK:
		return true
	if not KILIT_SARTLARI[tip].has(id):
		return true
	var s = KILIT_SARTLARI[tip][id]
	return int(ilerleme.get(s[0], 0)) >= int(s[1])

func kilit_sarti_metni(tip, id):
	if not KILIT_SARTLARI[tip].has(id):
		return ""
	var s = KILIT_SARTLARI[tip][id]
	return KILIT_ACIKLAMA[s[0]] % int(s[1])

func acik_kilit_listesi():
	var liste = []
	for tip in KILIT_SARTLARI.keys():
		for id in KILIT_SARTLARI[tip].keys():
			if kilit_acik(tip, id):
				liste.append(tip + ":" + id)
	return liste

# alan: "max_dalga", "oldurme", "kazan", "max_esya". mutlak true ise en büyük değer tutulur
func ilerleme_artir(alan, deger, mutlak = false):
	var once = acik_kilit_listesi()
	if mutlak:
		if deger <= int(ilerleme[alan]):
			return
		ilerleme[alan] = int(deger)
	else:
		ilerleme[alan] = int(ilerleme[alan]) + int(deger)
	ilerleme_kaydet()
	var sonra = acik_kilit_listesi()
	for a in sonra:
		if not once.has(a):
			var parca = a.split(":")
			var ad = ""
			if parca[0] == "karakter":
				ad = KARAKTERLER[parca[1]].split("\n")[0]
			else:
				ad = $Oyuncu.SILAHLAR[parca[1]]["ad"]
			kilit_banner_goster(ad, parca[0])

func oldurme_aktar():
	if oldurme_birikim > 0:
		var n = oldurme_birikim
		oldurme_birikim = 0
		ilerleme_artir("oldurme", n)
	var o = $Oyuncu
	if o.iyilesme_toplam >= 1.0:
		var h = int(o.iyilesme_toplam)
		o.iyilesme_toplam -= float(h)
		iyilesme_run += h
	ilerleme_artir("max_iyilesme", iyilesme_run, true)
	if o.alinan_hasar_toplam >= 1.0:
		var ah = int(o.alinan_hasar_toplam)
		o.alinan_hasar_toplam -= float(ah)
		ilerleme_artir("hasar_alinan", ah)
	if malzeme_toplanan > 0:
		var m = malzeme_toplanan
		malzeme_toplanan = 0
		ilerleme_artir("malzeme", m)
	ilerleme_artir("dalga_oldurme", dalga_oldurme, true)
	ilerleme_artir("max_hiz", int(o.hiz), true)

func esya_sayisi():
	var n = 0
	for id in ESYALAR.keys():
		if esya_seviyesi(id) > 0:
			n += 1
	return n

func kilit_banner_goster(ad, tip):
	if kilit_katman == null:
		return
	var etiket = "YENİ KAHRAMAN AÇILDI!"
	if tip == "silah":
		etiket = "YENİ SİLAH AÇILDI!"
	var stil = StyleBoxFlat.new()
	stil.bg_color = Color(0.10, 0.08, 0.16, 0.95)
	stil.border_color = Color(1.0, 0.82, 0.25)
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(14)
	var p = Panel.new()
	p.add_theme_stylebox_override("panel", stil)
	p.size = Vector2(520, 96)
	p.position = Vector2(64, 40.0 + 110.0 * float(kilit_katman.get_child_count()))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l1 = Label.new()
	l1.text = etiket
	l1.position = Vector2(0, 8)
	l1.size = Vector2(520, 36)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.add_theme_font_size_override("font_size", 24)
	l1.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	p.add_child(l1)
	var l2 = Label.new()
	l2.text = ad
	l2.position = Vector2(0, 46)
	l2.size = Vector2(520, 40)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.add_theme_font_size_override("font_size", 30)
	l2.add_theme_color_override("font_color", Color(1, 1, 1))
	p.add_child(l2)
	kilit_katman.add_child(p)
	ses_cal("kilit", -5.0)
	var tw = p.create_tween()
	tw.tween_interval(2.8)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)

func ses_guncelle():
	if muzik_acik:
		if not muzik_oynatici.playing:
			muzik_oynatici.play()
	else:
		muzik_oynatici.stop()

# --- Kayıt (her dalganın başında otomatik) ---

func kayit_var():
	return FileAccess.file_exists(KAYIT_YOLU)

func kayit_sil():
	if FileAccess.file_exists(KAYIT_YOLU):
		DirAccess.remove_absolute(KAYIT_YOLU)

func kayit_topla():
	var o = $Oyuncu
	var esyalar = {}
	for id in ESYALAR.keys():
		var sv = esya_seviyesi(id)
		if sv > 0:
			esyalar[id] = sv
	var silah_listesi = []
	for d in o.silahlar:
		if d == null:
			silah_listesi.append(null)
		else:
			silah_listesi.append({"id": d["id"], "seviye": d["seviye"]})
	return {
		"surum": 2, "dalga": dalga, "karakter": karakter_id, "xp": xp, "xp_gerekli": xp_gerekli,
		"seviye": seviye, "malzeme": malzeme, "xp_carpani": xp_carpani, "spawn_carpani": spawn_carpani,
		"esyalar": esyalar, "silahlar": silah_listesi,
		"hiz": o.hiz, "can_calma": o.can_calma, "yenilenme": o.yenilenme, "toplama_menzili": o.toplama_menzili,
		"maks_can": o.maks_can, "can": o.can, "sadece_yakin": o.sadece_yakin, "hasar_carpani": o.hasar_carpani,
		"atis_carpani": o.atis_carpani, "menzil_bonusu": o.menzil_bonusu, "yakin_menzil_bonusu": o.yakin_menzil_bonusu,
		"sans": o.sans, "dusman_hiz_carpani": dusman_hiz_carpani, "taret_kume": o.taret_kume,
		"ek": ek_degerler(o), "zorluk": zorluk, "sonsuz": sonsuz, "pazar": pazar_kayit,
	}

func ek_degerler(o):
	var s = {}
	for ad in EK_DEGERLER:
		s[ad] = o.get(ad)
	return s

# Dalga başında çağrılır; çıkışta bu an kaydedilmiş olur
func kayit_yaz():
	son_kayit = kayit_topla()
	var f = FileAccess.open(KAYIT_YOLU, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(son_kayit))
		f.close()

func kayit_oku():
	if not FileAccess.file_exists(KAYIT_YOLU):
		return {}
	var f = FileAccess.open(KAYIT_YOLU, FileAccess.READ)
	if f == null:
		return {}
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return v

func kayit_yukle():
	var k = kayit_oku()
	if k.is_empty() or int(k.get("surum", 1)) < 2 or not KARAKTERLER.has(k.get("karakter", "")):
		kayit_sil()
		menu.goster("menu")
		return
	var o = $Oyuncu
	karakter_id = ESKI_KARAKTER.get(k["karakter"], k["karakter"])
	karakter_adi = KARAKTERLER[karakter_id].split("\n")[0]
	o.gorunum_ayarla(karakter_id)
	dalga = int(k["dalga"])
	zorluk = clampi(int(k.get("zorluk", 3)), 1, 5)
	sonsuz = bool(k.get("sonsuz", false))
	var esyalar = k["esyalar"]
	for id in esyalar.keys():
		if ESYA_YUKSELT.has(id):
			for _i in range(int(esyalar[id])):
				o.call(ESYA_YUKSELT[id])
	var liste = k["silahlar"]
	for i in range(mini(liste.size(), o.silahlar.size())):
		var d = liste[i]
		if d != null and o.SILAHLAR.has(d["id"]):
			o.silah_ver(i, d["id"], int(d["seviye"]))
	xp = float(k["xp"])
	xp_gerekli = int(k["xp_gerekli"])
	seviye = int(k["seviye"])
	malzeme = int(k["malzeme"])
	xp_carpani = float(k["xp_carpani"])
	spawn_carpani = float(k["spawn_carpani"])
	o.hiz = float(k["hiz"])
	o.can_calma = float(k["can_calma"])
	o.yenilenme = float(k["yenilenme"])
	o.toplama_menzili = float(k["toplama_menzili"])
	o.maks_can = float(k["maks_can"])
	o.can = float(k["can"])
	o.sadece_yakin = bool(k["sadece_yakin"])
	o.hasar_carpani = float(k["hasar_carpani"])
	o.atis_carpani = float(k["atis_carpani"])
	o.menzil_bonusu = float(k["menzil_bonusu"])
	o.yakin_menzil_bonusu = float(k["yakin_menzil_bonusu"])
	o.sans = float(k["sans"])
	dusman_hiz_carpani = float(k.get("dusman_hiz_carpani", 1.0))
	o.taret_kume = bool(k.get("taret_kume", false))
	var ek = k.get("ek", {})
	for ad in ek.keys():
		if EK_DEGERLER.has(ad):
			o.set(ad, float(ek[ad]))
	if bool(k.get("pazar", false)):
		pazara_don()
	else:
		dalgayi_baslat()

# --- Ses: müzik ve efektler kodla üretilir, dosya gerekmez ---

func ses_kur():
	ses_akislari["vurus"] = ses_uret("vurus")
	ses_akislari["kritik"] = ses_uret("kritik")
	ses_akislari["hasar"] = ses_uret("hasar")
	for k in range(6):
		ses_akislari["oldu" + str(k)] = ses_uret("oldu" + str(k))
	for ad in SILAH_SES_ADLARI:
		ses_akislari[ad] = ses_uret(ad)
	for i in range(10):
		var p = AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		ses_havuzu.append(p)
	rotor_oynatici = AudioStreamPlayer.new()
	rotor_oynatici.process_mode = Node.PROCESS_MODE_ALWAYS
	var rotor_akis = ses_akislari["rotor"]
	rotor_akis.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rotor_akis.loop_begin = 0
	rotor_akis.loop_end = int(SES_HIZI * 0.5)
	rotor_oynatici.stream = rotor_akis
	rotor_oynatici.volume_db = -34.0
	add_child(rotor_oynatici)
	muzik_oynatici = AudioStreamPlayer.new()
	muzik_oynatici.process_mode = Node.PROCESS_MODE_ALWAYS
	muzik_oynatici.stream = muzik_uret()
	muzik_oynatici.volume_db = -15.0
	add_child(muzik_oynatici)

func akis_olustur(ornekler, hiz = SES_HIZI):
	var bayt = PackedByteArray()
	bayt.resize(ornekler.size() * 2)
	for i in range(ornekler.size()):
		bayt.encode_s16(i * 2, int(clamp(ornekler[i], -1.0, 1.0) * 30000.0))
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = hiz
	w.stereo = false
	w.data = bayt
	return w

func ses_uret(tur):
	var sure_s = 0.08
	if tur == "kritik":
		sure_s = 0.14
	elif tur == "hasar":
		sure_s = 0.22
	elif tur.begins_with("oldu"):
		sure_s = 0.3
	elif tur == "tabanca":
		sure_s = 0.1
	elif tur == "uzi":
		sure_s = 0.06
	elif tur == "pompali":
		sure_s = 0.28
	elif tur == "tufek":
		sure_s = 0.12
	elif tur == "keskin":
		sure_s = 0.35
	elif tur == "roketatar":
		sure_s = 0.3
	elif tur == "patlama":
		sure_s = 0.4
	elif tur == "molotof":
		sure_s = 0.28
	elif tur == "sopa":
		sure_s = 0.14
	elif tur == "boks_eldiveni":
		sure_s = 0.1
	elif tur == "pala":
		sure_s = 0.14
	elif tur == "kutu_dustu":
		sure_s = 0.35
	elif tur == "kutu_kirildi":
		sure_s = 0.18
	elif tur == "sifa":
		sure_s = 0.4
	elif tur == "sok":
		sure_s = 0.22
	elif tur == "kilit":
		sure_s = 0.7
	elif tur == "para":
		sure_s = 0.16
	elif tur == "rotor":
		sure_s = 0.5
	var n = int(SES_HIZI * sure_s)
	var o = PackedFloat32Array()
	o.resize(n)
	var faz = 0.0
	var lp = 0.0
	var groan_faz = 0.0
	var groan_lp = 0.0
	for i in range(n):
		var t = float(i) / float(n)
		var zs = t * sure_s
		var zarf = (1.0 - t) * (1.0 - t)
		var d = 0.0
		if tur == "vurus":
			faz += lerp(300.0, 90.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.45
			d = sin(faz * TAU) * 0.7 + lp * 0.7 * exp(-zs * 70.0)
		elif tur == "kritik":
			faz += lerp(500.0, 1100.0, t) / SES_HIZI
			var kare = -1.0
			if fposmod(faz, 1.0) < 0.5:
				kare = 1.0
			d = kare * 0.5 + sin(faz * TAU) * 0.3
		elif tur == "tabanca":
			faz += lerp(650.0, 160.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.35
			d = sin(faz * TAU) * 0.6 + lp * 0.7 * exp(-zs * 60.0)
		elif tur == "uzi":
			faz += lerp(520.0, 200.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.4
			d = sin(faz * TAU) * 0.5 + lp * 0.5 * exp(-zs * 90.0)
		elif tur == "pompali":
			faz += lerp(170.0, 45.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.12
			d = sin(faz * TAU) * 0.6 + lp * 1.4 * exp(-zs * 10.0)
		elif tur == "tufek":
			faz += lerp(520.0, 120.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.3
			d = sin(faz * TAU) * 0.55 + lp * 0.8 * exp(-zs * 45.0)
		elif tur == "keskin":
			faz += lerp(900.0, 80.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.5
			d = sin(faz * TAU) * 0.55 + lp * 1.0 * exp(-zs * 35.0) + sin(TAU * 55.0 * zs) * 0.3 * (1.0 - t)
		elif tur == "roketatar":
			faz += 90.0 / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * lerp(0.08, 0.3, t)
			zarf = 1.0
			d = lp * 1.3 * pow(sin(PI * t), 1.5) + sin(faz * TAU) * 0.3 * sin(PI * t)
		elif tur == "patlama":
			faz += lerp(80.0, 30.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.1
			d = lp * 1.5 * exp(-zs * 9.0) + sin(faz * TAU) * 0.8 * exp(-zs * 6.0)
		elif tur == "molotof":
			lp += (randf_range(-1.0, 1.0) - lp) * 0.1
			zarf = 1.0
			d = randf_range(-1.0, 1.0) * 0.4 * exp(-zs * 45.0) + lp * 1.2 * sin(PI * t)
		elif tur == "sopa":
			faz += lerp(260.0, 110.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * lerp(0.1, 0.25, t)
			zarf = 1.0
			d = lp * 1.2 * sin(PI * t) + sin(faz * TAU) * 0.3 * (1.0 - t)
		elif tur == "boks_eldiveni":
			faz += lerp(220.0, 70.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.3
			d = sin(faz * TAU) * 0.9 + lp * 0.3 * exp(-zs * 60.0)
		elif tur == "pala":
			faz += lerp(1100.0, 500.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.7
			d = lp * 0.6 * exp(-zs * 28.0) + sin(faz * TAU) * 0.15 * (1.0 - t)
		elif tur == "kutu_dustu":
			# Havada süzülen kutunun hışırtısı
			faz += lerp(900.0, 150.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.2
			zarf = sin(PI * t)
			d = lp * 0.9 + sin(faz * TAU) * 0.25
		elif tur == "kutu_kirildi":
			# Ahşap çatırtısı: iki kısa çatlama
			faz += lerp(240.0, 90.0, t) / SES_HIZI
			lp += (randf_range(-1.0, 1.0) - lp) * 0.6
			zarf = 1.0
			d = lp * 0.9 * exp(-zs * 40.0) + sin(faz * TAU) * 0.6 * exp(-zs * 30.0)
			if zs > 0.07:
				d += lp * 0.6 * exp(-(zs - 0.07) * 60.0)
		elif tur == "sifa":
			# Yukarı çıkan iki yumuşak çan sesi
			zarf = 1.0
			var b2 = 0.0
			var z2 = zs - 0.09
			if z2 >= 0.0:
				b2 = sin(TAU * 987.77 * z2) * exp(-z2 * 9.0)
			d = sin(TAU * 659.25 * zs) * exp(-zs * 9.0) * 0.8 + b2 * 0.8
		elif tur == "sok":
			# Elektrik çıtırtısı
			faz += lerp(1800.0, 300.0, t) / SES_HIZI
			var tes = fposmod(faz, 1.0) * 2.0 - 1.0
			d = (tes * 0.5 + randf_range(-1.0, 1.0) * 0.5) * (0.6 + 0.4 * sin(TAU * 90.0 * zs))
		elif tur == "kilit":
			# Dört notalı kısa melodi
			zarf = 1.0
			var kn = [523.25, 659.25, 783.99, 1046.5]
			var kidx = mini(3, int(zs / 0.1))
			var kzt = zs - float(kidx) * 0.1
			var kf = kn[kidx]
			d = (sin(TAU * kf * zs) + 0.3 * sin(TAU * kf * 2.0 * zs)) * exp(-kzt * 12.0) * 0.8
		elif tur == "para":
			# Madeni para tıngısı
			zarf = 1.0
			var pf = 987.77
			var pzt = zs
			if zs >= 0.06:
				pf = 1318.51
				pzt = zs - 0.06
			d = (sin(TAU * pf * zs) + 0.3 * sin(TAU * pf * 3.0 * zs)) * exp(-pzt * 25.0) * 0.8
		elif tur == "rotor":
			# Helikopter pervanesi: saniyede 12 vuruş, döngüye uygun
			zarf = 1.0
			lp += (randf_range(-1.0, 1.0) - lp) * 0.08
			var vur = pow(0.5 + 0.5 * cos(TAU * zs * 12.0), 3.0)
			d = (lp * 1.6 + sin(TAU * 60.0 * zs) * 0.5) * (0.25 + 0.75 * vur)
		elif tur.begins_with("oldu"):
			# Zombi ölüm sesi: ıslak patlama + alçak tok vuruş + kısa inleme (6 farklı varyant)
			zarf = 1.0
			var vk = int(tur.substr(4))
			var perde = [150.0, 178.0, 205.0, 132.0, 165.0, 192.0][vk]
			# Tok vuruş
			faz += lerp(120.0, 45.0, minf(1.0, zs / 0.12)) / SES_HIZI
			d = sin(faz * TAU) * 0.75 * exp(-zs * 24.0)
			# Islak sıçrama: önce parlak, sonra kararan gürültü; ikinci küçük sıçrama
			lp += (randf_range(-1.0, 1.0) - lp) * lerp(0.7, 0.1, minf(1.0, zs / 0.12))
			d += lp * 1.1 * exp(-zs * 16.0)
			if zs > 0.045 + 0.01 * float(vk % 3):
				d += lp * 0.5 * exp(-(zs - 0.045) * 38.0)
			# İnleme: aşağı kayan, titreyen testere dalga (yumuşatılmış)
			var gf = perde * lerp(1.0, 0.62, t) * (1.0 + 0.04 * sin(TAU * 17.0 * zs))
			groan_faz += gf / SES_HIZI
			var tes = fposmod(groan_faz, 1.0) * 2.0 - 1.0
			groan_lp += (tes - groan_lp) * 0.14
			d += groan_lp * 0.55 * minf(1.0, zs / 0.02) * exp(-zs * 8.5)
		else:
			faz += lerp(140.0, 55.0, t) / SES_HIZI
			var testere = fposmod(faz, 1.0) * 2.0 - 1.0
			d = testere * 0.8 + randf_range(-1.0, 1.0) * 0.2
		o[i] = d * zarf * 0.6
	return akis_olustur(o)

# 19 saniyelik atmosferik döngü: la minör, sıcak pedal, kalp atışı gibi bas, seyrek piyano tınıları, rüzgâr ve yankı
func muzik_uret():
	var adim_orn = int(MUZIK_HIZI * 0.3)
	# Am - F - C - G - Am - F - G - E
	var akorlar = [
		{"bas": 55.0, "notalar": [220.0, 261.63, 329.63]},
		{"bas": 43.65, "notalar": [174.61, 220.0, 261.63]},
		{"bas": 65.41, "notalar": [196.0, 261.63, 329.63]},
		{"bas": 49.0, "notalar": [196.0, 246.94, 293.66]},
		{"bas": 55.0, "notalar": [220.0, 261.63, 329.63]},
		{"bas": 43.65, "notalar": [174.61, 220.0, 261.63]},
		{"bas": 49.0, "notalar": [196.0, 246.94, 293.66]},
		{"bas": 41.2, "notalar": [164.81, 207.65, 246.94]},
	]
	# Tınılar: akorun notasının numarası (0-2), 3 = bir oktav üst ilk nota; -1 sessiz
	var desen_a = [0, -1, -1, 2, -1, 1, -1, -1]
	var desen_b = [2, -1, 1, -1, -1, 3, -1, 0]
	var toplam = adim_orn * 64
	var o = PackedFloat32Array()
	o.resize(toplam)
	var ruzgar = 0.0
	for adim in range(64):
		var akor_no = int(adim / 8.0)
		var akor = akorlar[akor_no]
		var adim_no = adim % 8
		var desen = desen_a
		if akor_no >= 4:
			desen = desen_b
		var nota_no = desen[adim_no]
		var pluck_f = 0.0
		if nota_no >= 0:
			if nota_no == 3:
				pluck_f = akor["notalar"][0] * 2.0
			else:
				pluck_f = akor["notalar"][nota_no] * 2.0
		for j in range(adim_orn):
			var zaman = float(j) / float(MUZIK_HIZI)
			var akor_zamani = float(adim_no * adim_orn + j) / float(MUZIK_HIZI)
			var tc = float(adim_no * adim_orn + j) / float(adim_orn * 8)
			var d = 0.0

			# Pedal: yavaş açılıp kapanan, hafif titreşimli sıcak ses
			var e = clamp(min(tc, 1.0 - tc) * 3.0, 0.0, 1.0)
			e = e * e * (3.0 - 2.0 * e)
			var pedal = 0.0
			for k in range(3):
				var nf = akor["notalar"][k]
				pedal += sin(TAU * nf * akor_zamani) + sin(TAU * nf * 1.006 * akor_zamani) + 0.3 * sin(TAU * nf * 2.0 * akor_zamani)
			d += pedal * 0.022 * e

			# Bas: kalp atışı gibi iki vuruş (adım 0 ve 3), yuvarlak ve derin
			var bt = -1.0
			if adim_no == 0:
				bt = zaman
			elif adim_no == 3:
				bt = zaman
			if bt >= 0.0:
				var benv = exp(-bt * 5.0) * min(1.0, bt / 0.012)
				d += (sin(TAU * akor["bas"] * bt) + 0.3 * sin(TAU * akor["bas"] * 2.0 * bt)) * 0.30 * benv

			# Piyano gibi seyrek tınılar
			if pluck_f > 0.0:
				var env = exp(-zaman * 5.5) * min(1.0, zaman / 0.006)
				d += (sin(TAU * pluck_f * zaman) + 0.22 * sin(TAU * pluck_f * 2.0 * zaman) + 0.08 * sin(TAU * pluck_f * 3.0 * zaman)) * 0.10 * env

			# Yumuşak davul: adım 0 ve 3'te tok vuruş, adım 6'da fırça sesi
			if (adim_no == 0 or adim_no == 3) and zaman < 0.18:
				var kt = zaman / 0.18
				d += sin(TAU * (70.0 * zaman - 150.0 * zaman * zaman)) * 0.20 * pow(1.0 - kt, 2.0)
			if adim_no == 6 and zaman < 0.12:
				d += randf_range(-1.0, 1.0) * 0.035 * pow(1.0 - zaman / 0.12, 2.0)

			# Uzaktan rüzgâr: çok kısık, yavaş dalgalanan gürültü
			ruzgar += (randf_range(-1.0, 1.0) - ruzgar) * 0.04
			d += ruzgar * 0.05 * (0.6 + 0.4 * sin(TAU * 0.13 * (float(adim * adim_orn + j) / float(MUZIK_HIZI))))

			o[adim * adim_orn + j] = d
	# Yankı: döngünün başına sarar, bu yüzden dikiş yeri duyulmaz
	var yanki = PackedFloat32Array()
	yanki.resize(toplam)
	var g1 = int(MUZIK_HIZI * 0.37)
	var g2 = int(MUZIK_HIZI * 0.61)
	var tepe = 0.001
	for i in range(toplam):
		var v = o[i] + 0.32 * o[(i - g1 + toplam) % toplam] + 0.18 * o[(i - g2 + toplam) % toplam]
		yanki[i] = v
		tepe = maxf(tepe, absf(v))
	var olcek = 0.5 / tepe
	for i in range(toplam):
		yanki[i] = yanki[i] * olcek
	var w = akis_olustur(yanki, MUZIK_HIZI)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = toplam
	return w

func ses_cal(ad, ses_db = -8.0):
	if not efekt_acik:
		return
	var simdi = Time.get_ticks_msec()
	var bekleme = 45
	if ad == "oldu":
		bekleme = 80
	if son_ses_zamani.has(ad) and simdi - son_ses_zamani[ad] < bekleme:
		return
	son_ses_zamani[ad] = simdi
	var p = ses_havuzu[ses_siradaki]
	ses_siradaki = (ses_siradaki + 1) % ses_havuzu.size()
	var anahtar = ad
	if ad == "oldu":
		anahtar = "oldu" + str(randi() % 6)
	p.stream = ses_akislari[anahtar]
	p.volume_db = ses_db
	p.pitch_scale = randf_range(0.93, 1.07)
	p.play()

# Yeni silahların sesi mevcut seslerden ödünç alınır
const SES_ESLE = {"alev_makinesi": "molotof", "gatling": "uzi", "mizrak": "pala", "balyoz": "patlama", "firlatma_bicagi": "pala", "tirpan": "sopa", "kurek": "sopa", "sok": "sok", "bicak": "pala", "ingiliz_anahtari": "pala"}
const YENI_SES_DB = {"alev_makinesi": -15.0, "gatling": -17.0, "mizrak": -13.0, "balyoz": -9.0, "firlatma_bicagi": -14.0, "tirpan": -13.0, "kurek": -13.0, "sok": -12.0, "bicak": -13.0, "ingiliz_anahtari": -13.0}

func silah_sesi_cal(id):
	if SES_ESLE.has(id):
		ses_cal(SES_ESLE[id], YENI_SES_DB[id])
		return
	ses_cal(id, SILAH_SESLERI.get(id, -10.0))

# --- Karakter ve arayüz ---

func mod_sec(sonsuz_mu):
	sonsuz_secili = sonsuz_mu

func oyunu_baslat(id, silah):
	sonsuz = sonsuz_secili
	karakter_id = id
	karakteri_uygula(id, silah)
	karakter_adi = KARAKTERLER[id].split("\n")[0]
	dalgayi_baslat()

# Sonsuz moda geçişte markette kaydedilmiş oyunu markete geri getirir
func pazara_don():
	ortam_ayarla()
	$Oyuncu.position = OYUNCU_BASLANGIC
	kamera.reset_smoothing()
	joystick_sifirla()
	menu.gizle()
	duraklatildi = false
	enkaz_kontrol()
	ses_guncelle()
	arayuzu_guncelle()
	dalga_bitir()

# Menüden sonra (ya da kayıttan dönünce) mevcut dalgayı başlatır
func dalgayi_baslat():
	var o = $Oyuncu
	ortam_ayarla()
	kalan = dalga_suresi(dalga)
	spawn_birikim = 0.0
	kutu_sayaci = 1.0
	geri_sayim_son = 99
	enkaz_kontrol()
	o.dalga_hasar_aldi = false
	dalga_oldurme = 0
	o.position = OYUNCU_BASLANGIC
	kamera.reset_smoothing()
	joystick_sifirla()
	o.yardimcilari_kur()
	dalga_kuyrugunu_kur()
	menu.gizle()
	ara_paneli.visible = false
	durum = "dalga"
	duraklatildi = false
	duraklat_butonu.visible = true
	get_tree().paused = false
	ses_guncelle()
	arayuzu_guncelle()
	kayit_yaz()
	dalga_ozel_baslat()
	if dalga == 1 and DENEME_ILK_TUR:
		deneme_zombileri()

# Deneme: ilk dalgada her zombi türünden bir tane çıkar (denemeyi bitirince DENEME_ILK_TUR = false yap)
func deneme_zombileri():
	var turler = ["yakin", "hizli", "uzak", "elit", "zirhli", "patlayici", "kirli"]
	var oy = $Oyuncu.position
	var alan0 = $Oyuncu.ZEMIN_BASLANGIC
	var alan1 = alan0 + $Oyuncu.ZEMIN_BOYUT
	for i in range(turler.size()):
		var aci = TAU * float(i) / float(turler.size())
		var konum = oy + Vector2(cos(aci), sin(aci)) * 340.0
		konum = konum.clamp(alan0 + Vector2(70, 70), alan1 - Vector2(70, 70))
		bekleyen_spawnlar.append({"dugum": isaret_olustur(konum), "sure": ISARET_SURESI + 0.6, "konum": konum, "tur": turler[i]})

# Dalga ilerledikçe hava kararır, boss dalgasında kızıllaşır
func ortam_ayarla():
	if ortam == null:
		return
	var k = clampf(float(dalga - 1) / float(TOPLAM_DALGA - 1), 0.0, 1.0)
	var renk = Color(1.0, 1.0, 1.0).lerp(Color(0.74, 0.72, 0.84), k)
	if dalga == TOPLAM_DALGA:
		renk = Color(0.88, 0.68, 0.66)
	elif dalga > TOPLAM_DALGA:
		var kk = clampf(float(dalga - TOPLAM_DALGA) / 30.0, 0.0, 1.0)
		renk = Color(0.66, 0.54, 0.62).lerp(Color(0.46, 0.30, 0.38), kk)
	ortam.color = renk

func karakteri_uygula(id, silah = "tabanca"):
	var o = $Oyuncu
	if not o.SILAHLAR.has(silah):
		silah = "tabanca"
	hasarsiz_seri = 0
	iyilesme_run = 0
	dalga_oldurme = 0
	o.silah_ver(0, silah)
	match id:
		"doktor":
			o.yenilenme = 0.4
			o.atis_carpani = 0.85
		"kosucu":
			o.hiz = 240.0
			o.dururken_zirh = -50.0
		"boksor":
			o.kacinma += 10.0
			o.itme_sansi = 0.25
			o.hasar_carpani = 0.8
			o.menzil_bonusu -= 12.0
		"asker":
			o.hasar_carpani = 1.4
			o.atis_carpani = 1.4
			o.toplama_menzili += 20.0
			spawn_carpani = 1.6
		"ihtiyar":
			o.hiz = 180.0
			o.hasar_carpani = 0.9
			spawn_carpani = 0.8
		"ciftci":
			o.toplama_menzili += 45.0
			o.malzeme_hasar_orani = 0.03
			o.esya_indirimi = 0.08
			o.maks_can = o.maks_can * 0.85
			o.can = o.maks_can
		"muhendis":
			o.taret_yukselt()
			o.taret_kume = true
			o.hasar_carpani = 0.7
		"profesor":
			xp_carpani = 1.3
			o.sans += 10.0
			o.zirh_puani -= 10.0
		"gurultucu":
			o.hasar_carpani = 1.25
			o.malzeme_bonus = 1.2
			o.alinan_hasar_carpani = 1.15
			spawn_carpani = 1.4
		"hayalet":
			o.kacinma += 40.0
			o.kacinma_azami = 80.0
			o.zirh_puani = -80.0
		"mazosist":
			o.hasar_carpani = 0.3
			o.alinca_hasar_artisi = 0.05
			o.maks_can += 10.0
			o.can = o.maks_can
			o.yenilenme = 2.0
			o.zirh_puani = 8.0
	o.gorunum_ayarla(id)

# Kayda yazılan karakter/özellik değerleri (eşyalardan ayrı tutulur)
const EK_DEGERLER = ["kacinma", "kacinma_azami", "zirh_puani", "muhendislik", "dururken_zirh", "menzilli_hasar",
	"malzeme_hasar_orani", "alinca_hasar_artisi", "esya_indirimi", "yakin_itme",
	"kritik_sans", "kritik_carpani", "itme_sansi", "alinan_hasar_carpani", "malzeme_bonus"]

func silah_hud_metni():
	var o = $Oyuncu
	var t = ""
	for i in range(o.silahlar.size()):
		var d = o.silahlar[i]
		if d == null:
			t += "-  "
		else:
			t += "%s%d  " % [o.SILAHLAR[d["id"]]["ad"].substr(0, 3), d["seviye"]]
	return t

func arayuzu_guncelle():
	var oran = clamp($Oyuncu.can / $Oyuncu.maks_can, 0.0, 1.0)
	can_cubugu.size.x = CAN_GENISLIK * oran
	can_yazisi.text = "%d / %d" % [maxi(0, ceili($Oyuncu.can)), int($Oyuncu.maks_can)]
	xp_cubugu.size.x = CAN_GENISLIK * clamp(float(xp) / float(xp_gerekli), 0.0, 1.0)
	seviye_yazisi.text = "Seviye " + str(seviye)
	malzeme_yazisi.text = "Malzeme: " + str(malzeme)
	silah_yazisi.text = silah_hud_metni()
	if is_instance_valid(boss):
		boss_cubugu.size.x = BOSS_GENISLIK * clamp(boss.can / boss.maks_can, 0.0, 1.0)

func istatistik_metni():
	var o = $Oyuncu
	var t = "İSTATİSTİKLER\n"
	t += "Karakter: %s   Seviye: %d\n" % [karakter_adi, seviye]
	t += "Can: %d / %d\n" % [maxi(0, ceili(o.can)), int(o.maks_can)]
	t += "Hasar: %+d%%   Atış hızı: %+d%%\n" % [int(round((o.hasar_carpani - 1.0) * 100.0)), int(round((o.atis_carpani - 1.0) * 100.0))]
	t += "Hareket hızı: %d   Toplama menzili: %d\n" % [int(o.hiz), int(o.toplama_menzili)]
	t += "Can çalma: %%%d   Yenilenme: %.1f /sn\n" % [int(o.can_calma), o.yenilenme]
	t += "XP kazancı: %%%d   Kritik: %%%d\n" % [int(round(xp_carpani * 100.0)), int(round(o.kritik_orani() * 100.0))]
	t += "Şans: %d   Zırh: %%%d\n" % [int(o.sans), int(round(o.zirh_orani() * 100.0))]
	for i in range(o.silahlar.size()):
		var d = o.silahlar[i]
		if d == null:
			t += "Silah %d: (boş)\n" % (i + 1)
		else:
			t += "Silah %d: %s  Sv.%d\n" % [i + 1, o.SILAHLAR[d["id"]]["ad"], d["seviye"]]
			t += "   " + o.silah_bilgi_metni(d["id"], d["seviye"]) + "\n"

	var parcalar = []
	for id in ESYALAR.keys():
		var sv = esya_seviyesi(id)
		if sv > 0:
			parcalar.append("%s %d" % [ESYALAR[id]["kisa"], sv])
	if parcalar.is_empty():
		t += "Eşyalar: (yok)\n"
	else:
		t += "Eşyalar:\n"
		var satir = ""
		for i in range(parcalar.size()):
			satir += parcalar[i]
			if i % 3 == 2 or i == parcalar.size() - 1:
				t += "   " + satir + "\n"
				satir = ""
			else:
				satir += "  |  "
	t += "Malzeme: %d" % malzeme
	return t

# --- Zorluk ve sonsuz mod yardımcıları ---

func sonsuz_k():
	return maxi(0, dalga - TOPLAM_DALGA)

func zombi_can_carpani():
	return float(ZORLUK[zorluk]["can"]) * (1.0 + SONSUZ_CAN_ARTIS * float(sonsuz_k()))

func zombi_hasar_carpani():
	return float(ZORLUK[zorluk]["hasar"]) * (1.0 + SONSUZ_HASAR_ARTIS * float(sonsuz_k()))

func zombi_hiz_carpani():
	var e = minf(SONSUZ_HIZ_AZAMI, 1.0 + SONSUZ_HIZ_ARTIS * float(sonsuz_k()))
	return dusman_hiz_carpani * float(ZORLUK[zorluk]["hiz"]) * e

func maks_dusman():
	if dalga > TOPLAM_DALGA:
		return mini(SONSUZ_MAKS_DUSMAN, MAKS_DUSMAN + 2 * sonsuz_k())
	return MAKS_DUSMAN

func dalga_etiketi():
	if dalga > TOPLAM_DALGA:
		return "SONSUZ " + str(dalga)
	return "Dalga " + str(dalga)

# 21. dalgadan sonrası için olaylar: her dalga farklı bir tehlike getirir
func sonsuz_olaylar(d):
	var liste = []
	if d % 3 == 0:
		liste.append("suru")
	if d % 4 == 0:
		liste.append("bomba")
	if d % 5 == 0:
		liste.append("elit")
	if d % 7 == 0:
		liste.append("zehir")
	return liste

# Dalganın zombi tablosu. 20. dalgaya kadar sabit tablo, sonrası kendiliğinden üretilir
func dalga_satiri(d):
	if d <= TOPLAM_DALGA:
		return DALGA_TABLOSU[d].duplicate()
	var k = d - TOPLAM_DALGA
	var f = 1.0 + 0.05 * float(k)
	var satir = {
		"yakin": 30.0 * f, "hizli": 34.0 * f, "uzak": 20.0 * f, "zirhli": 24.0 * f,
		"patlayici": 22.0 * f, "kirli": 20.0 * f, "surunen": 8.0 + float(k),
		"elit": minf(18.0, 6.0 + floor(float(k) / 2.0)),
	}
	for olay in sonsuz_olaylar(d):
		if olay == "suru":
			satir["hizli"] = satir["hizli"] * 1.7
			satir["yakin"] = satir["yakin"] * 1.2
		elif olay == "bomba":
			satir["patlayici"] = satir["patlayici"] * 2.0
		elif olay == "elit":
			satir["elit"] = minf(24.0, satir["elit"] * 2.0)
		elif olay == "zehir":
			satir["kirli"] = satir["kirli"] * 2.0
			satir["uzak"] = satir["uzak"] * 1.5
	for ad in satir.keys():
		satir[ad] = int(round(float(satir[ad])))
	return satir

func dalga_ozel_baslat():
	if dalga == TOPLAM_DALGA:
		boss_olustur()
		return
	elitleri_planla()
	if dalga > TOPLAM_DALGA:
		sonsuz_olay_bildir()

func sonsuz_olay_bildir():
	var olaylar = sonsuz_olaylar(dalga)
	var ad = []
	for o in olaylar:
		ad.append(SONSUZ_OLAY_AD[o])
	var baslik = "SONSUZ DALGA " + str(dalga)
	if olaylar.size() >= 3:
		baslik += "\nKIYAMET!"
	elif not ad.is_empty():
		baslik += "\n" + " ".join(ad)
	banner_goster(baslik, Color(1.0, 0.5, 0.35), 3.2)
	if dalga % 10 == 0:
		boss_olustur(true)

func banner_goster(metin, renk, sure = 3.0):
	var l = Label.new()
	l.text = metin
	l.position = Vector2(0, 230)
	l.size = Vector2(648, 120)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(l)
	var tw = create_tween()
	tw.tween_interval(sure)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)

func dalga_suresi(d):
	return min(EN_UZUN_DALGA, ILK_DALGA_SURESI + SURE_ARTISI * (d - 1))

func _process(delta):
	sayilari_isle(delta)
	efektleri_isle(delta)
	sarsintiyi_isle(delta)

	if durum == "final":
		final_isle(delta)
		return
	if durum == "bitti":
		if Input.is_physical_key_pressed(KEY_R):
			yeniden_baslat()
		return
	if durum != "dalga":
		return

	arayuzu_guncelle()
	# Can bittiyse defibrilatör varsa dirilir, yoksa oyun biter
	if $Oyuncu.can <= 0.0 and not $Oyuncu.diril():
		bitir()
		return

	dusman_sayisi = get_tree().get_nodes_in_group("dusman").size()
	orblari_isle(delta)
	kutu_isle(delta)

	var boss_dalgasi = (dalga == TOPLAM_DALGA)
	if not boss_dalgasi:
		kalan -= delta
		dalga_yazisi.text = dalga_etiketi() + "   |   " + str(int(ceil(kalan)))
		var son_saniye = int(ceil(kalan))
		if kalan > 0.0 and son_saniye <= 5 and son_saniye != geri_sayim_son:
			geri_sayim_son = son_saniye
			geri_sayim_goster(str(son_saniye), Color(1.0, 0.45, 0.35), 130)
			ses_cal("para", -11.0)
		if kalan <= 0.0:
			dalga_bitir()
			return
	else:
		dalga_yazisi.text = dalga_etiketi() + "   |   BOSS"

	# Dalga tablosundaki zombiler dalga süresine yayılarak gruplar halinde gelir
	if dalga_kuyrugu.size() > 0:
		var yayilma_suresi = 40.0
		if not boss_dalgasi:
			yayilma_suresi = maxf(10.0, dalga_suresi(dalga) * 0.85)
		spawn_birikim = minf(spawn_birikim + float(dalga_toplam) / yayilma_suresi * delta, 10.0)
		var grup = mini(sonraki_grup, dalga_kuyrugu.size())
		# Sınıra yaklaşıldıysa ölenin yerine hemen yenisi gelsin: boşluk kadar küçük grup
		var bosluk = maks_dusman() - (dusman_sayisi + bekleyen_spawnlar.size())
		if bosluk >= 1 and bosluk < grup:
			grup = bosluk
		if spawn_birikim >= float(grup):
			if spawn_planla(grup):
				spawn_birikim -= float(grup)
				if dalga > TOPLAM_DALGA:
					sonraki_grup = randi_range(3, 6)
				else:
					sonraki_grup = randi_range(2, 4)
	spawnlari_isle(delta)

# --- Düşman çıkışı: haritanın her yerinde, önce kırmızı çarpı belirir ---

func dalga_kuyrugunu_kur():
	dalga_kuyrugu.clear()
	spawn_birikim = 0.0
	var satir = dalga_satiri(dalga)
	var zsayi = float(ZORLUK[zorluk]["sayi"])
	for tur in satir.keys():
		if tur == "elit":
			continue
		var n = int(round(float(satir[tur]) * spawn_carpani * zsayi))
		for _i in range(n):
			dalga_kuyrugu.append(tur)
	dalga_kuyrugu.shuffle()
	dalga_toplam = dalga_kuyrugu.size()

# Kuyruktan "adet" zombiyi, haritada tek bir noktanın çevresinde doğurur. Yer yoksa false döner
func spawn_planla(adet):
	var sayi = get_tree().get_nodes_in_group("dusman").size() + bekleyen_spawnlar.size()
	if sayi + adet > maks_dusman():
		return false
	var oy = $Oyuncu.position
	var alan0 = $Oyuncu.ZEMIN_BASLANGIC
	var alan1 = alan0 + $Oyuncu.ZEMIN_BOYUT
	var merkez = oy
	for _i in range(12):
		merkez = oy + Vector2(randf_range(-380.0, 380.0), randf_range(-620.0, 620.0))
		merkez = merkez.clamp(alan0 + Vector2(70, 70), alan1 - Vector2(70, 70))
		# Oyuncunun hemen dibinde çıkmasın
		if merkez.distance_to(oy) > 220.0 and not $Oyuncu.pistte_mi(merkez, 100.0):
			break
	for k in range(adet):
		var konum = merkez
		if k > 0:
			konum = merkez + Vector2(randf_range(-70.0, 70.0), randf_range(-70.0, 70.0))
		konum = konum.clamp(alan0 + Vector2(40, 40), alan1 - Vector2(40, 40))
		var tur = dalga_kuyrugu.pop_back()
		bekleyen_spawnlar.append({"dugum": isaret_olustur(konum), "sure": ISARET_SURESI, "konum": konum, "tur": tur})
	return true

func tur_sayisi(ad):
	var n = 0
	for z in get_tree().get_nodes_in_group("dusman"):
		if z.tur == ad:
			n += 1
	return n

func isaret_olustur(konum):
	var n = Node2D.new()
	n.position = konum
	n.z_index = 2
	for aci in [PI / 4.0, -PI / 4.0]:
		var r = ColorRect.new()
		r.color = Color(1.0, 0.2, 0.2, 0.75)
		r.size = Vector2(30, 5)
		r.position = Vector2(-15, -2.5)
		r.pivot_offset = Vector2(15, 2.5)
		r.rotation = aci
		n.add_child(r)
	add_child(n)
	return n

func spawnlari_isle(delta):
	for i in range(bekleyen_spawnlar.size() - 1, -1, -1):
		var s = bekleyen_spawnlar[i]
		s["sure"] -= delta
		var n = s["dugum"]
		n.modulate.a = 0.45 + 0.4 * abs(sin(s["sure"] * 12.0))
		var kucul = 0.8 + 0.4 * clamp(s["sure"] / ISARET_SURESI, 0.0, 1.0)
		n.scale = Vector2(kucul, kucul)
		if s["sure"] <= 0.0:
			n.queue_free()
			dusman_dogur(s["konum"], s["tur"])
			bekleyen_spawnlar.remove_at(i)

func spawnlari_temizle():
	for s in bekleyen_spawnlar:
		s["dugum"].queue_free()
	bekleyen_spawnlar.clear()
	spawn_birikim = 0.0

func dusman_dogur(konum, tur, dalga_ayar = 0):
	var d = DUSMAN.instantiate()
	d.tur = tur
	d.dalga_no = max(1, dalga - dalga_ayar)
	d.hiz_carpani = zombi_hiz_carpani()
	d.can_carpani = zombi_can_carpani()
	d.hasar_carpani = zombi_hasar_carpani()
	d.position = konum
	d.hedef = $Oyuncu
	add_child(d)

# --- Vuruş hissi: hasar sayıları, sesler, patlama efektleri ve ekran sarsıntısı ---

func vurus_efekti(konum, miktar, kritik = false):
	var metin = ("%.1f" % miktar).trim_suffix(".0")
	if kritik:
		if yazilar_acik:
			metin_goster(konum, metin + "!", Color(1.0, 0.55, 0.1), 24)
		sars(VURUS_SARSINTISI * 2.5)
		ses_cal("kritik", -6.0)
	else:
		if yazilar_acik and (miktar >= 1.0 or randf() < 0.2):
			metin_goster(konum, metin, Color(1.0, 0.95, 0.6))
		sars(VURUS_SARSINTISI)
		ses_cal("vurus", -10.0)

func oyuncu_vuruldu(konum, miktar):
	sayi_goster(konum, miktar, Color(1.0, 0.3, 0.3))
	sars(OYUNCU_SARSINTISI)
	ses_cal("hasar", -4.0)

func sayi_goster(konum, miktar, renk):
	metin_goster(konum, ("%.1f" % miktar).trim_suffix(".0"), renk)

func metin_goster(konum, metin, renk, boyut = 16):
	if sayilar.size() > 24:
		return
	var l = Label.new()
	l.text = metin
	l.position = konum + Vector2(randf_range(-10.0, 10.0) - 8.0, -26.0)
	l.z_index = 20
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	add_child(l)
	sayilar.append({"dugum": l, "omur": 0.6})

func sayilari_isle(delta):
	for i in range(sayilar.size() - 1, -1, -1):
		var s = sayilar[i]
		s["omur"] -= delta
		var l = s["dugum"]
		l.position.y -= 40.0 * delta
		l.modulate.a = clamp(s["omur"] / 0.6, 0.0, 1.0)
		if s["omur"] <= 0.0:
			l.queue_free()
			sayilar.remove_at(i)

func sayilari_temizle():
	for s in sayilar:
		s["dugum"].queue_free()
	sayilar.clear()

# Ölen zombinin yere bıraktığı yeşil leke (1-2 saniye sonra söner)
func leke_birak(konum, tur):
	if get_tree().get_nodes_in_group("leke").size() > 36:
		return
	var yaricap = 20.0
	var renk = Color(0.42, 0.72, 0.18)
	match tur:
		"zirhli":
			yaricap = 24.0
			renk = Color(0.40, 0.58, 0.30)
		"surunen":
			yaricap = 17.0
		"elit":
			yaricap = 32.0
			renk = Color(0.60, 0.40, 0.20)
		"boss":
			yaricap = 46.0
			renk = Color(0.45, 0.30, 0.55)
		"uzak":
			renk = Color(0.60, 0.82, 0.15)
		"hizli":
			yaricap = 12.0
			renk = Color(0.55, 0.30, 0.25)
		"kirli":
			renk = Color(0.35, 0.85, 0.2)
		"bombaci":
			renk = Color(0.35, 0.55, 0.25)
		"patlayici":
			renk = Color(0.5, 0.35, 0.2)
		"elit_patlayici":
			yaricap = 30.0
			renk = Color(0.45, 0.3, 0.2)
	var l = LekeCizim.new()
	l.position = konum + Vector2(0.0, 10.0)
	l.yaricap = yaricap
	l.renk = renk
	l.z_index = -1
	l.add_to_group("leke")
	add_child(l)

# Tükürükçü: hedef noktada önce uyarı çemberi, sonra tükürük düşer
# Yere düşen alan hasarı: patlama, bomba ve tankın yere vurması. Önce uyarı çemberi, sonra hasar
func yer_hasari(konum, yaricap, hasar, sure, tur, kaynak = Vector2.ZERO, itme = 0.0):
	var y = YerHasari.new()
	y.itme = itme
	y.position = konum
	y.yaricap = yaricap
	y.hasar = hasar
	y.sure = sure
	y.tur = tur
	y.kaynak = kaynak - konum
	y.ana = self
	y.oyuncu = $Oyuncu
	y.z_index = -1
	y.add_to_group("yerhasari")
	add_child(y)
	return y

# Kirli zombinin bıraktığı kısa ömürlü zehir dumanı
func zehir_birak(konum, hasar_degeri = 3.0):
	if get_tree().get_nodes_in_group("zehir").size() >= 40:
		return
	var z = ZehirDumani.new()
	z.position = konum
	z.oyuncu = $Oyuncu
	z.hasar = hasar_degeri
	z.z_index = -1
	z.add_to_group("zehir")
	add_child(z)

func tukuruk_at(kaynak, hedef_nokta, hasar):
	var t = TukurukDamla.new()
	t.position = hedef_nokta
	t.kaynak = kaynak - hedef_nokta
	t.hasar = hasar
	t.oyuncu = $Oyuncu
	t.z_index = -1
	t.add_to_group("tukuruk")
	add_child(t)

func efekt_goster(konum, yaricap, renk):
	var p = Polygon2D.new()
	var noktalar = PackedVector2Array()
	for i in range(28):
		var a = TAU * float(i) / 28.0
		noktalar.append(Vector2(cos(a), sin(a)) * yaricap)
	p.polygon = noktalar
	p.color = renk
	p.position = konum
	p.z_index = 5
	p.scale = Vector2(0.5, 0.5)
	add_child(p)
	var tw = p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "scale", Vector2(1.1, 1.1), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(p.queue_free)

func efektleri_isle(delta):
	for i in range(efektler.size() - 1, -1, -1):
		var e = efektler[i]
		e["omur"] -= delta
		if e["omur"] <= 0.0:
			e["dugum"].queue_free()
			efektler.remove_at(i)

func efektleri_temizle():
	for e in efektler:
		e["dugum"].queue_free()
	efektler.clear()

func sars(siddet):
	if not sarsinti_acik:
		return
	sarsinti = max(sarsinti, siddet)

func sarsintiyi_isle(delta):
	if sarsinti > 0.0:
		kamera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * sarsinti
		sarsinti = max(0.0, sarsinti - delta * 30.0)
	else:
		kamera.offset = Vector2.ZERO

func bitir():
	durum = "bitti"
	geri_sayim_gizle()
	oldurme_aktar()
	ilerleme_artir("max_dalga", maxi(0, dalga - 1), true)
	oyun_bitti_yazisi.text = "ZOMBİLER KAZANDI"
	if sonsuz and dalga > TOPLAM_DALGA:
		ilerleme_artir("sonsuz_rekor", dalga, true)
		oyun_bitti_yazisi.text = "ZOMBİLER KAZANDI\nSonsuz Mod: Dalga %d\nRekor: Dalga %d" % [dalga, int(ilerleme["sonsuz_rekor"])]
	oyun_bitti_yazisi.visible = true
	yeniden_butonu.visible = true
	ana_menu_butonu.visible = true
	duraklat_butonu.visible = false
	kayit_sil()
	joystick_sifirla()
	$Oyuncu.silah_gizli = true
	if $Oyuncu.sprite != null:
		$Oyuncu.sprite.silahlar = []
	$Oyuncu.set_physics_process(false)
	get_tree().call_group("dusman", "set_physics_process", false)

func boss_oldu():
	ses_cal("oldu", -6.0)
	if dalga > TOPLAM_DALGA:
		# Sonsuz moddaki ara boss: dalga devam eder, ödül verir
		boss_arka.visible = false
		boss_cubugu.visible = false
		boss = null
		malzeme += 40
		banner_goster("BOSS ÖLDÜ!\n+40 malzeme", Color(0.6, 1.0, 0.5), 2.5)
		return
	oldurme_aktar()
	ilerleme_artir("max_dalga", TOPLAM_DALGA, true)
	ilerleme_artir("max_esya", esya_sayisi(), true)
	ilerleme_artir("kazan", 1)
	if zorluk >= 3:
		ilerleme_artir("kazan_zorluk3", 1)
	if karakter_id == "muhendis":
		ilerleme_artir("kazan_muhendis", 1)
	kayit_sil()
	joystick_sifirla()
	boss_arka.visible = false
	boss_cubugu.visible = false
	duraklat_butonu.visible = false
	$Oyuncu.set_physics_process(false)
	get_tree().call_group("dusman", "queue_free")
	for orb in orblar:
		orb.queue_free()
	orblar.clear()
	final_baslat()

# --- Final: helikopter gelir, askerler iner, karakter eve döner ---

func final_baslat():
	durum = "final"
	$Oyuncu.silah_gizli = true
	if $Oyuncu.sprite != null:
		$Oyuncu.sprite.silahlar = []
	if efekt_acik and rotor_oynatici != null:
		rotor_oynatici.volume_db = -34.0
		rotor_oynatici.play()
	if ortam != null:
		ortam.color = Color(1.0, 0.96, 0.88)
	final_t = 0.0
	final_olay = 0
	final_kurban = 0
	final_kurban_t = 0.0
	final_kalkis = 17.0
	if sonsuz:
		final_kalkis = 9999.0
	final_zoom = KAMERA_YAKINLIK
	var o = $Oyuncu
	o.yardimcilari_temizle()
	for c in get_children():
		if c.scene_file_path == "res://mermi.tscn":
			c.queue_free()
	get_tree().call_group("tukuruk", "queue_free")
	get_tree().call_group("yerhasari", "queue_free")
	get_tree().call_group("zehir", "queue_free")
	final_pist = o.ZEMIN_BASLANGIC + o.ZEMIN_BOYUT / 2.0
	final_oyuncu_hedef = final_pist + Vector2(-130.0, 70.0)
	final_yuru_hiz = clampf(o.position.distance_to(final_oyuncu_hedef) / 4.2, 250.0, 900.0)
	final_heli = HelikopterCizim.new()
	final_heli.position = final_pist + Vector2(1500.0, -1500.0)
	final_heli.yukseklik = 420.0
	final_heli.z_index = 30
	add_child(final_heli)
	final_karartma = ColorRect.new()
	final_karartma.color = Color(0, 0, 0, 0)
	final_karartma.position = Vector2(-1500, -1500)
	final_karartma.size = Vector2(3648, 4152)
	final_karartma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(final_karartma)
	final_gec_butonu = Button.new()
	final_gec_butonu.text = "Geç ▶"
	final_gec_butonu.position = Vector2(500, 1084)
	final_gec_butonu.size = Vector2(132, 52)
	final_gec_butonu.add_theme_font_size_override("font_size", 22)
	final_gec_butonu.pressed.connect(final_bitir)
	katman.add_child(final_gec_butonu)

func final_balon_yap(metin, konum, genislik, boyut):
	if final_balon != null:
		final_balon.queue_free()
	var satir = metin.count("\n") + 1
	var yukseklik = float(satir) * float(boyut) * 1.4 + 16.0
	var stil = StyleBoxFlat.new()
	stil.bg_color = Color(1, 1, 1)
	stil.border_color = Color(0.169, 0.114, 0.102)
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(12)
	var p = Panel.new()
	p.add_theme_stylebox_override("panel", stil)
	p.size = Vector2(genislik, yukseklik)
	p.position = konum - Vector2(genislik * 0.5, yukseklik + 8.0)
	p.z_index = 40
	var l = Label.new()
	l.text = metin
	l.position = Vector2(6, 6)
	l.size = Vector2(genislik - 12.0, yukseklik - 12.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", Color(0.12, 0.09, 0.16))
	p.add_child(l)
	add_child(p)
	final_balon = p

# Sonsuz mod: karakter bir askeri öldürür
func sonsuz_asker_oldur(kz):
	kz.visible = false
	efekt_goster(kz.position, 50.0, Color(0.85, 0.1, 0.1, 0.8))
	leke_birak(kz.position, "yakin")
	ses_cal("oldu", -4.0)
	ses_cal("vurus", -6.0)
	sars(5.0)

func final_balon_kaldir():
	if final_balon != null:
		final_balon.queue_free()
		final_balon = null

func final_isle(delta):
	final_t += delta
	var t = final_t
	var o = $Oyuncu
	var pist = final_pist
	if rotor_oynatici != null and rotor_oynatici.playing and final_heli != null:
		var mesafe = final_heli.position.distance_to(o.position)
		rotor_oynatici.volume_db = lerpf(-8.0, -34.0, clampf(mesafe / 2000.0, 0.0, 1.0))

	# Helikopter: gelir, iner, bekler, kalkar
	if t < 4.6:
		var u = t / 4.6
		var e = 1.0 - pow(1.0 - u, 3.0)
		final_heli.position = (pist + Vector2(1500.0, -1500.0)).lerp(pist, e)
		final_heli.yukseklik = 420.0 * (1.0 - e)
	elif t >= final_kalkis and not sonsuz:
		var u2 = clampf((t - final_kalkis) / 3.6, 0.0, 1.0)
		var e2 = u2 * u2
		final_heli.position = pist + Vector2(-700.0, -900.0) * e2
		final_heli.yukseklik = 560.0 * e2
	else:
		final_heli.position = pist
		final_heli.yukseklik = 0.0

	# Karakter helikopterin yanına yürür, sonunda kapıdan biner
	var kapi = pist + Vector2(0.0, 40.0)
	if o.visible:
		var hedef = final_oyuncu_hedef
		var hiz = final_yuru_hiz
		if sonsuz and final_olay == 8 and final_kurban < final_askerler.size():
			# Sonsuz mod: karakter askerlerin üstüne koşar
			hedef = final_askerler[final_kurban].position + Vector2(-34.0, 0.0)
			hiz = 640.0
		elif t >= 14.4 and not sonsuz:
			hedef = kapi
			hiz = 200.0
		var fark = hedef - o.position
		if fark.length() > 4.0:
			o.position += fark.normalized() * minf(hiz * delta, fark.length())
			if o.sprite != null:
				if fark.x < 0.0:
					o.sprite.yon_x = -1.0
				else:
					o.sprite.yon_x = 1.0
				o.sprite.hareket_orani = 1.0
		else:
			if o.sprite != null:
				o.sprite.hareket_orani = 0.0
				if final_olay >= 1 and final_olay < 5:
					o.sprite.yon_x = 0.0
			if t >= 14.4 and not sonsuz:
				o.visible = false

	# Helikopterin kapısı açılır, askerler iner
	if t >= 5.0 and final_askerler.is_empty():
		final_heli.kapi = true
		var yerler = [Vector2(40.0, 120.0), Vector2(-40.0, 150.0), Vector2(105.0, 105.0)]
		for k in range(3):
			var a = CIZIM.new()
			a.id = "asker"
			a.scale = Vector2(0.62, 0.62)
			a.position = pist + Vector2(0.0, 30.0)
			a.z_index = 5
			add_child(a)
			final_askerler.append(a)
			final_asker_hedef.append(pist + yerler[k])
	for k in range(final_askerler.size()):
		var a2 = final_askerler[k]
		if not a2.visible:
			continue
		var h2 = final_asker_hedef[k]
		if t >= 14.4 and not sonsuz:
			h2 = kapi
		var f2 = h2 - a2.position
		if f2.length() > 4.0:
			a2.position += f2.normalized() * minf(170.0 * delta, f2.length())
			if f2.x < 0.0:
				a2.yon_x = -1.0
			else:
				a2.yon_x = 1.0
			a2.hareket_orani = 1.0
		else:
			a2.hareket_orani = 0.0
			a2.yon_x = -1.0
			if t >= 14.4 and not sonsuz:
				a2.visible = false

	# Konuşmalar, yüze yakınlaşma
	if final_olay == 0 and t >= 6.0 and not final_askerler.is_empty():
		final_balon_yap("Merak etme,\nseni kurtarmaya geldik!", final_askerler[0].position + Vector2(0.0, -62.0), 230.0, 16)
		final_olay = 1
	elif final_olay == 1:
		if final_balon != null and not final_askerler.is_empty():
			final_balon.position = final_askerler[0].position + Vector2(0.0, -62.0) - Vector2(final_balon.size.x * 0.5, final_balon.size.y + 8.0)
		if t >= 8.6:
			final_balon_kaldir()
			if o.sprite != null:
				o.sprite.ifade = "uzgun"
			final_zoom = 3.4
			final_olay = 2
	elif final_olay == 2 and t >= 9.6:
		final_balon_yap("…yüzlerce zombi.", o.position + Vector2(0.0, -48.0), 140.0, 13)
		final_olay = 3
	elif final_olay == 3 and t >= 11.6:
		if sonsuz:
			final_balon_yap("Hayır.\nBen burada iyiyim.", o.position + Vector2(0.0, -48.0), 150.0, 13)
		else:
			final_balon_yap("Neyse.\nEve gidelim.", o.position + Vector2(0.0, -48.0), 120.0, 13)
		final_olay = 4
	elif final_olay == 4 and t >= 13.4:
		if sonsuz:
			final_balon_yap("Artık buraya\naitim.", o.position + Vector2(0.0, -48.0), 120.0, 13)
			if o.sprite != null:
				o.sprite.ifade = ""
			final_olay = 10
		else:
			final_balon_kaldir()
			if o.sprite != null:
				o.sprite.ifade = ""
			final_zoom = KAMERA_YAKINLIK
			final_olay = 5
	elif final_olay == 10 and t >= 15.4:
		# Sonsuz mod: asker şaşırır
		final_zoom = KAMERA_YAKINLIK
		if not final_askerler.is_empty():
			final_balon_yap("Sakin ol evlat!\nBiz askeriz!", final_askerler[0].position + Vector2(0.0, -62.0), 210.0, 15)
		final_olay = 7
	elif final_olay == 7:
		if final_balon != null and not final_askerler.is_empty():
			final_balon.position = final_askerler[0].position + Vector2(0.0, -62.0) - Vector2(final_balon.size.x * 0.5, final_balon.size.y + 8.0)
		if t >= 17.4:
			final_balon_yap("Zombi…\nhepiniz zombisiniz.", o.position + Vector2(0.0, -48.0), 190.0, 14)
			final_olay = 11
	elif final_olay == 11 and t >= 19.0:
		final_balon_kaldir()
		final_olay = 8
		final_kurban_t = t
	elif final_olay == 8:
		# Karakter askerleri tek tek avlar
		if final_kurban < final_askerler.size():
			var kz = final_askerler[final_kurban]
			if o.position.distance_to(kz.position) < 62.0:
				sonsuz_asker_oldur(kz)
				final_kurban += 1
				final_kurban_t = t
		elif t - final_kurban_t > 1.2:
			final_balon_yap("Gelsin yenisi.", o.position + Vector2(0.0, -48.0), 140.0, 14)
			final_kalkis = t + 2.0
			final_olay = 9
	elif final_olay == 9 and t >= final_kalkis:
		final_balon_kaldir()
		final_heli.kapi = false
		heli_patlat()
		final_olay = 6
	elif final_olay == 5 and t >= 17.0:
		final_heli.kapi = false
		final_olay = 6

	var z = lerpf(kamera.zoom.x, final_zoom, 1.0 - exp(-5.0 * delta))
	kamera.zoom = Vector2(z, z)
	var hedef_ofset = Vector2.ZERO
	if final_zoom > 2.0:
		hedef_ofset = Vector2(0.0, -12.0)
	kamera.offset = kamera.offset.lerp(hedef_ofset, 1.0 - exp(-5.0 * delta))

	# Ekran kararır, sonra zafer yazısı (sonsuz modda kararmaz, oyun devam eder)
	if sonsuz:
		if final_olay >= 8 and final_olay != 10 and final_olay != 11 and ortam != null:
			ortam.color = ortam.color.lerp(Color(0.66, 0.54, 0.62), 1.0 - exp(-1.5 * delta))
		if final_kalkis < 9000.0 and t >= final_kalkis + 3.6:
			final_bitir()
		return
	if t >= 19.0:
		final_karartma.color.a = clampf((t - 19.0) / 1.4, 0.0, 1.0)
	if t >= 20.8:
		final_bitir()

# Sonsuz mod: helikopter patlar, enkazı pistte yanmaya devam eder
func heli_patlat():
	if final_heli == null:
		return
	final_heli.enkaz = true
	final_heli.z_index = -3
	if rotor_oynatici != null:
		rotor_oynatici.stop()
	var yer = final_heli.position + Vector2(0.0, -40.0)
	efekt_goster(yer, 150.0, Color(1.0, 0.55, 0.1, 0.85))
	efekt_goster(yer + Vector2(-30.0, -10.0), 100.0, Color(1.0, 0.9, 0.4, 0.9))
	efekt_goster(yer + Vector2(40.0, 10.0), 110.0, Color(0.9, 0.25, 0.1, 0.8))
	ses_cal("patlama", -1.0)
	ses_cal("patlama", -5.0)
	sars(16.0)

# Enkaz yoksa ve sonsuz moddaki "helikopter patladı" aşamasından sonraysak pistte bir enkaz kurar (kayıttan dönüşte)
func enkaz_kontrol():
	if not kutu_yok():
		return
	if enkaz_heli != null and is_instance_valid(enkaz_heli):
		return
	var o = $Oyuncu
	enkaz_heli = HelikopterCizim.new()
	enkaz_heli.position = o.ZEMIN_BASLANGIC + o.ZEMIN_BOYUT / 2.0
	enkaz_heli.enkaz = true
	enkaz_heli.kapi = true
	enkaz_heli.z_index = -3
	add_child(enkaz_heli)

func sonsuz_devam():
	durum = "dalga_arasi"
	if rotor_oynatici != null:
		rotor_oynatici.stop()
	final_balon_kaldir()
	if final_heli != null:
		# Enkaz pistte kalır
		enkaz_heli = final_heli
		enkaz_heli.enkaz = true
		enkaz_heli.z_index = -3
		final_heli = null
	for a in final_askerler:
		a.queue_free()
	final_askerler.clear()
	final_asker_hedef.clear()
	if final_gec_butonu != null:
		final_gec_butonu.queue_free()
		final_gec_butonu = null
	if final_karartma != null:
		final_karartma.queue_free()
		final_karartma = null
	kamera.zoom = Vector2(KAMERA_YAKINLIK, KAMERA_YAKINLIK)
	kamera.offset = Vector2.ZERO
	var o = $Oyuncu
	o.silah_gizli = false
	o.visible = true
	o.set_physics_process(true)
	if o.sprite != null:
		o.sprite.hareket_orani = 0.0
		o.sprite.ifade = ""
	banner_goster("SONSUZ MOD\nKurtuluş yok. Ne kadar dayanabilirsin?", Color(1.0, 0.5, 0.35), 4.0)
	dalga_bitir()
	# Markette çıkılırsa kaldığı yerden devam edebilsin
	pazar_kayit = true
	kayit_yaz()
	pazar_kayit = false

func final_bitir():
	if durum != "final":
		return
	if sonsuz:
		sonsuz_devam()
		return
	durum = "bitti"
	if rotor_oynatici != null:
		rotor_oynatici.stop()
	final_balon_kaldir()
	if final_heli != null:
		final_heli.queue_free()
		final_heli = null
	for a in final_askerler:
		a.queue_free()
	final_askerler.clear()
	final_asker_hedef.clear()
	if final_gec_butonu != null:
		final_gec_butonu.queue_free()
		final_gec_butonu = null
	kamera.zoom = Vector2(KAMERA_YAKINLIK, KAMERA_YAKINLIK)
	kamera.offset = Vector2.ZERO
	final_karartma.color.a = 0.9
	katman.move_child(final_karartma, 0)
	oyun_bitti_yazisi.text = "ZAFER!\nKurtarıldın!"
	oyun_bitti_yazisi.visible = true
	yeniden_butonu.visible = true
	ana_menu_butonu.visible = true

func boss_olustur(ara_boss = false):
	var d = DUSMAN.instantiate()
	d.tur = "boss"
	d.can_carpani = zombi_can_carpani()
	d.hasar_carpani = zombi_hasar_carpani()
	d.hiz_carpani = zombi_hiz_carpani()
	if ara_boss:
		# Sonsuz moddaki ara boss: 30. dalgada normal boss gücünde, sonra güçlenir
		var guc = float(sonsuz_k()) / 10.0
		d.can_carpani = float(ZORLUK[zorluk]["can"]) * (0.7 + 0.3 * guc)
		d.hasar_carpani = float(ZORLUK[zorluk]["hasar"]) * (0.9 + 0.1 * guc)
	# İki boss'tan biri yarı yarıya ihtimalle gelir
	var menzilli = randf() < 0.5
	if menzilli:
		d.boss_tipi = "menzilli"
	else:
		d.boss_tipi = "yakinci"
	d.position = $Oyuncu.ZEMIN_BASLANGIC + Vector2($Oyuncu.ZEMIN_BOYUT.x / 2.0, 240.0)
	d.hedef = $Oyuncu
	add_child(d)
	boss = d
	boss_arka.visible = true
	boss_cubugu.visible = true
	if menzilli:
		metin_goster($Oyuncu.position + Vector2(0, -140), "MENZİLLİ BOSS GELİYOR!", Color(0.6, 1.0, 0.5), 26)
	else:
		metin_goster($Oyuncu.position + Vector2(0, -140), "YAKINCI BOSS GELİYOR!", Color(1.0, 0.35, 0.3), 26)

func dalga_bitir():
	durum = "dalga_arasi"
	geri_sayim_gizle()
	oldurme_aktar()
	ilerleme_artir("max_dalga", dalga, true)
	ilerleme_artir("max_esya", esya_sayisi(), true)
	duraklat_butonu.visible = false
	boss_arka.visible = false
	boss_cubugu.visible = false
	boss = null
	joystick_sifirla()
	# Kalan düşmanları, mermileri, tuzakları ve toplanmamış topları temizle
	get_tree().call_group("dusman", "queue_free")
	get_tree().call_group("kutu", "queue_free")
	get_tree().call_group("leke", "queue_free")
	get_tree().call_group("tukuruk", "queue_free")
	get_tree().call_group("yerhasari", "queue_free")
	get_tree().call_group("zehir", "queue_free")
	for c in get_children():
		if c.scene_file_path == "res://mermi.tscn":
			c.queue_free()
	var mk = $Oyuncu.miknatis_seviyesi
	if mk > 0:
		var kopya = orblar.duplicate()
		kopya.shuffle()
		var adet = int(round(float(kopya.size()) * $Oyuncu.MIKNATIS_ORANI[mini(mk, 3) - 1]))
		for i in range(adet):
			if is_instance_valid(kopya[i]):
				orb_topla(kopya[i])
	for orb in orblar:
		orb.queue_free()
	orblar.clear()
	sayilari_temizle()
	efektleri_temizle()
	spawnlari_temizle()
	if $Oyuncu.dalga_hasar_aldi:
		hasarsiz_seri = 0
	else:
		hasarsiz_seri += 1
	ilerleme_artir("hasarsiz_dalga", hasarsiz_seri, true)
	sarsinti = 0.0
	position = Vector2.ZERO
	kamera.offset = Vector2.ZERO
	$Oyuncu.yardimcilari_temizle()
	arayuzu_guncelle()
	ara_paneli_goster()

# --- Dalga arası: önce vücut geliştirme, sonra market ---

func ara_paneli_goster():
	ara_paneli.bilgi = ""
	pazar_yenileme = 0
	vucut_yenileme = 0
	pazar_teklifleri_cek()
	if bekleyen_secim > 0:
		ara_modu = "vucut"
		secimleri_cek()
	else:
		ara_modu = "market"
	ara_paneli_yenile()
	ara_paneli.visible = true
	get_tree().paused = true

func ara_paneli_yenile():
	ara_paneli.yenile()

func vucut_yenileme_fiyati():
	return 2 + 2 * vucut_yenileme

func vucut_yenile():
	var fiyat = vucut_yenileme_fiyati()
	if malzeme < fiyat:
		return
	malzeme -= fiyat
	vucut_yenileme += 1
	secimleri_cek()
	arayuzu_guncelle()
	ara_paneli_yenile()

func kilit_degistir(i):
	if pazar_teklifleri[i] == "":
		return
	kilitli[i] = not kilitli[i]
	ara_paneli_yenile()

func secim_tiklandi(i):
	if ara_modu == "vucut":
		secim_yap(i)
	elif ara_modu == "degistir":
		if i < $Oyuncu.silahlar.size():
			silah_degistir(i)
		else:
			ara_modu = "market"
			ara_paneli_yenile()
	else:
		teklif_tikla(i)

func secimleri_cek():
	var o = $Oyuncu
	var havuz = PARCALAR.keys()
	havuz.shuffle()
	gecerli_secimler = []
	for id in havuz.slice(0, 4):
		# Nadirlik: dalgaya göre açılır, şans nadir olanların ağırlığını artırır
		var agirlik = []
		var toplam = 0.0
		for n in range(4):
			var w = 0.0
			if dalga >= NADIRLIK_DALGA[n]:
				w = NADIRLIK_AGIRLIK[n]
				if n > 0:
					w *= maxf(0.1, 1.0 + o.sans * 0.02 * float(n))
			agirlik.append(w)
			toplam += w
		var z = randf() * toplam
		var sec = 0
		for n in range(4):
			if z < agirlik[n]:
				sec = n
				break
			z -= agirlik[n]
		gecerli_secimler.append({"id": id, "n": sec})

func parca_yazisi(sec):
	var p = PARCALAR[sec["id"]]
	return p["yazi"] % p["deg"][sec["n"]]

func secim_yap(i):
	var o = $Oyuncu
	var sec = gecerli_secimler[i]
	var v = float(PARCALAR[sec["id"]]["deg"][sec["n"]])
	match sec["id"]:
		"kalp":
			o.maks_can += v
			o.can += v
		"goz":
			o.menzil_bonusu += v
		"el":
			o.atis_carpani += v / 100.0
		"bacak":
			o.hiz += v
		"dis":
			o.can_calma += v
		"kas":
			o.hasar_carpani += v / 100.0
		"deri":
			o.zirh_puani += v
		"kulak":
			o.kacinma += v
		"mide":
			o.yenilenme += v * 0.1
		"beyin":
			xp_carpani += v / 100.0
		"damar":
			o.kritik_sans += v / 100.0

	bekleyen_secim -= 1
	if bekleyen_secim > 0:
		secimleri_cek()
	else:
		ara_modu = "market"
	arayuzu_guncelle()
	ara_paneli_yenile()

# --- Market ---

func pazar_teklifleri_cek():
	var o = $Oyuncu
	var silah_havuzu = []
	for id in o.SILAHLAR.keys():
		if o.sadece_yakin and o.SILAHLAR[id]["tur"] != "yakin":
			continue
		silah_havuzu.append(id)
	var kalanlar = []
	for id in ESYALAR.keys():
		if id == "telsiz" and kutu_yok():
			continue
		if esya_seviyesi(id) < ESYALAR[id]["azami"]:
			kalanlar.append(id)

	# Kilitli teklifler yenilemede ve dalgalar arasında yerinde kalır
	var sabit = {}
	for i in range(4):
		if i < pazar_teklifleri.size() and kilitli[i] and pazar_teklifleri[i] != "" and not (pazar_teklifleri[i] == "telsiz" and kutu_yok()):
			sabit[i] = pazar_teklifleri[i]
		else:
			kilitli[i] = false
	var sabit_idler = sabit.values()
	var havuz2 = []
	for id in silah_havuzu:
		if not sabit_idler.has(id):
			havuz2.append(id)
	silah_havuzu = havuz2
	var kalan2 = []
	for id in kalanlar:
		if not sabit_idler.has(id):
			kalan2.append(id)
	kalanlar = kalan2
	var gerekli = 4 - sabit.size()
	# Her markette en az bir silah teklifi olsun (sahip olduğun silahlar ve şans ağırlığı artırır)
	silah_havuzu = silah_sirala(silah_havuzu)
	var teklifler = []
	if silah_havuzu.size() > 0 and gerekli > 0:
		teklifler.append(silah_havuzu[0])
		for i in range(1, silah_havuzu.size()):
			kalanlar.append(silah_havuzu[i])
	kalanlar.shuffle()
	while teklifler.size() < gerekli and kalanlar.size() > 0:
		teklifler.append(kalanlar.pop_back())
	teklifler.shuffle()
	while teklifler.size() < gerekli:
		teklifler.append("")
	var sonuc = []
	var seviyeler = []
	for i in range(4):
		if sabit.has(i):
			sonuc.append(sabit[i])
			seviyeler.append(pazar_seviye[i])
		else:
			var yeni_id = teklifler.pop_back()
			sonuc.append(yeni_id)
			if o.SILAHLAR.has(yeni_id):
				seviyeler.append(silah_teklif_seviyesi())
			else:
				seviyeler.append(1)
	pazar_teklifleri = sonuc
	pazar_seviye = seviyeler

# Silah havuzunu ağırlıklı rastgele sıraya dizer: her silah 10 puan, elindeki her kopya +15 x (1 + şans x 0.01)
func silah_sirala(liste):
	var o = $Oyuncu
	var kalan = liste.duplicate()
	var sonuc = []
	while kalan.size() > 0:
		var agirliklar = []
		var toplam = 0.0
		for id in kalan:
			var sahip = 0
			for d in o.silahlar:
				if d != null and d["id"] == id:
					sahip += 1
			var w = 10.0 + 15.0 * maxf(0.1, 1.0 + o.sans * 0.01) * float(sahip)
			agirliklar.append(w)
			toplam += w
		var z = randf() * toplam
		var k = 0
		for i in range(kalan.size()):
			if z < agirliklar[i]:
				k = i
				break
			z -= agirliklar[i]
		sonuc.append(kalan[k])
		kalan.remove_at(k)
	return sonuc

# Marketteki silahların seviyesi: Sv.1=100, Sv.2=dalga*3+şans*1.2, Sv.3=(dalga-3)*2+şans*0.8 ...
func silah_teklif_seviyesi():
	var sn = $Oyuncu.sans
	var w = [100.0, maxf(0.0, float(dalga) * 3.0 + sn * 1.2), maxf(0.0, float(dalga - 3) * 2.0 + sn * 0.8),
		maxf(0.0, float(dalga - 7) * 1.5 + sn * 0.4), maxf(0.0, float(dalga - 12) * 1.0 + sn * 0.15)]
	var toplam = 0.0
	for x in w:
		toplam += x
	var z = randf() * toplam
	for i in range(5):
		if z < w[i]:
			return i + 1
		z -= w[i]
	return 1

func esya_seviyesi(id):
	var o = $Oyuncu
	match id:
		"taret":
			return o.taret_seviyesi
		"mayin":
			return o.mayin_seviyesi
		"overclock":
			return o.overclock_seviyesi
		"kalkan":
			return o.kalkan_seviyesi
		"statik":
			return o.statik_seviyesi
		"testere":
			return o.testere_seviyesi
		"buz":
			return o.sprey_seviyesi
		"civili":
			return o.civili_seviyesi
		"zehir":
			return o.zehir_seviyesi
		"patlayici":
			return o.patlayici_seviyesi
		"yonca":
			return o.yonca_seviyesi
		"doping":
			return o.doping_seviyesi
		"durbun":
			return o.durbun_seviyesi
		"kitap":
			return o.kitap_seviyesi
		"kart":
			return o.kart_seviyesi
		"kopek":
			return o.kopek_seviyesi
		"karga":
			return o.karga_seviyesi
		"canta":
			return o.canta_seviyesi
		"miknatis":
			return o.miknatis_seviyesi
		"geridonusum":
			return o.geri_don_seviyesi
		"vampir":
			return o.vampir_seviyesi
		"sokbotu":
			return o.sokbotu_seviyesi
		"agirnamlu":
			return o.agirnamlu_seviyesi
		"adrenalin":
			return o.adrenalin_seviyesi
		"telsiz":
			return o.telsiz_seviyesi
	return 0

func indirimli(f):
	var oran = (1.0 - 0.05 * $Oyuncu.kart_seviyesi) * (1.0 + 0.05 * float(maxi(0, dalga - 4)))
	return max(1, int(round(f * oran)))

func esya_fiyati(id):
	var sv = esya_seviyesi(id)
	var ek = 1.0 - $Oyuncu.esya_indirimi
	if ESYALAR[id].has("fiyat_sv"):
		return indirimli(int(float(ESYALAR[id]["fiyat_sv"][mini(sv, ESYALAR[id]["fiyat_sv"].size() - 1)]) * ek))
	return indirimli(int(float(ESYALAR[id]["fiyat"]) * (1.0 + 0.25 * float(sv)) * ek))

func silah_fiyati(id, sv = 1):
	return indirimli(int($Oyuncu.SILAHLAR[id]["fiyat_sv"][sv - 1]))

# Silah değiştirirken eski silahın iadesi (seviyesine göre)
func silah_iadesi(slot):
	var d = $Oyuncu.silahlar[slot]
	if d == null:
		return 0
	return int(float($Oyuncu.SILAHLAR[d["id"]]["fiyat_sv"][d["seviye"] - 1]) * (0.5 + 0.15 * float($Oyuncu.geri_don_seviyesi)))

func yenileme_fiyati():
	return indirimli(2 + 2 * pazar_yenileme)

func teklif_tikla(i):
	var id = pazar_teklifleri[i]
	if id == "":
		return
	if $Oyuncu.SILAHLAR.has(id):
		silah_satin_al(i, id)
	else:
		esya_satin_al(i, id)

func esya_satin_al(i, id):
	var fiyat = esya_fiyati(id)
	if malzeme < fiyat or esya_seviyesi(id) >= ESYALAR[id]["azami"]:
		return
	malzeme -= fiyat
	ses_cal("para", -9.0)
	var o = $Oyuncu
	if ESYA_YUKSELT.has(id):
		o.call(ESYA_YUKSELT[id])
	pazar_teklifleri[i] = ""
	arayuzu_guncelle()
	ara_paneli_yenile()

func silah_satin_al(i, id):
	var o = $Oyuncu
	var sv = pazar_seviye[i]
	var fiyat = silah_fiyati(id, sv)
	if malzeme < fiyat:
		return
	var bos = o.bos_slot()
	if bos >= 0:
		malzeme -= fiyat
		ses_cal("para", -9.0)
		o.silah_ver(bos, id, sv)
		pazar_teklifleri[i] = ""
	else:
		# Slotlar dolu: sadece aynı silah ve aynı seviye varsa birleşir, yoksa alınamaz (önce satılmalı)
		var eslesen = o.esles_slot(id, sv)
		if eslesen < 0:
			return
		malzeme -= fiyat
		ses_cal("para", -9.0)
		o.silah_birlestir(eslesen)
		pazar_teklifleri[i] = ""
	arayuzu_guncelle()
	ara_paneli_yenile()

# Silah alınabilir mi: boş slot ya da birleşecek aynı silah/seviye gerekir
func silah_alinabilir(id, sv):
	var o = $Oyuncu
	return o.bos_slot() >= 0 or o.esles_slot(id, sv) >= 0

# Marketteki envanter kutusuna dokununca ayrıntı paneli açılır: {"tip": "silah", "slot": i} ya da {"tip": "esya", "id": id}
func envanter_sec(tip, anahtar):
	if tip == "silah":
		secili_envanter = {"tip": "silah", "slot": anahtar}
	else:
		secili_envanter = {"tip": "esya", "id": anahtar}
	ara_paneli_yenile()

func envanter_kapat():
	secili_envanter = null
	ara_paneli_yenile()

# Envanterdeki silahı yarı fiyatına satar (en az bir silah kalmalı)
func silah_sat(slot):
	var o = $Oyuncu
	if o.silahlar[slot] == null:
		return
	var dolu = 0
	for d in o.silahlar:
		if d != null:
			dolu += 1
	if dolu <= 1:
		return
	malzeme += silah_iadesi(slot)
	o.silahlar[slot] = null
	ses_cal("para", -9.0)
	secili_envanter = null
	arayuzu_guncelle()
	ara_paneli_yenile()

# Envanterdeki iki aynı silahı elle birleştirir (ücretsiz)
func silah_elle_birlestir(slot):
	if $Oyuncu.elle_birlestir(slot):
		ses_cal("para", -9.0)
	secili_envanter = null
	arayuzu_guncelle()
	ara_paneli_yenile()

func silah_degistir(slot):
	var o = $Oyuncu
	var id = pazar_teklifleri[degisecek_teklif]
	var sv = pazar_seviye[degisecek_teklif]
	var fiyat = silah_fiyati(id, sv)
	if malzeme < fiyat:
		ara_modu = "market"
		ara_paneli_yenile()
		return
	malzeme += silah_iadesi(slot) - fiyat
	o.silah_ver(slot, id, sv)
	pazar_teklifleri[degisecek_teklif] = ""
	ara_modu = "market"
	arayuzu_guncelle()
	ara_paneli_yenile()

func pazari_yenile():
	var fiyat = yenileme_fiyati()
	if malzeme < fiyat:
		return
	malzeme -= fiyat
	pazar_yenileme += 1
	pazar_teklifleri_cek()
	arayuzu_guncelle()
	ara_paneli_yenile()

func sonraki_dalga():
	dalga += 1
	ortam_ayarla()
	kalan = dalga_suresi(dalga)
	spawn_birikim = 0.0
	kutu_sayaci = 1.0
	$Oyuncu.dalga_hasar_aldi = false
	dalga_oldurme = 0
	malzeme += 4 * $Oyuncu.geri_don_seviyesi
	$Oyuncu.position = OYUNCU_BASLANGIC
	kamera.reset_smoothing()
	joystick_sifirla()
	$Oyuncu.yardimcilari_kur()
	dalga_kuyrugunu_kur()
	secili_envanter = null
	ara_paneli.visible = false
	durum = "dalga"
	get_tree().paused = false
	dalga_ozel_baslat()
	duraklat_butonu.visible = true
	kayit_yaz()

# Ara dalgalarda (5, 8, 11, 14, 17) büyük elit zombiler gelir
func elitleri_planla():
	var adet = int(dalga_satiri(dalga).get("elit", 0))
	if adet > 0:
		adet = maxi(1, int(round(float(adet) * float(ZORLUK[zorluk]["sayi"]))))
	if adet <= 0:
		return
	var oy = $Oyuncu.position
	var alan0 = $Oyuncu.ZEMIN_BASLANGIC
	var alan1 = alan0 + $Oyuncu.ZEMIN_BOYUT
	for k in range(adet):
		var konum = oy
		for _i in range(12):
			konum = oy + Vector2(randf_range(-420.0, 420.0), randf_range(-700.0, 700.0))
			konum = konum.clamp(alan0 + Vector2(80, 80), alan1 - Vector2(80, 80))
			if konum.distance_to(oy) > 380.0 and not $Oyuncu.pistte_mi(konum, 60.0):
				break
		bekleyen_spawnlar.append({"dugum": isaret_olustur(konum), "sure": ISARET_SURESI + 1.5, "konum": konum, "tur": "elit"})
	metin_goster(oy + Vector2(0, -140), "BÜYÜK ZOMBİ GELİYOR!", Color(1.0, 0.35, 0.3), 26)

# Ara sıra gökten paraşütlü tahta kutu düşer; kırınca malzeme çıkar
# Sonsuz modda askerlere karşı gelindikten sonra (helikopter patladı) hediye kutusu düşmez, Telsiz de gelmez
func kutu_yok():
	return sonsuz and dalga > TOPLAM_DALGA

func kutu_isle(delta):
	if dalga < 2 or dalga == TOPLAM_DALGA or kutu_yok():
		return
	kutu_sayaci -= delta
	if kutu_sayaci > 0.0:
		return
	# Her saniye zar atılır: %3 x (1 + şans x 0.015), Telsiz her seviyede +%50
	kutu_sayaci = 1.0
	if get_tree().get_nodes_in_group("kutu").size() > 0:
		return
	var kutu_sansi = 0.03 * (1.0 + $Oyuncu.sans * 0.015) * (1.0 + 0.5 * float($Oyuncu.telsiz_seviyesi))
	if randf() >= kutu_sansi:
		return
	var oy = $Oyuncu.position
	var a = randf() * TAU
	var konum = oy + Vector2(cos(a), sin(a)) * randf_range(220.0, 360.0)
	var alan0 = $Oyuncu.ZEMIN_BASLANGIC
	var alan1 = alan0 + $Oyuncu.ZEMIN_BOYUT
	konum = konum.clamp(alan0 + Vector2(70, 70), alan1 - Vector2(70, 70))
	for _i in range(12):
		if not $Oyuncu.pistte_mi(konum, 60.0):
			break
		var a2 = randf() * TAU
		konum = (oy + Vector2(cos(a2), sin(a2)) * randf_range(220.0, 400.0)).clamp(alan0 + Vector2(70, 70), alan1 - Vector2(70, 70))
	var k = KutuDusman.new()
	k.ana = self
	k.position = konum
	k.maks_can = 10.0 + 2.0 * float(dalga)
	k.can = k.maks_can
	add_child(k)
	ses_cal("kutu_dustu", -12.0)

func kutu_acildi(konum):
	ses_cal("kutu_kirildi", -6.0)
	var n = 4 + int(dalga / 5.0)
	var deger = 3 + int(dalga / 3.0)
	for _i in range(n):
		xp_dusur(konum + Vector2(randf_range(-34.0, 34.0), randf_range(-34.0, 34.0)), deger, false)
	metin_goster(konum + Vector2(0, -30), "KUTU AÇILDI!", Color(1.0, 0.85, 0.3), 20)
	efekt_goster(konum, 50.0, Color(0.9, 0.7, 0.3, 0.5))
	sars(2.0)

func xp_dusur(konum, deger, say = true):
	if say:
		oldurme_birikim += 1
		dalga_oldurme += 1
		$Oyuncu.statik_zincir(konum)
	ses_cal("oldu", -9.0)
	# Çok fazla top birikirse yeni top yaratmak yerine var olana eklenir (performans)
	if orblar.size() >= 70:
		var hedef_orb = orblar[randi() % orblar.size()]
		if is_instance_valid(hedef_orb) and not hedef_orb.has_meta("karga"):
			hedef_orb.set_meta("deger", int(hedef_orb.get_meta("deger")) + int(deger))
			return
	var orb = ColorRect.new()
	orb.color = Color(0, 0, 0, 0)
	orb.size = Vector2(8, 8)
	orb.position = konum - Vector2(4, 4)
	orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var para = ParaCizim.new()
	para.position = Vector2(4, 4)
	para.faz = randf() * 6.28
	# Şans: ara sıra çift değerli (daha büyük, parlak) altın düşer
	if randf() < $Oyuncu.sans * 0.015:
		deger *= 2
		para.buyuk = true
	orb.add_child(para)
	orb.set_meta("deger", deger)
	add_child(orb)
	orblar.append(orb)

func orblari_isle(delta):
	var oyuncu = $Oyuncu
	for orb in orblar.duplicate():
		if orb.has_meta("karga"):
			continue
		var merkez = orb.position + Vector2(4, 4)
		var fark = oyuncu.position - merkez
		var mesafe = fark.length()
		if mesafe < 20.0:
			orb_topla(orb)
		elif mesafe < oyuncu.toplama_menzili * oyuncu.TOPLAMA_OLCEGI:
			orb.position += fark.normalized() * 320.0 * delta

# Oyuncu ya da karga bir parça topladığında
func orb_topla(orb):
	if not orblar.has(orb):
		return
	var deger = orb.get_meta("deger")
	orblar.erase(orb)
	orb.queue_free()
	# Yağmacı Çantası: malzeme daha fazla verir (XP aynı kalır)
	malzeme_birikim += deger * $Oyuncu.parca_carpani() * malzeme_ayari() * $Oyuncu.malzeme_bonus * float(ZORLUK[zorluk]["odul"])
	var tam = int(malzeme_birikim)
	malzeme_toplanan += tam
	malzeme += tam
	malzeme_birikim -= tam
	xp_kazan(deger)

# Geç dalgalarda parça başına malzeme azalır (ekonomi şişmesin)
func malzeme_ayari():
	return 1.0 - 0.04 * clampf(float(dalga - 6), 0.0, 8.0)

func xp_kazan(miktar):
	xp += miktar * xp_carpani
	while xp >= xp_gerekli:
		xp -= xp_gerekli
		seviye += 1
		xp_gerekli = int(xp_gerekli * 1.3) + 2
		bekleyen_secim += 1

# Yeşil sıvı lekesi: düzensiz birkaç daire, 1.6 saniyede solar
class LekeCizim extends Node2D:
	var yaricap = 20.0
	var renk = Color(0.42, 0.72, 0.18)
	var sure = 1.6
	var t = 0.0
	var parcalar = []

	func _ready():
		parcalar.append([Vector2.ZERO, 1.0])
		for k in range(5):
			var a = randf() * TAU
			parcalar.append([Vector2(cos(a), sin(a) * 0.6) * yaricap * randf_range(0.5, 0.9), randf_range(0.3, 0.55)])

	func _process(delta):
		t += delta
		if t >= sure:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var k = t / sure
		var gorun = clampf(1.0 - k * k, 0.0, 1.0)
		var buyu = minf(1.0, 0.4 + t * 6.0)
		for p in parcalar:
			var r = yaricap * p[1] * buyu
			draw_circle(p[0], r, Color(renk.r * 0.7, renk.g * 0.7, renk.b * 0.7, 0.45 * gorun))
			draw_circle(p[0] + Vector2(0, -1), r * 0.8, Color(renk.r, renk.g, renk.b, 0.55 * gorun))

# Tükürükçünün atışı: uyarı çemberi dolar, tükürük havadan düşer, kısa süre yerde kalır
class TukurukDamla extends Node2D:
	var oyuncu = null
	var kaynak = Vector2.ZERO
	var hasar = 5.0
	var yaricap = 44.0
	var sure = 0.9
	var kalma = 0.7
	var t = 0.0
	var vurdu = false

	func _process(delta):
		t += delta
		if t >= sure and not vurdu:
			vurdu = true
			if is_instance_valid(oyuncu) and oyuncu.position.distance_to(position) < yaricap + 12.0:
				oyuncu.hasar_al(hasar)
		if t >= sure + kalma:
			queue_free()
			return
		queue_redraw()

	func _draw():
		if t < sure:
			var u = t / sure
			draw_circle(Vector2.ZERO, yaricap, Color(0.55, 0.9, 0.2, 0.16))
			draw_circle(Vector2.ZERO, yaricap * u, Color(0.55, 0.9, 0.2, 0.34))
			draw_arc(Vector2.ZERO, yaricap, 0.0, TAU, 36, Color(0.62, 0.95, 0.25, 0.9), 3.0)
			var yer = kaynak.lerp(Vector2.ZERO, u)
			var yukseklik = 90.0 * sin(PI * u)
			draw_circle(yer, 5.0, Color(0, 0, 0, 0.25))
			draw_circle(yer + Vector2(0.0, -yukseklik), 9.0, Color(0.169, 0.114, 0.102))
			draw_circle(yer + Vector2(0.0, -yukseklik), 7.5, Color(0.70, 0.92, 0.22))
			draw_circle(yer + Vector2(-2.0, -yukseklik - 2.0), 2.0, Color(1, 1, 1, 0.8))
		else:
			var k = (t - sure) / kalma
			var gorun = 1.0 - k
			var r = yaricap * (0.75 + 0.25 * minf(1.0, k * 5.0))
			draw_circle(Vector2.ZERO, r, Color(0.35, 0.60, 0.12, 0.5 * gorun))
			draw_circle(Vector2(0, -1), r * 0.8, Color(0.65, 0.90, 0.22, 0.6 * gorun))
			draw_circle(Vector2(-r * 0.3, -r * 0.25), r * 0.14, Color(1, 1, 1, 0.5 * gorun))

# Yere düşen alan hasarı (patlama, bomba, tank vuruşu)
class YerHasari extends Node2D:
	var ana = null
	var oyuncu = null
	var hasar = 10.0
	var yaricap = 60.0
	var sure = 1.0
	var kalma = 0.35
	var tur = "patlama"
	var kaynak = Vector2.ZERO
	var t = 0.0
	var vurdu = false
	var itme = 0.0

	func _process(delta):
		t += delta
		if t >= sure and not vurdu:
			vurdu = true
			if is_instance_valid(oyuncu) and oyuncu.position.distance_to(position) < yaricap + 10.0:
				oyuncu.hasar_al(hasar)
				if itme > 0.0:
					oyuncu.it((oyuncu.position - position).normalized(), itme)
			if is_instance_valid(ana):
				if tur == "vurus":
					ana.sars(5.0)
					ana.ses_cal("patlama", -9.0)
				else:
					ana.sars(4.0)
					ana.ses_cal("patlama", -6.0)
		if t >= sure + kalma:
			queue_free()
			return
		queue_redraw()

	func _draw():
		var c = Color(1.0, 0.45, 0.12)
		if tur == "vurus":
			c = Color(0.85, 0.65, 0.3)
		if t < sure:
			var u = t / maxf(sure, 0.01)
			draw_circle(Vector2.ZERO, yaricap, Color(c.r, c.g, c.b, 0.14))
			draw_circle(Vector2.ZERO, yaricap * u, Color(c.r, c.g, c.b, 0.30))
			draw_arc(Vector2.ZERO, yaricap, 0.0, TAU, 40, Color(c.r, minf(1.0, c.g + 0.2), c.b, 0.9), 3.0)
			if tur == "bomba":
				var yer = kaynak.lerp(Vector2.ZERO, u)
				var yuk = 110.0 * sin(PI * u)
				draw_circle(yer, 5.0, Color(0, 0, 0, 0.25))
				var bp = yer + Vector2(0.0, -yuk)
				draw_circle(bp, 10.0, Color(0.169, 0.114, 0.102))
				draw_circle(bp, 8.0, Color(0.22, 0.22, 0.28))
				draw_circle(bp + Vector2(-2.5, -2.5), 2.2, Color(1, 1, 1, 0.6))
				draw_circle(bp + Vector2(5.0, -8.0), 2.5 + sin(t * 40.0), Color(1.0, 0.7, 0.2))
		else:
			var k = (t - sure) / kalma
			var g = 1.0 - k
			var r = yaricap * (0.8 + 0.3 * minf(1.0, k * 4.0))
			draw_circle(Vector2.ZERO, r, Color(c.r, c.g, c.b, 0.55 * g))
			draw_circle(Vector2.ZERO, r * 0.7, Color(1.0, 0.85, 0.4, 0.7 * g))
			if tur == "vurus":
				draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(0.5, 0.4, 0.25, g), 5.0)

# Kirli zombinin zehir dumanı: kısa süre kalır, içinde duran oyuncu az hasar alır
class ZehirDumani extends Node2D:
	var oyuncu = null
	var hasar = 3.0
	var yaricap = 34.0
	var omur = 2.6
	var t = 0.0
	var tik = 0.3
	var tohum = 0.0

	func _ready():
		tohum = randf() * 6.28

	func _process(delta):
		t += delta
		if t >= omur:
			queue_free()
			return
		tik -= delta
		if tik <= 0.0:
			tik = 0.6
			if is_instance_valid(oyuncu) and oyuncu.position.distance_to(position) < yaricap:
				oyuncu.hasar_al(hasar)
		queue_redraw()

	func _draw():
		var k = t / omur
		var g = clampf(1.0 - k * k, 0.0, 1.0)
		var buyu = minf(1.0, 0.5 + t * 2.0)
		for i in range(4):
			var a = tohum + float(i) * 1.7 + t * 0.6
			var p = Vector2(cos(a), sin(a) * 0.7) * yaricap * 0.45 + Vector2(0.0, -t * 10.0 * (0.5 + 0.2 * float(i)))
			var r = yaricap * (0.45 + 0.12 * float(i % 2)) * buyu
			draw_circle(p, r, Color(0.45, 0.85, 0.2, 0.20 * g))
			draw_circle(p + Vector2(-2, -2), r * 0.6, Color(0.65, 0.95, 0.3, 0.16 * g))

# Altın para: dönerek parlar
class ParaCizim extends Node2D:
	var faz = 0.0
	var buyuk = false
	var t = 0.0

	func _ready():
		t = faz

	func _process(delta):
		t += delta * 5.0
		var k = 0.30 + 0.70 * absf(cos(t))
		var b = 1.0
		if buyuk:
			b = 1.4
		scale = Vector2(b * k, b)

	func _draw():
		draw_circle(Vector2.ZERO, 8.2, Color(0.36, 0.22, 0.04))
		draw_circle(Vector2.ZERO, 6.8, Color(1.0, 0.76, 0.10))
		draw_circle(Vector2.ZERO, 4.6, Color(1.0, 0.90, 0.42))
		draw_line(Vector2(0, -2.8), Vector2(0, 2.8), Color(0.85, 0.58, 0.06), 1.8)
		draw_circle(Vector2(-2.6, -3.0), 1.3, Color(1, 1, 1, 0.9))
		if buyuk:
			draw_arc(Vector2.ZERO, 9.6, 0.0, TAU, 20, Color(1.0, 0.95, 0.6, 0.7), 1.5)

# Final helikopteri: kodla çizilir; yukseklik > 0 iken havadadır
class HelikopterCizim extends Node2D:
	var yukseklik = 0.0
	var yon = -1.0
	var kapi = false
	var enkaz = false
	var t = 0.0
	var _taban = Transform2D.IDENTITY

	func _process(delta):
		t += delta
		queue_redraw()

	func _poly(pts, renk):
		draw_set_transform_matrix(_taban)
		var dizi = PackedVector2Array(pts)
		draw_colored_polygon(dizi, renk)
		dizi.append(pts[0])
		draw_polyline(dizi, Color(0.169, 0.114, 0.102), 2.5)

	func _elips(c, rx, ry, renk, ow = 2.5):
		if ow > 0.0:
			draw_set_transform_matrix(_taban * Transform2D(Vector2(rx + ow, 0.0), Vector2(0.0, ry + ow), c))
			draw_circle(Vector2.ZERO, 1.0, Color(0.169, 0.114, 0.102))
		draw_set_transform_matrix(_taban * Transform2D(Vector2(rx, 0.0), Vector2(0.0, ry), c))
		draw_circle(Vector2.ZERO, 1.0, renk)

	# Enkazdan yükselen alevler ve duman (yerde, helikopterin üstünde)
	func _yangin():
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var noktalar = [Vector2(-34, -52), Vector2(10, -62), Vector2(36, -46), Vector2(-70, -30), Vector2(60, -30)]
		for i in range(noktalar.size()):
			var n = noktalar[i]
			var f = 0.75 + 0.25 * sin(t * 11.0 + float(i) * 1.7)
			var h = (26.0 + 10.0 * float(i % 3)) * f
			var w = 12.0 + 3.0 * float(i % 2)
			draw_colored_polygon(PackedVector2Array([n + Vector2(-w, 0), n + Vector2(-w * 0.3, -h * 0.6), n + Vector2(sin(t * 9.0 + float(i)) * 4.0, -h), n + Vector2(w * 0.4, -h * 0.55), n + Vector2(w, 0)]), Color(1.0, 0.42, 0.08, 0.9))
			draw_colored_polygon(PackedVector2Array([n + Vector2(-w * 0.5, 0), n + Vector2(0, -h * 0.65), n + Vector2(w * 0.5, 0)]), Color(1.0, 0.85, 0.3, 0.95))
		for k in range(6):
			var u = fposmod(t * 0.35 + float(k) / 6.0, 1.0)
			var px = -20.0 + float(k) * 9.0 + sin(u * 6.0 + float(k)) * 12.0
			var py = -70.0 - u * 150.0
			draw_circle(Vector2(px, py), 14.0 + u * 26.0, Color(0.12, 0.12, 0.13, 0.5 * (1.0 - u)))

	func _draw():
		var s = 1.0 + yukseklik / 500.0
		var koyu_cizgi = Color(0.169, 0.114, 0.102)
		# Gölge yerde kalır
		var golge = clampf(0.30 - yukseklik / 1800.0, 0.10, 0.30)
		draw_set_transform_matrix(Transform2D(Vector2(1.0, 0.0), Vector2(0.0, 0.32), Vector2(0.0, 6.0)))
		draw_circle(Vector2.ZERO, 78.0 * (1.0 + yukseklik / 900.0), Color(0, 0, 0, golge))
		_taban = Transform2D(Vector2(yon * s, 0.0), Vector2(0.0, s), Vector2(0.0, -40.0 - yukseklik))
		var yesil = Color(0.36, 0.45, 0.30)
		var koyu = Color(0.24, 0.31, 0.21)
		var cam = Color(0.62, 0.86, 0.96)
		if enkaz:
			# Yanmış, eğilmiş enkaz
			_taban = Transform2D(0.1, Vector2.ZERO) * _taban
			yesil = Color(0.20, 0.20, 0.19)
			koyu = Color(0.11, 0.11, 0.11)
			cam = Color(0.14, 0.15, 0.17)
		# Kuyruk
		_poly([Vector2(-30, -8), Vector2(-112, -14), Vector2(-116, -4), Vector2(-30, 12)], yesil)
		_poly([Vector2(-104, -12), Vector2(-122, -36), Vector2(-110, -36), Vector2(-94, -10)], koyu)
		# Gövde ve kokpit
		_elips(Vector2(0, 0), 58.0, 36.0, yesil)
		_elips(Vector2(0, 16), 50.0, 16.0, koyu, 0.0)
		_elips(Vector2(30, -8), 26.0, 19.0, cam)
		if enkaz:
			draw_set_transform_matrix(_taban)
			draw_line(Vector2(18, -18), Vector2(40, 0), koyu_cizgi, 2.0)
			draw_line(Vector2(30, -22), Vector2(26, 4), koyu_cizgi, 2.0)
			# Kurum lekeleri
			_elips(Vector2(-20, -6), 14.0, 9.0, Color(0.03, 0.03, 0.03, 0.8), 0.0)
		else:
			_elips(Vector2(24, -14), 8.0, 5.0, Color(1, 1, 1, 0.7), 0.0)
		# Kapı
		if kapi:
			_poly([Vector2(-14, -8), Vector2(16, -8), Vector2(16, 22), Vector2(-14, 22)], Color(0.10, 0.09, 0.14))
		else:
			draw_set_transform_matrix(_taban)
			draw_rect(Rect2(-14, -8, 30, 30), koyu, false, 2.0)
		# Ayaklıklar
		draw_set_transform_matrix(_taban)
		draw_line(Vector2(-26, 32), Vector2(-30, 48), koyu_cizgi, 4.0)
		draw_line(Vector2(26, 32), Vector2(30, 48), koyu_cizgi, 4.0)
		draw_line(Vector2(-52, 49), Vector2(56, 49), koyu_cizgi, 5.0)
		if enkaz:
			# Kırık pervane gövdeye düşmüş
			draw_line(Vector2(0, -34), Vector2(6, -44), koyu_cizgi, 6.0)
			draw_line(Vector2(6, -44), Vector2(96, -24), koyu_cizgi, 5.0)
			draw_line(Vector2(6, -44), Vector2(-70, -14), koyu_cizgi, 5.0)
			_yangin()
			return
		# Ana pervane
		draw_line(Vector2(0, -34), Vector2(0, -48), koyu_cizgi, 6.0)
		_elips(Vector2(0, -50), 150.0, 12.0, Color(0.85, 0.9, 0.95, 0.16), 0.0)
		var a = t * 38.0
		var bx = cos(a) * 140.0
		var by = sin(a) * 10.0
		draw_set_transform_matrix(_taban)
		draw_line(Vector2(-bx, -50.0 - by), Vector2(bx, -50.0 + by), koyu_cizgi, 5.0)
		draw_line(Vector2(-by * 6.0, -50.0 - bx * 0.07), Vector2(by * 6.0, -50.0 + bx * 0.07), koyu_cizgi, 4.0)
		# Kuyruk pervanesi
		var b2 = sin(t * 45.0) * 16.0
		draw_line(Vector2(-118, -24.0 + b2), Vector2(-118, -24.0 - b2), koyu_cizgi, 3.0)

# Paraşütle inen tahta kutu: yere inince vurulabilir, kırılınca malzeme verir
class KutuDusman extends Node2D:
	var ana = null
	var can = 10.0
	var maks_can = 10.0
	var oldu = false
	var tur = "kutu"
	var vurulma_yaricapi = 24.0
	var temas_mesafesi = 0.0
	var temas_hasari = 0.0
	var yavas_sure = 0.0
	var yavas_carpani = 1.0
	var inis = 2.4
	var t = 0.0
	var yasam = 0.0
	var parlama = 0.0

	func _ready():
		add_to_group("kutu")
		z_index = 3

	func _process(delta):
		t += delta
		parlama = maxf(0.0, parlama - delta * 5.0)
		if t >= inis:
			if not is_in_group("dusman"):
				add_to_group("dusman")
			yasam += delta
			if yasam > 30.0:
				queue_free()
				return
		queue_redraw()

	func hasar_al(miktar, kritik = false, sessiz = false):
		if oldu or t < inis:
			return
		can -= miktar
		parlama = 1.0
		if not sessiz and ana != null:
			ana.vurus_efekti(position + Vector2(0, -30), miktar, kritik)
		if can <= 0.0:
			oldu = true
			remove_from_group("dusman")
			if ana != null:
				ana.kutu_acildi(position)
			queue_free()

	func geri_it(_yon, _guc):
		pass

	func yak(_sure, _hasar):
		pass

	func _draw():
		var k = clampf(t / inis, 0.0, 1.0)
		var yuk = (1.0 - k) * (1.0 - k) * 460.0
		var salin = sin(t * 3.0) * 8.0 * (1.0 - k)
		# gölge
		draw_circle(Vector2(0, 12), 20.0 * (0.5 + 0.5 * k), Color(0, 0, 0, 0.12 + 0.18 * k))
		var m = Vector2(salin, -yuk - 14.0)
		if k < 1.0:
			var tepe = m + Vector2(0, -62.0)
			var pts = PackedVector2Array()
			for i in range(13):
				var a = PI + PI * float(i) / 12.0
				pts.append(tepe + Vector2(cos(a) * 36.0, sin(a) * 22.0))
			draw_colored_polygon(pts, Color(0.92, 0.35, 0.25))
			draw_line(tepe + Vector2(-36, 0), m + Vector2(-14, -12), Color(0.2, 0.15, 0.12), 1.5)
			draw_line(tepe + Vector2(36, 0), m + Vector2(14, -12), Color(0.2, 0.15, 0.12), 1.5)
			draw_line(tepe + Vector2(0, 0), m + Vector2(0, -12), Color(0.2, 0.15, 0.12), 1.5)
			draw_arc(tepe, 36.0, PI, TAU, 14, Color(0.2, 0.1, 0.08), 2.0)
			draw_line(tepe + Vector2(-36, 0), tepe + Vector2(36, 0), Color(0.2, 0.1, 0.08), 2.0)
		var kutu = Rect2(m + Vector2(-19, -14), Vector2(38, 30))
		draw_rect(Rect2(kutu.position - Vector2(2, 2), kutu.size + Vector2(4, 4)), Color(0.18, 0.1, 0.05))
		draw_rect(kutu, Color(0.72, 0.50, 0.25))
		for j in range(1, 4):
			draw_line(kutu.position + Vector2(0, 7.5 * float(j)), kutu.position + Vector2(38, 7.5 * float(j)), Color(0.45, 0.28, 0.12), 1.6)
		draw_line(kutu.position, kutu.position + kutu.size, Color(0.45, 0.28, 0.12), 3.0)
		draw_line(kutu.position + Vector2(38, 0), kutu.position + Vector2(0, 30), Color(0.45, 0.28, 0.12), 3.0)
		if parlama > 0.0:
			draw_rect(kutu, Color(1, 1, 1, 0.6 * parlama))
		if k >= 1.0 and can < maks_can:
			var oran = clampf(can / maks_can, 0.0, 1.0)
			draw_rect(Rect2(-20, -34, 40, 5), Color(0.1, 0.05, 0.05))
			draw_rect(Rect2(-19, -33, 38.0 * oran, 3), Color(0.9, 0.7, 0.2))
