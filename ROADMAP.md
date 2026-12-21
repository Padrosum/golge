# Gölge — yol haritası

## RC3 · Derin vardiya

Enter ile zor vardiyaya gir. Klasik kaçış düğmesiyle önceki üç vanalı hedefi oynayabilirsin. Her iki modda sayaç 100 saniye. Zor vardiyada sol üstteki hedefin yönünü takip et. Odaların girişleri sağ ve sol yan koridorlarda. Halkalı dikey borular dikkat dağıtmak için hâlâ çalışıyor.

| Oda | Görev | Açılan hedef |
|---|---|---|
| 01 Elektrik | İki sigortanın toplamıyla hedef akımı bul. | Vana 01 |
| 02 Arşiv | Gece vardiyası 22.00'de başlar. Gece yarısını hesaba kat. | Vana 02 |
| 03 Kazan | Altı lambayı en fazla yedi hamlede yak. Bir kol komşularını da değiştirir. | Telsiz |
| 04 Telsiz | Beş işareti ışık ve ses sırasıyla tekrar et. | Vana 03 |

Panelin önünde E'ye bas. Fare veya üst sıradaki 1–6 tuşlarıyla seçim yap. R düzeni sıfırlar veya diziyi yeniden oynatır. Esc panelden çıkar. Hatalı deneme 5 saniye götürür. Düşünürken geri sayım ve takip durur. Başarılı girişten sonra Gölge 2,8 saniye bekler. Fenerini hazır tut. Çıkıştaki iki son korunur.

21 Aralık 2026 · 1.0 aday sürüm 3 · [Ölçümler](TESTLER.md) · [Sürüm notları ve deneme formu](NOTLAR.md)

Oynanış uygulandı. Oyuncu değerlendirmesi, fiziksel ses testi ve iki temiz bilgisayarda onay bekliyor. RC3 GitHub ön sürümü olarak hazırlandı.

Karasu Pompa İstasyonu, B3. Oyuncu ilk turda kapıdan nasıl geçeceğini, ikinci turda kapıyı kimin tuttuğunu düşünsün.

Aşağıdaki sürüm numaraları planlama içindir. İşaretli maddeler mevcut yerel paketi gösterir. [Hikâye](game/HIKAYE.md) finali açıklar.

## Bugün oynanabilenler

- [x] Tek kat, üç vana, yükselen su, kuzey kapısı ve 100 saniyelik kaçış.
- [x] Fenerle durdurulabilen Gölge. Görüş, ses, son görülen yerde arama, devriye ve sabit yöne atılma.
- [x] Ana menü, azaltılmış efektler, performans modu ve menüden okunabilen öykü.
- [x] Godot projesi ve Linux x86_64 paketi.
- [ ] Bir turu elle tamamla. İlk vanaya kadar geçen süreyi, yakalanma yerini ve fenerin ne zaman anlaşıldığını kaydet.

## 0.3 · İki vuruş, bir cevap

- [x] B3 girişindeki kırmızı boruya bakıp E ile iki kez vurmayı sağla. Duvarın ardından tek vuruş gelsin. Vana ile borunun etkileşim alanları çakışmasın.
- [x] İlk seferde geri sayımı oyuncu koridora adım atınca başlat. Tekrar oynayan doğrudan geçebilsin.
- [x] Uzakta tek vuruş duyulunca en yakındaki boru titreşsin. Yönlü altyazı ve sesi kapatma seçeneği ekle.
- [x] İlk vanadan sonra boruya vurmak Gölge’yi sesin çıktığı noktaya çeksin. Oyuncu yürüyerek uzaklaşabilsin.

**Bitiş ölçütü** Oyuncu hiçbir metni okumadan iki vuruşa cevap geldiğini keşfedebiliyor. Sesi kapalı oynayan da cevabın yönünü seçebiliyor. Boruya hiç dokunmayan oyuncu mevcut kaçışı tamamlayabiliyor.

## 0.4 · Geri kalan saat

