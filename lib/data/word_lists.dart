/// Türkçe kelime listeleri — yerel (offline) doğrulama için kullanılır.
///
/// Liste tam (exhaustive) değildir; yaygın kullanılan kelimeleri içerir.
/// Doğrulama büyük/küçük harf ve Türkçe karakter duyarsızdır.
library;

class WordLists {
  /// Türkiye'nin 81 ili — tam liste.
  static const Set<String> sehirler = {
    'adana', 'adıyaman', 'afyonkarahisar', 'ağrı', 'amasya', 'ankara',
    'antalya', 'artvin', 'aydın', 'balıkesir', 'bilecik', 'bingöl', 'bitlis',
    'bolu', 'burdur', 'bursa', 'çanakkale', 'çankırı', 'çorum', 'denizli',
    'diyarbakır', 'edirne', 'elazığ', 'erzincan', 'erzurum', 'eskişehir',
    'gaziantep', 'giresun', 'gümüşhane', 'hakkari', 'hatay', 'isparta',
    'mersin', 'istanbul', 'izmir', 'kars', 'kastamonu', 'kayseri',
    'kırklareli', 'kırşehir', 'kocaeli', 'konya', 'kütahya', 'malatya',
    'manisa', 'kahramanmaraş', 'mardin', 'muğla', 'muş', 'nevşehir', 'niğde',
    'ordu', 'rize', 'sakarya', 'samsun', 'siirt', 'sinop', 'sivas',
    'tekirdağ', 'tokat', 'trabzon', 'tunceli', 'şanlıurfa', 'uşak', 'van',
    'yozgat', 'zonguldak', 'aksaray', 'bayburt', 'karaman', 'kırıkkale',
    'batman', 'şırnak', 'bartın', 'ardahan', 'iğdır', 'yalova', 'karabük',
    'kilis', 'osmaniye', 'düzce',
  };

  /// Yaygın hayvan adları.
  static const Set<String> hayvanlar = {
    // A
    'aslan', 'ayı', 'antilop', 'at', 'akrep', 'ahtapot', 'alabalık', 'arı',
    'albatros', 'ağustosböceği', 'ankakuşu', 'akbaba',
    // B
    'balık', 'baykuş', 'bukalemun', 'bizon', 'bülbül', 'böcek', 'balina',
    'bıldırcın', 'bal arısı', 'bambu ayısı',
    // C-Ç
    'ceylan', 'civciv', 'çakal', 'çıyan', 'çita', 'çekirge', 'çulluk',
    // D
    'deve', 'domuz', 'denizatı', 'denizyıldızı', 'devekuşu', 'dinozor',
    'dağ keçisi', 'danab',
    // E
    'eşek', 'engerek', 'edingen', 'ejderha', 'ergin',
    // F
    'fil', 'foka', 'firavun faresi', 'flamingo', 'fare',
    // G
    'gergedan', 'geyik', 'güvercin', 'gelincik', 'goril', 'guguk', 'gözlüklü ayı',
    // H
    'horoz', 'hindi', 'hamster', 'hamsi', 'helikopter böceği',
    // I-İ
    'ısırgan', 'ıstakoz', 'inek', 'iguana', 'istavrit',
    // J
    'jaguar', 'jerboa',
    // K
    'kedi', 'köpek', 'kurt', 'kaplan', 'kartal', 'kanarya', 'kaplumbağa',
    'karınca', 'kelebek', 'koyun', 'keçi', 'kanguru', 'kirpi', 'köstebek',
    'kunduz', 'karga', 'kuğu', 'kumru', 'kelaynak',
    // L
    'leylek', 'leopar', 'lama', 'levrek',
    // M
    'maymun', 'manda', 'martı', 'misk faresi', 'mors', 'mürekkep balığı',
    // N
    'newt', 'nesnas',
    // O-Ö
    'ördek', 'okapi', 'örümcek', 'öküz', 'oğlak',
    // P
    'panda', 'papağan', 'penguen', 'puma', 'pars', 'pelikan', 'porsuk',
    // R
    'ren geyiği', 'rakun', 'ringa',
    // S-Ş
    'sincap', 'sırtlan', 'serçe', 'salyangoz', 'sansar', 'sülün', 'sıçan',
    'şahin', 'şempanze',
    // T
    'tavşan', 'tavuk', 'timsah', 'tilki', 'tarla kuşu', 'turna', 'tosbağa',
    // U-Ü
    'uğur böceği', 'uçan balık', 'üveyik', 'uçurtma kuşu',
    // V
    'vaşak', 'vatoz',
    // Y
    'yılan', 'yarasa', 'yunus', 'yengeç', 'yaban domuzu', 'yaban ördeği',
    // Z
    'zürafa', 'zebra',
  };

