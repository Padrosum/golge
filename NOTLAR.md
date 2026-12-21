# Gölge • 1.0 dağıtım adayı 3

## RC3 · Derin vardiya

Enter ile zor vardiyaya gir. Klasik kaçış düğmesiyle önceki üç vanalı hedefi oynayabilirsin. Her iki modda sayaç 100 saniye. Zor vardiyada sol üstteki hedefin yönünü takip et. Odaların girişleri sağ ve sol yan koridorlarda. Halkalı dikey borular dikkat dağıtmak için hâlâ çalışıyor.

| Oda | Görev | Açılan hedef |
|---|---|---|
| 01 Elektrik | İki sigortanın toplamıyla hedef akımı bul. | Vana 01 |
| 02 Arşiv | Gece vardiyası 22.00'de başlar. Gece yarısını hesaba kat. | Vana 02 |
| 03 Kazan | Altı lambayı en fazla yedi hamlede yak. Bir kol komşularını da değiştirir. | Telsiz |
| 04 Telsiz | Beş işareti ışık ve ses sırasıyla tekrar et. | Vana 03 |

Panelin önünde E'ye bas. Fare veya üst sıradaki 1–6 tuşlarıyla seçim yap. R düzeni sıfırlar veya diziyi yeniden oynatır. Esc panelden çıkar. Hatalı deneme 5 saniye götürür. Düşünürken geri sayım ve takip durur. Başarılı girişten sonra Gölge 2,8 saniye bekler. Fenerini hazır tut. Çıkıştaki iki son korunur.

Deneme sürümü · 21 Aralık 2026 · Godot 4.7.2 · x86_64

Arşivi çıkar. Linux'ta Gölge, Windows'ta Gölge.exe dosyasını aç. Linux dosyasının çalıştırma izni kaybolmuşsa aynı klasörde `chmod +x ./Gölge` komutunu kullan. Godot kurman gerekmez.

## İlk tur

- Enter ile vardiyaya başla. Fareyle bak, WASD ile yürü, Shift ile koş. İlk odada süre işlemez. Arkanda iki kart var.
- Pirinç halkalı dikey kırmızı boruya bakıp iki saniye içinde iki kez E'ye bas. Cevabı dinle. Gölge uyanınca bunu dikkatini başka yöne çekmek için kullanabilirsin.
- Vanaya bakarken E'yi basılı tut. İlk vanada Gölge uyanır. F feneri açıp kapatır. Işığı Gölge'nin üzerine tutarak zaman kazanırsın.
- Kuzey kapısındaki seçimde sayaç ve takip durur. W'yi bırakıp kapıya doğru tekrar ilerle veya arkana dönüp E'yi 1,4 saniye tut. Bitişte T ile öyküyü oku. Menüdeki sayaç iki ayrı sonu izler.
- Esc duraklatır. Duraklatınca Enter devam eder, R yeni tur açar, M menüye götürür. G performans modunu, H azaltılmış efektleri değiştirir.
- Ayarlar menüsünden sesi ve yönlü altyazıları değiştir. Ses kapalıyken vuruş yönü görünür kalır. Tercihler ve keşfedilen sonlar Godot kullanıcı dizinindeki karasu.cfg dosyasında tutulur.

## Bu sürümde

Üç vananın açılış sırası serbest. Ters gölge, yankı ve kapıdaki el her turda sırasıyla görünür. Gölge duyduğu son vuruşa yönelir. Bir önceki görsel temas artık bu sesi yanlışlıkla silmez. Son seçimi için koşarak kapıya çarpmak yeterli olmaz.

## Deneme listesi

- [ ] Yeni oyuncu ilk vanayı ne zaman buldu? Gölge'yi hangi anda fark etti?
- [ ] İlk yakalanmanın yeri ve nedeni anlaşıldı mı? İkinci turda fener veya yana kaçış yardımsız kullanıldı mı?
- [ ] Kapıdaki iki seçenek ne ifade etti? Sonun neden değiştiği anlaşılabildi mi?
- [ ] Kulaklık ve hoparlörde yankının yönü, hırlama ve ikinci vana repliği ayırt ediliyor mu? H açıkken saldırı hareketi anlaşılır mı?
- [ ] Temiz Linux ve Windows kurulumlarında Türkçe karakterler, ses, ayarların tekrar açılışta korunması ve iki son kontrol edildi mi?

## Kaynaklar

Godot ve bileşenlerinin bildirimleri GODOT-LICENSES.txt içinde. Oyun görüntüleri ve sahne geometrisi bu proje için üretildi. Doku ve temel seslerin üretim kodu kaynak projede assets.py içinde. “Gelme!” yerel EMA ses motorundan alındı, FFmpeg ile perdesi düşürüldü ve yankı eklendi. Bu ses yapay zekâ ile üretilmiştir. [EMA Lightning](https://huggingface.co/canberkkkkkk/ema-lightning) kodu ve ağırlıkları Apache 2.0 lisanslıdır. Pakete yalnızca işlenmiş ses eklendi. Paketler deneme amaçlıdır.

## RC2
- F8 ile tur özeti. İlk vana, ilk görünme, fenerle ilk durdurma ve yakalanma konumu. Özet o turda kalır.
- Ayarlar → Yön testi. Sesi açıp sol ve sağ vuruşu karşılaştır.
- Iskalama sonrası 0,5 saniyelik toparlanma. Fenerin ve saldırı hazırlığının süreleri korunuyor.
- Çıkışta ses oynatıcıları durduruluyor. Ayrıntılar TESTLER.md içinde.
