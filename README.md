# 🐾🌿🏙️ Letter Rush — Hayvan Bitki Şehir

> **Letter Rush** (TR: *Hayvan Bitki Şehir*) — online, çok oyunculu kelime kategori
> oyunu. Rastgele bir harf gelir; o harfle başlayan Hayvan, Bitki, Şehir, İsim, Eşya
> ve Ülke yaz, ilk biten **STOP** desin!

<p align="center">
  <img src="store/screenshots/01_home.png" width="22%"/>
  <img src="store/screenshots/02_lobby.png" width="22%"/>
  <img src="store/screenshots/03_game.png" width="22%"/>
  <img src="store/screenshots/04_reveal.png" width="22%"/>
</p>

📄 **[Gizlilik Politikası](PRIVACY.md)** · 🛟 **[Destek / Support](SUPPORT.md)**

---

Flutter ile yazılmış, **çok oyunculu** Hayvan-Bitki-Şehir oyunu. Arkadaşların bir
oda kodu ile katılır; her turda rastgele bir harf gelir, herkes o harfle başlayan
6 kategori doldurmaya çalışır: **Hayvan, Bitki, Şehir, İsim, Eşya, Ülke**. İlk
biten **STOP** der; cevaplar yerel kelime listesiyle otomatik puanlanır, listede
olmayanlar **oyuncu oylamasına** gider.

- **Backend:** Firebase Firestore (gerçek zamanlı oda/lobi/oyun durumu)
- **Doğrulama:** Uygulama içi Türkçe kelime listeleri (offline) + oyuncu oylaması
- **Hedef platform:** iOS (iPhone + iPad) — web ve Android de derlenir

### Ekstra özellikler
- 🎛️ **Lobi ayarları (host):** tur sayısı, süre ve kategori aç/kapa
- 🔊 **Ses + titreşim:** başlangıç, son 5 sn tik-tak + nabız sayaç, STOP kornası, kazanan fanfarı
- 🔗 **Davet linki:** `hbsehir://join/<KOD>` — paylaş, dokun, kod otomatik dolar
- 🎨 **Avatar/renk:** 12 emoji avatar + 8 renk; lobi/sonuç/skor tablosunda görünür

## Doğrulama ve Puanlama
Bir cevap üç yoldan değerlendirilir:
- **Listede var** → otomatik geçerli ✓
- **Doğru harfle başlıyor ama listede yok** → **oylama**: diğer oyuncular ✓/✗ verir;
  kabul oyu ret oyuna eşit/fazlaysa geçerli sayılır (kişi kendi cevabına oy veremez)
- **Boş / yanlış harf** → otomatik geçersiz ✗

Puanlar:
- Geçerli **ve benzersiz** cevap → **10 puan**
- Geçerli ama **başka oyuncuyla aynı** → **5 puan**
- Geçersiz → **0 puan**

## Kurulum (tek seferlik)

Firebase olmadan uygulama açılır ama bir kurulum uyarı ekranı gösterir. Online
oynamak için:

```bash
# 1) Firebase CLI ve giriş
npm i -g firebase-tools
firebase login

# 2) FlutterFire CLI
dart pub global activate flutterfire_cli

# 3) Proje kökünde — lib/firebase_options.dart'ı otomatik üretir
cd hayvan_bitki_sehir
flutterfire configure
```

`flutterfire configure` çalıştıktan sonra `lib/firebase_options.dart` dosyasındaki
placeholder anahtarlar gerçek değerlerle değişir. Ardından **`lib/firebase_config.dart`**
dosyasındaki bayrağı `true` yap (bu dosya flutterfire tarafından değiştirilmez):

```dart
const bool isFirebaseConfigured = true;
```

Son olarak [Firebase Console](https://console.firebase.google.com) → **Firestore
Database** → *Create database* (test modunda başlayabilirsin).

### Firestore güvenlik kuralları (geliştirme)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /rooms/{room}/{document=**} {
      allow read, write: if true; // sadece geliştirme! prod'da kısıtla
    }
  }
}
```

## Çalıştırma

```bash
flutter pub get
flutter run            # bağlı bir iOS cihaz/simülatör seçiliyse
# veya
open ios/Runner.xcworkspace   # Xcode'dan iPhone/iPad'e build
```

> İlk iOS derlemesinde CocoaPods bağımlılıkları (Firebase) kurulur; biraz
> sürebilir. Minimum **iOS 15** gereklidir (cloud_firestore şartı; Podfile ve
> Xcode hedefi buna ayarlandı).

## Test
```bash
flutter test    # yerel puanlama mantığı testleri (Firebase gerektirmez)
```

## Proje yapısı
```
lib/
├─ main.dart                  # Firebase init + uygulama girişi
├─ firebase_options.dart      # flutterfire configure üretir (placeholder)
├─ data/word_lists.dart       # Türkçe hayvan/bitki/şehir listeleri
├─ utils/turkish.dart         # Türkçe normalize + harf yardımcıları
├─ models/game_models.dart    # Oda, Oyuncu, Cevap, Kategori modelleri
├─ services/
│  ├─ room_service.dart       # Firestore oda/oyun akışı (host tetikler)
│  └─ scoring_service.dart    # Cevap doğrulama + puanlama
├─ screens/
│  ├─ home_screen.dart        # İsim gir, oda kur/katıl
│  ├─ room_screen.dart        # Duruma göre görünüm seçer
│  └─ setup_required_screen.dart
├─ widgets/
│  ├─ lobby_view.dart         # Lobi + oda kodu paylaşımı
│  ├─ game_view.dart          # Tur: harf, sayaç, 6 kutu, STOP
│  ├─ voting_view.dart        # Şüpheli cevaplar için oyuncu oylaması
│  ├─ reveal_view.dart        # Tur sonu cevap + puan
│  └─ finished_view.dart      # Nihai skor tablosu
└─ theme/app_theme.dart       # Görsel tema
```

## Oyun akışı
Sunucu fonksiyonu yoktur; **host (oda kurucu) istemcisi** durum geçişlerini
tetikler (başlat, süre dolunca puanla, sonraki tur). Diğer oyuncular Firestore
stream'leri ile canlı senkronize olur.
```
HomeScreen → (oda kur/katıl) → RoomScreen
   └─ lobby → playing → [voting] → reveal → (sonraki tur ...) → finished
                         ↑ sadece listede olmayan cevap varsa
```