  /// Yaygın bitki / ağaç / çiçek / sebze-meyve adları.
  static const Set<String> bitkiler = {
    // A
    'armut', 'ardıç', 'akasya', 'ayva', 'ananas', 'avokado', 'aspir',
    'akçaağaç', 'asma', 'arpa',
    // B
    'badem', 'biber', 'buğday', 'bambu', 'begonya', 'bezelye', 'böğürtlen',
    'bamya',
    // C-Ç
    'ceviz', 'civanperçemi', 'çam', 'çilek', 'çınar', 'çiğdem', 'çavdar',
    'çörek otu',
    // D
    'defne', 'domates', 'dut', 'dereotu', 'devedikeni',
    // E
    'elma', 'erik', 'enginar', 'eğrelti otu', 'ebegümeci',
    // F
    'fasulye', 'fındık', 'fesleğen', 'funda',
    // G
    'gül', 'greyfurt', 'gelincik', 'gerbera', 'göknar',
    // H
    'hıyar', 'hindiba', 'hurma', 'hanımeli', 'havuç',
    // I-İ
    'ısırgan', 'ıhlamur', 'incir', 'ıspanak', 'istakanya',
    // K
    'kavak', 'kiraz', 'karpuz', 'kayısı', 'kabak', 'kekik', 'kasımpatı',
    'kestane', 'köknar', 'kamış', 'kardelen',
    // L
    'lale', 'limon', 'lahana', 'leylak', 'lavanta',
    // M
    'menekşe', 'mısır', 'meşe', 'mandalina', 'mantar', 'maydanoz', 'marul',
    // N
    'nane', 'nar', 'narçiçeği', 'nergis', 'nohut',
    // O-Ö
    'orkide', 'ortanca', 'okaliptüs', 'oltu', 'ökse otu',
    // P
    'papatya', 'patates', 'pırasa', 'portakal', 'patlıcan', 'pamuk', 'pelin',
    // R
    'rezene', 'reyhan', 'roka',
    // S-Ş
    'sarımsak', 'salatalık', 'soğan', 'söğüt', 'sümbül', 'susam',
    'şeftali', 'şimşir',
    // T
    'turp', 'tütün', 'turunç', 'tarçın', 'tere',
    // U-Ü
    'uzunkavak', 'üzüm', 'ünnap', 'üvez',
    // V
    'vanilya',
    // Y
    'yasemin', 'yonca', 'yulaf', 'yer fıstığı',
    // Z
    'zeytin', 'zambak', 'zerdali', 'zencefil',
  };

  /// Yaygın Türkçe isimler (kişi adları).
  static const Set<String> isimler = {
    'ali', 'ayşe', 'ahmet', 'aslı', 'arda', 'aysu', 'aleyna',
    'burak', 'berk', 'büşra', 'banu', 'baran', 'beren',
    'can', 'cem', 'ceren', 'cihan', 'cansu',
    'çağla', 'çağrı', 'çetin', 'çağan',
    'deniz', 'derya', 'doğan', 'defne', 'damla', 'dilara',
    'emre', 'elif', 'ela', 'eren', 'ece', 'esra', 'enes',
    'fatma', 'furkan', 'funda', 'ferhat', 'fatih',
    'gül', 'gökhan', 'gizem', 'görkem', 'gamze',
    'hasan', 'hülya', 'hakan', 'hande', 'hilal',
    'ırmak', 'ışıl', 'ılgaz',
    'ismail', 'irem', 'ibrahim', 'ipek', 'ilker', 'ilayda',
    'kemal', 'kübra', 'kaan', 'kerem', 'kadir',
    'levent', 'leyla', 'lale', 'leman',
    'mehmet', 'murat', 'merve', 'melis', 'mert', 'mine',
    'nur', 'necati', 'nazlı', 'nilay', 'nehir',
    'onur', 'okan', 'oğuz', 'orhan', 'ozan',
    'ömer', 'özlem', 'özgür', 'öykü', 'özge',
    'pelin', 'pınar', 'polat',
    'rıza', 'rabia', 'recep', 'rüya',
    'selin', 'serkan', 'sude', 'sinan', 'sıla',
    'şeyma', 'şükrü', 'şevval', 'şahin',
    'tolga', 'tuğçe', 'taner', 'tuna', 'tarık',
    'ufuk', 'umut', 'uğur',
    'ümit', 'ülkü', 'ünal',
    'veli', 'volkan', 'vildan',
    'yusuf', 'yağmur', 'yasin', 'yaprak', 'yiğit',
    'zeynep', 'zehra', 'ziya', 'zafer', 'zeki',
  };

