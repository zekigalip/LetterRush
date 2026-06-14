import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

/// Deep link (davet linki) yönetimi.
///
/// Link biçimi: `hbsehir://join/<KOD>`
/// Gelen link [pendingCode] üzerinden HomeScreen'e iletilir; oda kodu alanına
/// yazılır (otomatik katılmaz, kullanıcı isim girip katılır).
class DeepLinkService {
  static const String scheme = 'hbsehir';

  /// Bekleyen oda kodu (deep link'ten gelen). HomeScreen dinler.
  static final ValueNotifier<String?> pendingCode = ValueNotifier(null);

  static final AppLinks _appLinks = AppLinks();
  static bool _started = false;

  /// Uygulama açılışında çağrılır. Soğuk başlangıç + canlı linkleri dinler.
  static Future<void> init() async {
    if (_started) return;
    _started = true;
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) _handle(initial);
      _appLinks.uriLinkStream.listen(_handle, onError: (_) {});
    } catch (_) {
      // deep link desteklenmiyorsa sessizce geç
    }
  }

  static void _handle(Uri uri) {
    if (uri.scheme != scheme) return;
    // hbsehir://join/<KOD>
    final code = uri.host == 'join' && uri.pathSegments.isNotEmpty
        ? uri.pathSegments.first
        : (uri.queryParameters['code']);
    if (code != null && code.trim().isNotEmpty) {
      pendingCode.value = code.trim().toUpperCase();
    }
  }

  /// Bir oda için paylaşılabilir davet linki üretir.
  static String inviteLink(String code) => '$scheme://join/$code';

  /// Paylaşım için hazır metin.
  static String inviteText(String code) =>
      'Hayvan Bitki Şehir\'de bana katıl! 🐾🌿🏙️\n'
      'Oda kodu: $code\n'
      '${inviteLink(code)}';
}
