# Qubrix

Qubrix Android va iOS uchun QR dizayn muharriri hamda QR va shtrix-kod skaneri. Ikkala platformadagi identifikator `com.karimov.qubrix`. Interfeys o‘zbekcha, yorug‘ va qorong‘i mavzular tizim sozlamasiga moslashadi.

## Foydalanish

1. **Yaratish** bo‘limida havola yoki matn kiriting. Bo‘sh maydonda ko‘rinadigan namuna eksport qilinmaydi. Ilova kiritilgan matnni o‘zgartirmasdan kodlaydi.
2. **Uslub** bo‘limida namunalarni yon tomonga surib ko‘ring. **Shakl** orqali kataklar, burchak belgilari va kataklar orasidagi masofani boshqaring. **Rang** bo‘limida bir rang, gradient va fonni palitra yoki HEX qiymat bilan sozlang.
3. **Rasm** bo‘limida tayyor belgi yoki telefoningizdan surat tanlang. Surat markazidan kvadrat kesiladi. Logotipning o‘lchami va burchak radiusini yoki fon rasmining ko‘rinish darajasini o‘zgartirish mumkin.
4. Kodni bosib kattalashtiring. **O‘qilishini tekshirish** tugmasi chiqarilgan PNG faylni ZXing bilan o‘qib, natijani asl matn bilan solishtiradi. Chop etishdan oldin tayyor nusxani boshqa kamerada ham sinab ko‘ring.
5. **Nusxalash** QR rasmini almashuv buferiga joylaydi. Uni rasm qabul qiladigan ilovaga qo‘yish mumkin. **Ulashish** tizimning ulashish menyusini ochadi. Pastga yo‘nalgan o‘q PNG faylni saqlaydi. Android 9 va undan eski versiyalarda fayl joyini tanlang.
6. **Skaner** kameradan yoki galereyadagi rasmdan kod o‘qiydi. Natijani nusxalash, ulashish, saqlash yoki yangi QR kodga aylantirish mumkin. HTTP va HTTPS havolalari faqat **Ochish** tugmasi bosilganda ochiladi.
7. Xatcho‘p tugmasi yordamida dizayn yoki skaner natijasini **Saqlangan** bo‘limiga qo‘shing. Dizaynni bosganda muharrir uni rasm va sozlamalari bilan qayta ochadi.

## Tuzilish

- `lib/app` ilovaning asosiy vidjeti va Cubit provayderlarini birlashtiradi.
- `lib/core` ichida GoRouter, GetIt, mavzular, umumiy dialoglar va SQLite bazasi bor.
- `lib/features/home` uchta bo‘lim navigatsiyasini boshqaradi. iOS’da `ios/Runner/LiquidTabBar.swift` ishlaydi.
- `lib/features/studio` QR matritsasi, dizayn modeli, muharrir, PNG eksporti va media amallarini boshqaradi.
- `lib/features/scanner` kamera oqimini, galereya rasmlarini o‘qish va natijalarni ko‘rsatishni boshqaradi.
- `lib/features/library` saqlangan kodlar, qidiruv va dizaynlarni tiklash uchun javob beradi.

Kodlarni yaratish va o‘qish qurilmada bajariladi. Skaner tarixi avtomatik saqlanmaydi. Xatcho‘p bilan saqlangan matn va suratlar ilovaning SQLite bazasiga yoziladi. Nusxalash, galereyaga saqlash va ulashish amallari tizim xizmatlaridan foydalanadi.

## Chegaralar

- QR matn sig‘imi UTF-8 bo‘yicha 2 953 baytgacha. Markaziy rasm bilan H darajasidagi xato tuzatish uchun 1 273 baytgacha. Rasm kodga bezak sifatida qo‘shiladi.
- PNG kamida 1 536 × 1 536 piksel. Har bir katak butun sonli piksellardan iborat bo‘lishi uchun yakuniy o‘lcham avtomatik tanlanadi. To‘rt katak kengligida bo‘sh chet qoldiriladi.
- Kamera `mobile_scanner` orqali ishlaydi. Formatlar platforma va kamera imkoniyatlariga bog‘liq. Galereyada asosiy o‘quvchi natija bermasa `zxing_lib` qo‘llanadi. Kamera uchun haqiqiy telefon kerak.
- Ma’lumotlarni o‘qishda birinchi navbatda kodning to‘liq matni olinadi. Matn mavjud bo‘lmasa, dekodlangan baytlar UTF-8 yoki Base64 ko‘rinishida chiqariladi.

