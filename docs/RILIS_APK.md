# APK Rilis Bertanda Tangan Sendiri (W9)

## 1. Buat keystore (sekali, simpan baik-baik, JANGAN di-commit)
```bash
keytool -genkey -v -keystore ~/remed-3015-key.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias remed3015
```

## 2. Buat android/key.properties (file ini sudah masuk .gitignore)
```properties
storePassword=<password keystore>
keyPassword=<password key>
keyAlias=remed3015
storeFile=/path/ke/remed-3015-key.jks
```
`android/app/build.gradle.kts` otomatis memakai signing ini bila file
tersebut ada; bila tidak ada, build memakai debug signing.

## 3. Build dan pasang
```bash
flutter build apk --release
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`
Pasang di HP, cek nama aplikasi tampil **REMED 3015** dan ikonnya,
lalu jalankan tanpa `flutter run`. Untuk pengumpulan final, salin APK
menjadi `AppMob-UAS-2411533015-AbdurRohim.apk`.
