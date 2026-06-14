# App Store Yayın Kontrol Listesi — Hayvan Bitki Şehir

Sürüm: **1.0.0 (build 1)** · Bundle ID: **com.zeki.hayvanBitkiSehir**

---

## 0) 🔴 Firebase — yayından ÖNCE (kritik)
- [ ] **Anonymous Auth'u aç:** Firebase Console → Authentication → Sign-in method →
      **Anonymous → Enable**. (Uygulama açılışta anonim giriş yapar; kapalıysa
      bağlanamaz ve kurulum ekranı gösterir.)
- [ ] **Güvenlik kurallarını yayınla:** `firebase deploy --only firestore:rules`
      (artık giriş şartı + 8 oyuncu limiti var — `firestore.rules`).
- [ ] _(Önerilen)_ **App Check** ekle (DeviceCheck/App Attest) — botnet/abuse'a karşı.

## 1) Apple Developer / App Store Connect
- [ ] App Store Connect → **My Apps → +** → New App
      (Platform: iOS, Ad: Hayvan Bitki Şehir, Bundle ID'yi seç, SKU: hbs-001)
- [ ] **App Information**: kategori (Word / Trivia), `store/metadata.md`'den doldur
- [ ] **Privacy Policy URL**: `PRIVACY.md`'yi bir yere yayınla (GitHub Pages, vb.) ve URL'yi gir
- [ ] **Support URL** gir

## 2) App Privacy (Data Collection beyanı)
App Store Connect → App Privacy → "Data Types":
- **Identifiers → User ID:** Topla (anonim kullanıcı kimliği)
  - Kullanım: **App Functionality** · Kimliğe bağlı: **Hayır** · Takip: **Hayır**
- **User Content → Other User Content:** (oyun cevapları/takma ad)
  - Kullanım: **App Functionality** · Kimliğe bağlı: **Hayır** · Takip: **Hayır**
- Reklam / analitik / takip: **YOK**
> Özet: "Data Not Linked to You", "No Tracking".

## 3) İmzalama (Xcode)
- [ ] Xcode → `ios/Runner.xcworkspace` aç
- [ ] Runner → Signing & Capabilities → **Team**'i seç (bireysel hesabın),
      **Automatically manage signing** açık
- [ ] Bundle ID `com.zeki.hayvanBitkiSehir` eşleştiğini doğrula

## 4) Build & Yükleme
```bash
flutter build ipa --release
# çıktı: build/ios/ipa/*.ipa
```
- [ ] `flutter build ipa` ile imzalı arşiv üret, **ya da** Xcode → Product → Archive →
      Distribute App → App Store Connect → Upload
- [ ] App Store Connect'te build işlenince (~10-30 dk) sürüme **ekle**

## 5) Ekran görüntüleri (HAZIR ✓)
- [x] **iPhone 6.9" (1320×2868):** `store/screenshots/01–04` (home, lobi, oyun, sonuç)
- [x] **iPad 13" (2064×2752):** `store/screenshots/ipad/01–04`
- [ ] App Store Connect → Media Manager'a yükle (iki cihaz boyutu için ayrı ayrı)
> Hepsi simülatörden native çözünürlükte üretildi, doğrudan yüklenebilir.

## 6) Gönderim
- [ ] Sürüm bilgisi, "What's New", App Review Notes (`metadata.md`) gir
- [ ] **Add for Review → Submit**
- [ ] İnceleme genelde 24-48 saat sürer

---

## Notlar
- iOS minimum sürüm: **15.0** (cloud_firestore şartı)
- exFAT diskte build: her seferinde `dot_clean -m ios` gerekir (bkz. proje notu)
- Reklam/satın alma yok → "Made for Kids" kategorisine girmeden 4+ uygun
