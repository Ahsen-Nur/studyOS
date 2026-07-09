# StudyOS

Süreyi değil emeği görünür yapan, yerel öncelikli Flutter çalışma günlüğü.

## MVP

- Serbest çalışma oturumu başlatma
- Duraklatma, devam etme ve arka planda doğru süre hesabı
- Konu, hedef ve canlı not
- SQLite kalıcılığı ve yarım oturum kurtarma
- Günlük toplam, hedef ilerlemesi ve oturum geçmişi
- Android/macOS için responsive Material 3 arayüz
- Sistem açık/koyu tema desteği

## Kurulum

Bu kaynak paketi platform runner dosyalarını bilinçli olarak içermez. Güncel
Flutter SDK ile proje kökünde:

```bash
flutter create --platforms=android,macos .
flutter pub get
flutter analyze
flutter test
flutter run
```

Release doğrulaması:

```bash
flutter build apk --release
flutter build macos --release
```

## Yapı

```text
lib/
  app/                  tema ve uygulama kökü
  core/                 SQLite ve ortak zaman araçları
  features/
    dashboard/
    sessions/
    shell/
    timer/
```

Teknik kararlar, düşük güç yaklaşımı ve donanım notları
[`docs/architecture.md`](docs/architecture.md) içindedir.
