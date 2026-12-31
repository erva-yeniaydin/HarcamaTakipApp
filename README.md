# Akıllı Harcama Takip Uygulaması

Flutter ile geliştirilmiş, verileri cihazda SQLite ile saklayan bir harcama takip uygulaması (EFC304 final projesi).

## Özellikler

- Harcama ekleme, düzenleme ve silme
- Kategori yönetimi
- Aylık bütçe belirleme ve aşım uyarısı
- Aylık kategori dağılımı (pasta grafik) ve yıllık harcama (çubuk grafik)
- Aylar arasında geçiş
- Türkçe arayüz

## Kullanılan paketler

`provider`, `sqflite`, `fl_chart`, `intl`, `uuid`

## Proje yapısı

```
harcama_app/lib/
├── data/           # Veritabanı, DAO ve modeller
├── domain/         # Repository
├── providers/      # Durum yönetimi
├── presentation/   # Ekranlar ve bileşenler
└── main.dart
```

## Çalıştırma

Flutter SDK (Dart 3) kurulu olmalıdır.

```
cd harcama_app
flutter pub get
flutter run
```

Depoda yalnızca Android platform klasörü bulunur.
