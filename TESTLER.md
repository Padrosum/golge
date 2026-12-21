# Gölge • 1.0 aday sürüm testleri

## 21 Aralık 2026 · Radeon Renoir / Vulkan Forward+

1920×1080 görüntü alanı. Koridorda kamera dönüşü, her modda 40 ısınma ve 180 ölçüm karesi. VSync kapalı, ses sürücüsü Dummy. Performans modunda 3B iç ölçek %72. Kare hızları ortalama kare süresinden hesaplandı. Bu kısa sahne tam turu veya en ağır sahneyi temsil etmez.

| Mod | Ortalama ms | Medyan ms | %95 ms | FPS |
|---|---:|---:|---:|---:|
| Yüksek | 36.26 | 33.709 | 38.731 | 27.6 |
| Performans | 10.35 | 10.959 | 12.216 | 96.6 |

## Paket testleri

Linux x86_64 ve ayrı Wine profili altındaki Windows x86_64 paketleri aynı testleri geçti. Oyun komutuna aşağıdaki seçenekleri ekleyerek tekrarlanabilir.

- `--headless -- --check` bekleme, çift vuruş, cevap, dikkat dağıtma, altı vana sırası, iki seçim, kazara tutma engeli, su basması önceliği, fener, arama ve atılma. Sıralama testinde vanalara doğrudan konumlanılır ve takipçi sersemletilir.
- `--headless -- --route` hareket ve etkileşim girdileri ile takipçi açık tam yol. İlk vana 2,72 sn, ikinci 9,77 sn, üçüncü 17,08 sn, kapı kararı 25,75 sn. Otomatik oyuncu feneri tam isabetle kullanır. İlk savunmasız denemede 5,4 sn'de yakalandı.
- `--headless -- --reload-test` ayrı geçici ayar dosyasıyla sahne yeniden yüklendi. İki son, ses, düşük grafik ve azaltılmış efektler korundu. Olay dizisi ve vana sayısı sıfırlandı.
- `-- --bench` grafik testi. [Vardiya kartları](cards.png), [boru](pipe.png) ve [kapı](door.png) oyun motorunda hazırlanmış kontrol kareleridir.

## Açık kontroller

Üç yeni oyuncuyla anlaşılırlık ve zorluk değerlendirmesi, elle tam tur, hoparlör ve kulaklıkta yön algısı, temiz Linux ve yerel Windows kurulumu. Bunlar tamamlanmadan 1.0 kararlı sürüm olarak işaretlenmedi. Saldırı hazırlığı ve sersemleme süresi oyuncu verisi beklediği için değişmedi.

## RC2 • 21 Aralık 2026

Pencereli test kopyasında yön ve tuşlar adım adım seçildi. Aralarda simülasyon durdu. Vana sırası 1 → 3 → 2. İlk vana 3,0 sn, ilk görüş 8,6 sn, ilk fener durdurması 17,2 sn, kapı 19,7 sn. Kapıyı tutarak İki Vuruş sonuna ulaşıldı. [Özet](tur.jpg). Bu tur gerçek oyuncu süresi olarak kullanılamaz.

- `--headless -- --balance` 3,6 metre mesafeden başlayan 18 deneme. İki efekt ayarında 9 farklı kaçış gecikmesi. İlk koşulda erken kaçan oyuncu, durduğunda 115 kare dolmadan yeniden yakalanıyordu. Iskalamaya 0,5 sn toparlanma eklendi. 60 Hz simülasyonda 46. karede atılma başlıyor. 57 kareye kadar geciken denemelerde oyuncu kurtuldu. 63 ve 69 karede yakalandı. İki modda da saldırı metni, sesin başlatılması ve duruş doğrulandı. Fener 39 kare, sersemleme 205 kare ölçüldü. Bunlar fiziksel oyuncu tepkisi ölçümü değildir.
- `--headless -- --mix` Godot stereo karışımında iki yönde de hedef kanalın enerjisi karşı kanalın yaklaşık 3,86 katı. Fiziksel cihaz testi açık.
- `-- --startup-test` pencere, ayarlar ve hikâye yükleme kontrolü. Grafik denemesi Dummy ses sürücüsüyle yapıldı. Windows çalıştırması Wine üzerinden.
- Önceki RC1 performans tablosu tarihsel ölçümdür.

## RC3 · Derin vardiya

- `--headless -- --rooms` 256 rastgele kurulumda tek sigorta çözümü, çözülebilir ve baştan tamamlanmamış altı lambalı panel, arşiv ve telsiz verisi kontrol edildi. Dört odanın girişleri ve Gölge'nin içerideki hedefe ulaşması denendi. Yanlış cevap cezası, sıfırlama, telsiz tekrarı ve panel kilitleri sınandı.
- `--headless -- --deep-route` hareket tuşlarıyla dört odaya giriş, panel etkileşimleri ve üç vana. Takipçi açıkken kapı kararına 28,18 oyun saniyesinde ulaşıldı. Otomatik test doğru yanıtları hesaplar ve feneri doğrudan hedefler. Bu süre ilk kez oynayan birinin çözme süresini ölçmez.
- `--headless -- --route` klasik hedef hâlâ oynanabilir. Klasik mod önceki görevleri yeni haritada kullanır. Kayıtlı iki son ve ayarlar ortaktır.
- Önceki performans ölçümleri yeni odalardan önce alındı. Zor vardiyada gerçek oyuncu denemesi bekliyor.
