# mypi_e_checklist

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase Setup (Android & iOS)

Project ini sudah dikonfigurasi untuk Firebase dengan identifier berikut:
- Android applicationId: `id.cp.co.mypi_e_checklist`
- iOS bundle identifier: `id.co.cp.mypi-e-checklist`

### 1) Pastikan file konfigurasi Firebase ada di lokasi ini
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

### 2) Install dependency
```bash
flutter pub get
```

### 3) Jalankan aplikasi
```bash
flutter run
```

Jika muncul error terkait Firebase, jalankan sekali:
```bash
flutter clean
flutter pub get
flutter run
```

### 4) Validasi baca data Firestore
Service pembacaan ada di `lib/services/contact_verification_service.dart` dan membaca koleksi:
- `contact_verifications`

Query yang digunakan:
- `phone == <input>` (jika input nomor telepon)
- `email == <input>` (jika input email)

Pastikan Firestore Rules mengizinkan read untuk data yang Anda uji.