- [x] Girişte iki kardeşe ait iki vardiya kartı ve aralarında 100 saniye olan iki saat yerleştir.
- [x] İlk, ikinci ve son vana açıldığında sırayla gölgenin ters yöne düşmesini, “Gelme!” sesinin erkenden duyulmasını ve kuzey kapısına bir elin uzanmasını sahnele.
- [x] Vana olaylarını konuma göre değil açılma sırasına göre yönet. Kayıtlar kovalamaca ve saldırı uyarılarını bastırmasın.

**Bitiş ölçütü** Altı vana sıralamasının her birinde üç olay birer kez ve doğru sırada oynuyor. Yeniden başlatma tüm olayları sıfırlıyor.

## 0.5 · Bi tut

- [x] Kuzey kapısında çıkıp gitme ve dönüp kapıyı tutma seçeneklerini fiziksel etkileşimle kur. Kapıya ulaşınca karar için kısa bir süre tanı.
- [x] Çıkıp gidince öyküdeki bakış değişimini oyuncuya yaşat. Fener bu kez karşıdan oyuncunun yüzüne tutulsun.
- [x] Kapıyı tutan oyuncu için alternatif son tasarla. Önce yalnızca ses ve ışıkla dene. Son cümleyi açıklayan bir konuşma ekleme.
- [x] Sonları ayrı kaydet. Öyküyü bitiş ekranından tekrar okunabilir yap.

**Bitiş ölçütü** İki son da ulaşılabilir. Yakalanma, su basması ve final aynı karede birbirini tetiklemiyor. Kapıyı tutmak yanlışlıkla gerçekleşmiyor.

## 0.6 · Korku ve adalet

- [ ] Üç yeni oyuncuyla dene. Gölge’yi ilk fark ettikleri anı, neden yakalandıklarını ve kapıda ne anladıklarını sor.
- [x] Önce uyarı sesini ve saldırı duruşunu değerlendir. Sonra gerekirse 0,76 saniyelik hazırlığı ve 3,4 saniyelik sersemlemeyi ayrı ayrı ayarla.
- [ ] Kulaklık ve hoparlörde yönleri kontrol et. H ile azaltılmış efektlerde saldırı ipuçları kaybolmasın.
- [x] Radeon üzerinde 1080p yüksek ve performans modlarında kare sürelerini kaydet. Hedef performans modunda 60 FPS. Ölçmeden sonucu ilan etme.

**Bitiş ölçütü** Üç denek de ikinci turda en az bir savunma yöntemini yardımsız kullanıyor. Takipçi kapı ve köşelerde takılmıyor.

## 1.0 · Dağıtım adayı

- [ ] Linux ve Windows paketlerini temiz bilgisayarlarda aç. Türkçe karakterleri, sesleri, öykü metnini ve ayarların saklanmasını kontrol et.
- [x] Hareket, görünürlük, fener, atılma, altı vana sırası, iki son ve yeniden başlatma testlerini sürüm paketinde çalıştır.
- [x] Sürüm notları, kontrol listesi, kullanılan kaynakların lisansları ve gerçek oynanış görüntülerini hazırla.

**Bitiş ölçütü** İki platformda da yeni kurulumdan başlayarak her iki sona ulaşılabiliyor. Yayın kararı ayrıca verilecek.

## RC2 kontrolü
- Oyunu pencerede elle yönlendirilen, kareler arasında duran test kopyasıyla bitirdik. Gerçek zamanlı insan tepkisi ve fenerin ne zaman anlaşıldığı henüz ölçülmedi.
- Saldırı uyarısı, duruş ve iki farklı efekt ayarı 18 koşulda kontrol edildi. Süreler korundu. Iskalayan Gölge artık yarım saniye toparlanıyor.
- Ses kanalları ölçüldü. Fiziksel dinleme için Ayarlar menüsünde yön testi var.
- Linux ve Wine kontrolleri ayrı klasörlerde yapıldı. Yeni bilgisayarlardaki denemeler açık.
- Üç oyuncu için [deneme formu](OYUNCU-TESTI.md) hazır.
