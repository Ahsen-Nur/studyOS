# StudyOS Architecture

## Hedef

StudyOS yerel öncelikli bir “çalışma hafızasıdır”. İlk sürüm çevrimdışı çalışır,
oturum süresini doğru tutar ve pil tüketimini bir kronometre uygulamasının doğal
sınırında bırakır.

## Katmanlar

```text
presentation -> application -> domain <- data
```

- `domain`: Flutter ekranlarından ve SQLite'tan bağımsız iş nesneleri ile
  repository sözleşmesi.
- `application`: timer durum makinesi ve sorgu provider'ları.
- `data`: SQLite şeması ve repository adaptörü.
- `presentation`: Material 3 mobil/masaüstü arayüzü.

Bağımlılık tersine çevirme `StudyRepository` üzerinden yapılır. Bulut
senkronizasyonu daha sonra ikinci bir adaptör olarak eklenebilir.

## Timer doğruluğu ve düşük güç

Timer, her tick geldiğinde önceki değere bir saniye eklemez. Görünen süreyi şu
şekilde türetir:

```text
birikmiş süre + (şimdi - son devam zamanı)
```

Bu yaklaşım geciken frame'lerde ve uygulama arka plandayken süre kaymasını
önler. Bir saniyelik ticker yalnızca ekranı günceller:

- Arka planda ticker kapatılır.
- SQLite'a her saniye yazılmaz.
- Başlat, duraklat, devam, metin debounce'u ve yaşam döngüsü geçişlerinde
  checkpoint alınır.
- Uygulama tekrar açıldığında etkin oturum checkpoint'ten kurtarılır.

SQLite, okuma/yazma çakışmasını azaltmak için WAL ve `synchronous=NORMAL`
kullanır. Tarih ve süreler sorgu/veri bütünlüğü için integer olarak saklanır.

## Donanım ve platform tercihleri

Telefon ve bilgisayar için ayrı bir özel donanım gerekmiyor. En iyi
performans/watt seçimi, Flutter'ın release AOT derlemesi ve işletim sisteminin
yerel SQLite uygulamasıdır.

- Android: ARM64 öncelikli release paketi; gereksiz sürekli servis, wakelock,
  konum veya sensör kullanımı yok.
- macOS: Apple Silicon native release; periyodik iş sadece görünür etkin timer
  ekranında çalışır.
- Animasyonlar GPU'yu sürekli meşgul edecek şekilde tasarlanmadı.
- Analiz sorguları indekslidir; büyüyen geçmiş için sayfalama eklenebilir.

Harici bir masaüstü odak düğmesi istenirse ESP32-C3 gibi düşük güç bir cihaz
BLE üzerinden sadece başlat/durdur komutu gönderebilir. Zamanın ve verinin
tek doğruluk kaynağı yine uygulama olmalıdır. BLE bağlantısı aralıklı olmalı;
ESP32 light-sleep kullanmalı ve cihaz timer'ı ana kayıt olarak tutmamalıdır.

## Sonraki sınırlar

1. Veritabanı migration testleri ve session sayfalama.
2. Günlük hedefi ayarlardan yönetme.
3. Haftalık aggregate tablolarını ancak ölçüm sorguların pahalı olduğunu
   gösterirse ekleme.
4. Senkronizasyon için outbox deseni, idempotent UUID ve çatışma politikası.
5. Bildirimleri işletim sistemi planlayıcısına bırakma; arka plan polling
   kullanmama.
