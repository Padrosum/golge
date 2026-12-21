# Gölge

Karasu Pompa İstasyonu’nun 42 metre altında su yükseliyor. Üç vanayı açıp kuzey kapısına ulaşmak için 100 saniyen var. Gölge adımlarını duyuyor. Kapı açıldığında son karar sana kalacak.

[Linux ve Windows için indir](https://github.com/Padrosum/golge/releases/tag/v1.0.0-rc.3) · [Yol haritası](ROADMAP.md) · [Testler](TESTLER.md)

![Karasu Pompa İstasyonu](menu.png)

## Oyna

İşletim sistemine uygun ZIP dosyasını çıkar. Linux’ta `./Gölge`, Windows’ta `Gölge.exe` ile başlat. Linux’ta çalıştırma izni gerekiyorsa oyun klasöründe `chmod +x ./Gölge` komutunu kullan.

**Derin vardiya** modunda dört odanın panellerini çözerek vanalara eriş. Panel açıkken süre durur. Her yanlış cevap beş saniye götürür. **Klasik kaçış** modunda doğrudan üç vanayı arayabilirsin.

| Tuş | İşlev |
|---|---|
| WASD · Shift | Yürü · Koş |
| F | Feneri aç veya kapat. Gölge’ye tutarak onu durdur. |
| E | Paneli aç, boruya vur veya basılı tutarak vanayı çevir |
| 1–6 · R | Panelde seçim yap · Bulmacayı sıfırla |
| Esc | Panelden çık veya oyunu duraklat |
| G · H | Performans modu · Azaltılmış efektler |
| F8 | Tur özetini aç veya kapat |

“Gelme!” repliği yapay zekâ ile üretilmiştir. [EMA Lightning](https://huggingface.co/canberkkkkkk/ema-lightning) kullanıldı.

Oyun ani sesler ve titreşen ışıklar içerir. [Hikâyede](game/HIKAYE.md) final anlatılıyor.

<details>
<summary>Dört oda ve bulmaca ekranları</summary>

![Elektrik, arşiv, kazan ve telsiz odaları](all.jpg)

</details>

## Kaynaktan çalıştır

Godot 4.7.2 ile `game/project.godot` dosyasını içe aktar ve F5’e bas. Sahne oyun başladığında oluşturulur. Dokular ve sesler depoya dahil.

```sh
cd game
godot --headless --import
godot --headless -- --check
godot --headless -- --rooms
godot --headless -- --deep-route
godot
```

Dışa aktarma için Godot sürümüne uygun şablonları kur. `game` klasöründe `godot --headless --export-release Linux ../Gölge` veya `godot --headless --export-release Windows ../Gölge.exe` komutunu kullan.

[Deneme formu](OYUNCU-TESTI.md) · [Sürüm notları ve kaynaklar](NOTLAR.md) · [Godot lisansları](GODOT-LICENSES.txt)