## Ishga tushirish va testlar

Loyiha Flutter 3.44.4 va Dart 3.12.2 bilan tekshirildi. Android uchun JDK 17 yoki yangiroq versiya, iOS uchun Xcode 26 va Swift Package Manager ishlatiladi.

```sh
flutter pub get
flutter run
flutter analyze
flutter test
```

macOS’da QR namunalarini Apple Vision bilan mustaqil tekshirish mumkin.

```sh
flutter test tool/qr_samples_test.dart
swift tool/verify_samples.swift
```

Ilova belgisi `lib/core/theme/brand.dart` faylida chiziladi. Uni o‘zgartirgandan so‘ng `flutter test tool/brand_test.dart` orqali ilova va ishga tushirish ekranining rasmlarini qayta yarating.

## Build va imzolash

```sh
flutter build apk --release
flutter build ios --simulator --debug
flutter build ios --release --no-codesign
```

Android uchun `android/key.properties` fayli bo‘lmasa, lokal sinov APK’si debug kaliti bilan imzolanadi. Play Store uchun shaxsiy upload kalitingizga tegishli `storeFile`, `storePassword`, `keyAlias` va `keyPassword` qiymatlarini shu faylga yozib, `flutter build appbundle --release` ishlating. `storeFile` mutlaq yoki `android/app` papkasiga nisbiy yo‘l bo‘lishi mumkin. Kalit fayllari Git’dan chiqarilgan.

iOS uchun imzosiz build qurilmaga o‘rnatilmaydi. App Store yoki TestFlight uchun `ios/Runner.xcworkspace` loyihasida Apple Developer jamoasi, sertifikat va provisioning profilini tekshirib, imzolangan arxiv yarating.

## Rasmiy sayt va maxfiylik

- [Qubrix sayti](https://zafarbek708k.github.io/qubrix/) va [maxfiylik siyosati](https://zafarbek708k.github.io/qubrix/privacy-policy.html)
- [English](https://zafarbek708k.github.io/qubrix/en/) · [Privacy Policy](https://zafarbek708k.github.io/qubrix/en/privacy-policy.html)
- [Русский](https://zafarbek708k.github.io/qubrix/ru/) · [Политика конфиденциальности](https://zafarbek708k.github.io/qubrix/ru/privacy-policy.html)

GitHub Pages `main` tarmog‘idagi `/docs` papkasini nashr qiladi. Uch tildagi matnlar `tool/site/content.py`, maxfiylik sahifalari `tool/site/policy.py` faylida. HTML va sayt xaritasini yangilash uchun `python3 -B tool/site/build.py` buyrug‘ini bajaring va yaratilgan sahifalarni ham commit qiling. CSS va sayt funksiyalari `docs/assets/site.css`, `docs/assets/site.js` fayllarida.

Veb-muharrir va ilova bir xil QR matritsa kodidan foydalanadi. `Encoder` o‘zgarsa, brauzer uchun JavaScript faylini yangilang.

```sh
mkdir -p build
dart compile js -O2 --no-source-maps tool/site/encoder.dart -o build/site-encoder.js
cp build/site-encoder.js docs/assets/encoder.js
```

Saytdagi shrift Manrope, litsenziya `docs/assets/manrope-OFL.txt` faylida. QR va Dart litsenziyalari `docs/assets/licenses.txt` faylida. Saytga yangi xizmatlar, ilovaga yangi SDK yoki ma’lumotlarni qayta ishlash funksiyalari qo‘shilsa, barcha til versiyalaridagi maxfiylik siyosatini ham tekshiring.

## Logo fayllari

- [SVG](assets/app-icon.svg) — vektorli belgi.
- [500 × 500 PNG](assets/app-icon-500.png) — yumaloq burchakli belgi.
- [512 × 512 PNG](assets/play-store-icon-512.png) — Google Play uchun to‘liq kvadrat belgi.

PNG fayllar `flutter test tool/brand_test.dart` orqali yaratiladi. SVG shakllari `BrandPainter` chizmasiga moslab saqlangan. Ularni yangilagandan so‘ng saytni qayta yarating.