  /// Yaygın eşya / nesne adları.
  static const Set<String> esyalar = {
    'ayna', 'askı', 'araba', 'anahtar', 'abajur',
    'bardak', 'bıçak', 'battaniye', 'buzdolabı', 'bilgisayar',
    'cüzdan', 'cetvel', 'cam',
    'çatal', 'çanta', 'çaydanlık', 'çekiç', 'çarşaf',
    'dolap', 'defter', 'düğme', 'dürbün',
    'eldiven', 'ekran', 'elek',
    'fırça', 'fincan', 'fırın', 'fener',
    'gözlük', 'gardırop', 'gitar',
    'havlu', 'halı', 'hoparlör',
    'ızgara', 'ışıldak',
    'iğne', 'iplik', 'ibrik',
    'kalem', 'kitap', 'kaşık', 'kapı', 'koltuk', 'kupa',
    'lamba', 'levye', 'leğen',
    'masa', 'makas', 'minder', 'mendil',
    'naylon', 'numaratör',
    'oklava', 'ocak', 'oyuncak',
    'örtü', 'öğütücü',
    'pencere', 'perde', 'peçete', 'pil',
    'radyo', 'raf', 'rende',
    'sandalye', 'saat', 'sehpa', 'süpürge', 'silgi',
    'şemsiye', 'şişe', 'şal',
    'tabak', 'telefon', 'tencere', 'tava', 'tarak',
    'ütü',
    'vazo', 'valiz', 'vantilatör',
    'yatak', 'yastık', 'yorgan', 'yelpaze',
    'zil', 'zımba', 'zarf',
  };

  /// Ülke adları (Türkçe).
  static const Set<String> ulkeler = {
    'almanya', 'avusturya', 'arnavutluk', 'azerbaycan', 'afganistan',
    'arjantin', 'avustralya', 'amerika', 'angola',
    'belçika', 'brezilya', 'bulgaristan', 'bangladeş', 'bolivya',
    'cezayir', 'cibuti',
    'çin', 'çekya', 'çad',
    'danimarka',
    'estonya', 'endonezya', 'etiyopya', 'ekvador',
    'fransa', 'finlandiya', 'fas', 'filipinler', 'filistin',
    'gürcistan', 'gana', 'guatemala', 'gabon',
    'hindistan', 'hırvatistan', 'hollanda', 'honduras',
    'ırak',
    'italya', 'ispanya', 'iran', 'ingiltere', 'isveç', 'isviçre',
    'irlanda', 'izlanda',
    'kanada', 'kazakistan', 'kolombiya', 'küba', 'kenya', 'katar',
    'kıbrıs', 'kuveyt',
    'libya', 'lübnan', 'litvanya', 'letonya', 'lüksemburg',
    'macaristan', 'meksika', 'malezya', 'mısır', 'moğolistan', 'malta',
    'norveç', 'nijerya', 'nikaragua', 'nepal', 'namibya',
    'özbekistan',
    'polonya', 'portekiz', 'pakistan', 'panama', 'paraguay', 'peru',
    'romanya', 'rusya', 'ruanda',
    'suriye', 'sudan', 'somali', 'sırbistan', 'slovakya', 'slovenya',
    'singapur', 'senegal',
    'şili',
    'türkiye', 'tunus', 'tayland', 'tayvan', 'tacikistan',
    'ukrayna', 'uganda', 'uruguay',
    'ürdün',
    'venezuela', 'vietnam', 'vatikan',
    'yunanistan', 'yemen',
    'zimbabve', 'zambiya',
  };

  /// Kategori anahtarları ile listeleri eşler.
  static Set<String> forCategory(String key) {
    switch (key) {
      case 'hayvan':
        return hayvanlar;
      case 'bitki':
        return bitkiler;
      case 'sehir':
        return sehirler;
      case 'isim':
        return isimler;
      case 'esya':
        return esyalar;
      case 'ulke':
        return ulkeler;
      default:
        return const {};
    }
  }
}
