/// Türkçe metin yardımcıları — doğrulama ve karşılaştırma için.
library;

/// Türkçe harfleri ASCII'ye indirger ve küçük harfe çevirir.
/// "İSTANBUL" -> "istanbul", "Çınar" -> "cinar"
String normalizeTr(String input) {
  final lower = input
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .trim();
  const map = {
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'ö': 'o',
    'ş': 's',
    'ü': 'u',
  };
  final buffer = StringBuffer();
  for (final ch in lower.split('')) {
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString();
}

/// İki kelimeyi Türkçe-duyarsız karşılaştırır.
bool sameWordTr(String a, String b) => normalizeTr(a) == normalizeTr(b);

/// Bir kelimenin verilen harfle başlayıp başlamadığını kontrol eder.
bool startsWithLetterTr(String word, String letter) {
  final w = word.trim();
  if (w.isEmpty) return false;
  return normalizeTr(w[0]) == normalizeTr(letter);
}

/// Oyunda kullanılan harfler — Türk alfabesinden zor harfler çıkarıldı.
const List<String> oyunHarfleri = [
  'A', 'B', 'C', 'Ç', 'D', 'E', 'F', 'G', 'H', 'I', 'İ', 'K', 'L', 'M',
  'N', 'O', 'Ö', 'P', 'R', 'S', 'Ş', 'T', 'U', 'Ü', 'V', 'Y', 'Z',
];
