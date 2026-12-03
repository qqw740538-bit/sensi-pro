import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// IDs تجريبية من Google. بدلهم بديالك غير قبل النشر.
const rewardedId = 'ca-app-pub-3940256099942544/5224354917';
const bannerId = 'ca-app-pub-3940256099942544/6300978111';

const red = Color(0xFFFF3B30);
const orange = Color(0xFFFF7A00);
const gold = Color(0xFFFFC400);
const bg = Color(0xFF09090B);
const card = Color(0xFF15151C);
const fire = LinearGradient(colors: [red, orange, gold]);

const languages = <String, String>{'ar': 'العربية', 'en': 'English', 'fr': 'Français'};
final lang = ValueNotifier<String>('ar');

// الترتيب: العربية، الإنجليزية، الفرنسية
const texts = <String, List<String>>{
  'favorites': ['المفضلة', 'Favorites', 'Favoris'],
  'tools': ['الأدوات', 'Tools', 'Outils'],
  'fav_empty': ['لا توجد هواتف محفوظة. اضغط على النجمة بجانب هاتفك.', 'No saved phones. Tap the star next to your phone.', 'Aucun téléphone. Touchez l\'étoile à côté du vôtre.'],
  'detect': ['اكتشاف هاتفي تلقائيًا', 'Detect my phone', 'Détecter mon téléphone'],
  'not_found': ['لم نتعرف على هاتفك، ابحث عنه في القائمة', 'Phone not recognised, search the list', 'Téléphone non reconnu, cherchez dans la liste'],
  'names': ['زخرفة الأسماء', 'Name styler', 'Pseudos stylés'],
  'name_hint': ['اكتب اسمك بالحروف اللاتينية', 'Type your name', 'Écrivez votre pseudo'],
  'name_note': ['اضغط للنسخ. قد لا تقبل اللعبة بعض الرموز.', 'Tap to copy. The game may reject some symbols.', 'Touchez pour copier. Le jeu peut refuser certains symboles.'],
  'guide': ['الشرح بالصور', 'Illustrated guide', 'Guide illustré'],
  'g1': ['افتح اللعبة ثم اضغط على الإعدادات', 'Open the game, then tap Settings', 'Ouvrez le jeu puis Paramètres'],
  'g2': ['اختر الحساسية وأدخل القيم', 'Open Sensitivity and enter the values', 'Ouvrez Sensibilité et saisissez les valeurs'],
  'g3': ['لتغيير DPI: في إعدادات الهاتف اضغط على رقم الإصدار 7 مرات', 'For DPI: in phone settings tap Build number 7 times', 'Pour le DPI : touchez 7 fois le numéro de build'],
  'g4': ['في خيارات المطور ابحث عن أصغر عرض', 'In Developer options find Smallest width', 'Dans Options développeur, trouvez Largeur minimale'],
  'g_warn': ['سجّل القيمة الأصلية قبل أي تغيير لتعود إليها، وغيّر بخطوات صغيرة.', 'Write down the original value first and change it in small steps.', 'Notez la valeur d\'origine et modifiez par petites étapes.'],
  'request': ['اطلب إضافة هاتفك', 'Request your phone', 'Demander votre téléphone'],
  'update': ['تحديث', 'Update', 'Mise à jour'],
  'share': ['مشاركة عبر واتساب', 'Share on WhatsApp', 'Partager sur WhatsApp'],
  'noDpi': ['لا يحتاج DPI', 'No DPI needed', 'Pas de DPI'],
  'keepDpi': ['اتركه كما هو', 'Leave as is', 'Ne pas changer'],
  'dpi_note': ['قيمة DPI تقريبية. سجّل قيمتك الأصلية قبل تغييرها.', 'DPI is approximate. Note your original value before changing it.', 'Le DPI est approximatif. Notez votre valeur avant de changer.'],
  'version': ['الإصدار', 'Version', 'Version'],
  'phones_total': ['عدد الهواتف', 'Phones', 'Téléphones'],
  'langs': ['اللغات', 'Languages', 'Langues'],
  'subtitle': ['إعدادات الحساسية و DPI لهاتفك', 'Sensitivity and DPI for your phone', 'Sensibilité et DPI pour votre téléphone'],
  'phones': ['قائمة الهواتف', 'Phones', 'Téléphones'],
  'custom': ['إعداد مخصص', 'Custom', 'Personnalisé'],
  'ad_text': ['شاهد إعلانًا قصيرًا لعرض الحساسية', 'Watch a short ad to see the settings', 'Regardez une courte publicité pour voir les réglages'],
  'watch': ['مشاهدة الإعلان', 'Watch ad', 'Voir la publicité'],
  'later': ['لاحقًا', 'Not now', 'Plus tard'],
  'about': ['حول التطبيق', 'About', 'À propos'],
  'ok': ['حسنًا', 'OK', 'OK'],
  'hint': ['مثال: a12 أو note 11', 'Example: a12 or note 11', 'Exemple : a12 ou note 11'],
  'all': ['الكل', 'All', 'Tous'],
  'count': ['عدد الهواتف', 'Phones found', 'Téléphones trouvés'],
  'empty': ['لم نجد هذا الهاتف. جرّب الإعداد المخصص.', 'Phone not found. Try the custom tab.', 'Téléphone introuvable. Essayez le mode personnalisé.'],
  'eco': ['اقتصادي', 'Entry level', 'Entrée de gamme'],
  'mid': ['متوسط', 'Mid range', 'Milieu de gamme'],
  'high': ['قوي', 'High end', 'Haut de gamme'],
  'refresh': ['معدل تحديث الشاشة', 'Screen refresh rate', 'Fréquence de l\'écran'],
  'style': ['أسلوب اللعب', 'Play style', 'Style de jeu'],
  'onetap': ['طلقة واحدة', 'One tap', 'One tap'],
  'spray': ['رشاشات SMG', 'SMG spray', 'Rafales SMG'],
  'balanced': ['متوازن', 'Balanced', 'Équilibré'],
  'generate': ['توليد الحساسية', 'Generate', 'Générer'],
  'general': ['عام', 'General', 'Général'],
  'reddot': ['النقطة الحمراء', 'Red Dot', 'Point rouge'],
  'x2': ['منظار 2X', '2X Scope', 'Lunette 2X'],
  'x4': ['منظار 4X', '4X Scope', 'Lunette 4X'],
  'sniper': ['القناصة', 'Sniper', 'Sniper'],
  'look': ['النظر الحر', 'Free Look', 'Vue libre'],
  'button': ['حجم زر الإطلاق', 'Fire button size', 'Taille du bouton de tir'],
  'copy': ['نسخ الإعدادات', 'Copy settings', 'Copier les réglages'],
  'copied': ['تم النسخ ✅', 'Copied ✅', 'Copié ✅'],
  'note': ['قيم مقترحة كبداية، عدّلها حسب أسلوب لعبك.', 'Suggested starting values. Adjust them to your play style.', 'Valeurs de départ suggérées. Ajustez-les à votre jeu.'],
};

String tr(String key) => texts[key]?[languages.keys.toList().indexOf(lang.value)] ?? key;

Future<void> setLanguage(String code) async {
  lang.value = code;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('lang', code);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('lang') ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  lang.value = languages.containsKey(saved) ? saved : 'en';
  MobileAds.instance.initialize();
  runApp(const App());
}

class Sensi {
  final String brand, name, ram, dpi;
  final int general, redDot, x2, x4, sniper, look, button;
  final bool real;
  const Sensi(this.brand, this.name, this.ram, this.general, this.redDot, this.x2, this.x4,
      this.sniper, this.look, this.dpi, this.button,
      {this.real = false});
}

// لكل ماركة: [اقتصادي، متوسط، قوي]
const models = <String, List<String>>{
  'Samsung': ['A03,A03s,A04,A04s,A04e,A05,A05s,A06,A10,A10s,A11,A12,A13,A14,A15,A16,A20,A20s,A21s,A22,M12,M13,M14', 'A23,A24,A25,A30,A31,A32,A33,A34,A35,A50,A51,A52,A53,A54,A55,A70,A71,A72,A73,M31,M32,M33', 'S20,S20 FE,S21,S21 FE,S22,S22 Ultra,S23,S23 Ultra,S24,S24 Ultra,Note 10,Note 20'],
  'Xiaomi': ['Redmi 9,Redmi 9A,Redmi 9C,Redmi 10,Redmi 10A,Redmi 10C,Redmi 12,Redmi 12C,Redmi 13C,Redmi 14C,Redmi A1,Redmi A2,Redmi A3,Poco C65', 'Redmi Note 8,Redmi Note 9,Redmi Note 10,Redmi Note 10 Pro,Redmi Note 11,Redmi Note 11 Pro,Redmi Note 12,Redmi Note 12 Pro,Redmi Note 13,Redmi Note 13 Pro,Poco M4 Pro,Poco M6 Pro,Poco X3', 'Poco X3 Pro,Poco X5 Pro,Poco X6,Poco X6 Pro,Poco F3,Poco F4,Poco F5,Poco F6,Xiaomi 12,Xiaomi 13'],
  'Oppo': ['A15,A16,A17,A18,A38,A5s', 'A54,A57,A58,A74,A77,A78,A94,Reno 5,Reno 6,Reno 7,Reno 8', 'Reno 10,Reno 11,Reno 12,Find X5'],
  'Realme': ['C11,C21Y,C25,C30,C33,C35,C51,C53,C61', 'C55,C67,8,8 Pro,9,9 Pro,10,11,11 Pro', 'GT Neo 3,GT 2,GT 6,12 Pro+'],
  'Infinix': ['Smart 6,Smart 7,Smart 8,Hot 10,Hot 11,Hot 12,Hot 20,Hot 30i,Hot 40i', 'Hot 30,Hot 40,Hot 40 Pro,Note 12,Note 30,Note 40', 'GT 10 Pro,GT 20 Pro,Zero 30'],
  'Tecno': ['Spark 8,Spark 10,Spark 20,Spark Go,Pop 7', 'Camon 19,Camon 20,Camon 30,Pova 4,Pova 5,Pova 6', 'Phantom X2'],
  'Vivo': ['Y02,Y12s,Y15s,Y17s,Y20', 'Y21,Y27,Y36,V23,V25,V27', 'V29,V30,iQOO Neo 7'],
  'Huawei': ['Y5p,Y6p,Y7a', 'Y9a,Y9 Prime,Y70,Nova 9,Nova 11i', 'P30 Pro,P40,Mate 20 Pro'],
  'Honor': ['X5,X6,X7', 'X8,X9,X9b', '90,200'],
  'iPhone': ['', '7 Plus,8,8 Plus,X,XR,XS,XS Max,SE 2020,11', '11 Pro,11 Pro Max,12,12 Pro Max,13,13 Pro Max,14,14 Pro,14 Pro Max,15,15 Pro Max,16,16 Pro Max'],
};

// من freefiremania.com.br (ديسمبر 2026): [General, Free Look, DPI]
// المصدر كينقص 15 من General ف كل منظار.
const sourced = <String, List<int>>{
  'Samsung A03s': [180, 19, 320],
  'Samsung A05': [185, 19, 320],
  'Samsung A05s': [188, 19, 320],
  'Samsung A12': [180, 19, 320],
  'Samsung A13': [185, 19, 320],
  'Samsung A14': [190, 20, 320],
  'Samsung A15': [185, 19, 320],
  'Samsung A25': [188, 19, 320],
  'Samsung A32': [200, 20, 320],
  'Samsung A54': [175, 18, 411],
  'Samsung A55': [173, 18, 401],
  'Xiaomi Redmi 12': [175, 18, 395],
  'Xiaomi Redmi 12C': [185, 19, 320],
  'Xiaomi Redmi 13C': [182, 19, 320],
  'Xiaomi Redmi Note 11': [172, 18, 395],
  'Xiaomi Redmi Note 11 Pro': [172, 18, 395],
  'Xiaomi Redmi Note 13': [175, 18, 395],
  'Xiaomi Redmi Note 13 Pro': [178, 18, 395],
  'Oppo A54': [173, 18, 320],
  'Realme C53': [175, 18, 320],
  'Realme C55': [175, 18, 320],
  'Infinix Hot 30': [188, 19, 320],
  'Infinix Hot 40': [175, 18, 396],
  'Infinix Note 30': [172, 18, 396],
  'Tecno Spark 10': [185, 19, 320],
  'iPhone 8 Plus': [170, 18, 0],
  'iPhone XR': [195, 20, 0],
  'iPhone 11': [200, 20, 0],
  'iPhone 11 Pro': [148, 15, 0],
  'iPhone 11 Pro Max': [150, 16, 0],
  'iPhone 12': [152, 16, 0],
  'iPhone 12 Pro Max': [155, 16, 0],
  'iPhone 13': [160, 17, 0],
  'iPhone 14': [166, 17, 0],
  'iPhone 14 Pro': [168, 17, 0],
  'iPhone 14 Pro Max': [170, 18, 0],
  'iPhone 15': [170, 18, 0],
};

// الباقي تقديري حسب الفئة.
List<Sensi> buildPhones() {
  final out = <Sensi>[];
  models.forEach((brand, tiers) {
    for (var t = 0; t < 3; t++) {
      for (final model in tiers[t].split(',').where((m) => m.isNotEmpty)) {
        final name = brand == 'iPhone' ? 'iPhone $model' : '$brand $model';
        final k = name.codeUnits.fold<int>(0, (a, c) => a + c) % 5 - 2;
        final button = [48, 45, 42][t] + k;
        final d = sourced[name];
        if (d != null) {
          final g = d[0];
          out.add(Sensi(brand, name, ['eco', 'mid', 'high'][t], g, g - 15, g - 30, g - 45, g - 60, d[1],
              d[2] == 0 ? 'noDpi' : '${d[2]}', button,
              real: true));
        } else {
          final g = (brand == 'iPhone' ? 162 : [190, 184, 178][t]) + k;
          out.add(Sensi(brand, name, ['eco', 'mid', 'high'][t], g, g - 15, g - 30, g - 45, g - 60,
              (g / 10).round(), brand == 'iPhone' ? 'noDpi' : 'keepDpi', button));
        }
      }
    }
  });
  return out;
}

final phones = buildPhones();

// بحث ساهل: الحروف الكبيرة والصغيرة والفراغات ما كيأثروش
String clean(String v) => v.toLowerCase().replaceAll(RegExp(r'[\s\-]'), '');

bool matches(Sensi p, String query) {
  final all = clean('${p.brand}${p.name}');
  return query.trim().split(RegExp(r'\s+')).every((w) => all.contains(clean(w)));
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Sensi Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme: ColorScheme.fromSeed(seedColor: orange, brightness: Brightness.dark),
          fontFamily: GoogleFonts.cairo().fontFamily,
        ),
        builder: (c, child) => ValueListenableBuilder<String>(
          valueListenable: lang,
          builder: (_, code, __) => Directionality(
              textDirection: code == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
        ),
        home: const Home(),
      );
}

BoxDecoration panel([Color? border]) => BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border ?? Colors.white10),
    );

// كيصغر العنصر ملي تبرك عليه
class Press extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const Press({super.key, required this.child, required this.onTap});
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: down ? 0.95 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

class Entrance extends StatelessWidget {
  final int index;
  final Widget child;
  const Entrance({super.key, required this.index, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 350 + min(index, 6) * 90),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) =>
            Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 30 * (1 - v)), child: c)),
        child: child,
      );
}

// الصورة ديال الفوق: مرسومة بالكود (هدف كيدور وشرارات)
class HeroPainter extends CustomPainter {
  final Animation<double> t;
  final bool rtl;
  HeroPainter(this.t, this.rtl) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A0A08), Color(0xFF1A0D05), bg],
          ).createShader(rect));

    final rnd = Random(7);
    for (var i = 0; i < 28; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = ((rnd.nextDouble() - t.value) % 1.0) * size.height;
      canvas.drawCircle(Offset(x, y), 1 + rnd.nextDouble() * 2.5,
          Paint()..color = (i.isEven ? orange : gold).withValues(alpha: 0.6));
    }

    final c = Offset(size.width * (rtl ? 0.2 : 0.8), size.height / 2);
    final r = size.height * 0.30;
    final pulse = 1 + 0.06 * sin(t.value * 2 * pi);
    canvas.drawCircle(
        c,
        r * 1.5 * pulse,
        Paint()
          ..shader = RadialGradient(colors: [red.withValues(alpha: 0.5), Colors.transparent])
              .createShader(Rect.fromCircle(center: c, radius: r * 1.5 * pulse)));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = orange;
    for (var i = 0; i < 4; i++) {
      final a = t.value * 2 * pi + i * pi / 2;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * pulse), a, 1.1, false, line);
      final d = Offset(cos(i * pi / 2), sin(i * pi / 2));
      canvas.drawLine(c + d * (r * 0.35), c + d * (r * 0.75), line..color = gold);
      line.color = orange;
    }
    canvas.drawCircle(c, 5, Paint()..color = red);
  }

  @override
  bool shouldRepaint(HeroPainter old) => old.rtl != rtl;
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final AnimationController loop =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  int tab = 0, ram = 1, hz = 0, style = 0;
  String query = '', brand = 'all';
  final search = TextEditingController();
  final favorites = <String>{};
  RewardedAd? rewarded;
  BannerAd? banner;
  bool bannerReady = false, busy = false;

  @override
  void initState() {
    super.initState();
    loadRewarded();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => favorites.addAll(p.getStringList('fav') ?? []));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => checkUpdate(context));
    banner = BannerAd(
      adUnitId: bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => bannerReady = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    loop.dispose();
    search.dispose();
    banner?.dispose();
    rewarded?.dispose();
    super.dispose();
  }

  void loadRewarded() {
    RewardedAd.load(
      adUnitId: rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (a) => rewarded = a,
        onAdFailedToLoad: (_) => rewarded = null,
      ),
    );
  }

  Future<void> toggleFavorite(String name) async {
    setState(() => favorites.contains(name) ? favorites.remove(name) : favorites.add(name));
    final p = await SharedPreferences.getInstance();
    await p.setStringList('fav', favorites.toList());
  }

  Future<void> detect() async {
    final (phone, model) = await detectPhone();
    if (!mounted) return;
    if (phone != null) {
      gate(phone);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('not_found')}\n$model')));
    }
  }

  void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void reveal(Sensi s) {
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => Result(s),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
              scale: Tween(begin: 0.88, end: 1.0)
                  .animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
              child: child),
        ),
      ),
    );
  }

  Future<void> gate(Sensi s) async {
    if (busy) return;
    busy = true;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: card,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.play_circle_fill, size: 60, color: orange),
            const SizedBox(height: 12),
            Text(s.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(tr('ad_text'), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FireButton(label: tr('watch'), onTap: () => Navigator.pop(c, true)),
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('later'))),
          ]),
        ),
      ),
    );
    busy = false;
    if (ok != true || !mounted) return;

    final ad = rewarded;
    rewarded = null;
    if (ad == null) {
      loadRewarded();
      reveal(s);
      return;
    }
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        loadRewarded();
        if (earned) reveal(s);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        loadRewarded();
        reveal(s);
      },
    );
    ad.show(onUserEarnedReward: (_, __) => earned = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              topBar(),
              const SizedBox(height: 14),
              header(),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: panel(),
                child: Row(children: [
                  for (final (i, key) in ['phones', 'favorites', 'tools'].indexed)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: chip(tr(key), tab == i, () => setState(() => tab = i)),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 18),
              ...switch (tab) { 0 => phoneList(), 1 => favoriteList(), _ => toolList() },
              const SizedBox(height: 24),
              Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: Text(tr('about')),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Sensi Pro', textAlign: TextAlign.center),
                      content: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.gps_fixed, size: 56, color: orange),
                        const SizedBox(height: 16),
                        Text('${tr('version')}: $versionName'),
                        Text('${tr('phones_total')}: ${phones.length}'),
                        Text('${tr('langs')}: ${languages.values.join(' • ')}', textAlign: TextAlign.center),
                      ]),
                      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('ok')))],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: bannerReady
            ? SafeArea(
                child: SizedBox(
                    height: banner!.size.height.toDouble(), child: Center(child: SizedBox(
                      width: banner!.size.width.toDouble(), child: AdWidget(ad: banner!)))))
            : null,
      );

  Widget topBar() => Row(
        textDirection: TextDirection.ltr,
        children: [
          const Text('Sensi Pro', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: orange)),
          const Spacer(),
          PopupMenuButton<String>(
            initialValue: lang.value,
            color: card,
            onSelected: (code) {
              setLanguage(code);
              setState(() {});
            },
            itemBuilder: (_) => [
              for (final l in languages.entries) PopupMenuItem(value: l.key, child: Text(l.value)),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: panel(orange.withValues(alpha: 0.5)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.language, size: 18, color: orange),
                const SizedBox(width: 8),
                Text(languages[lang.value]!),
                const Icon(Icons.arrow_drop_down),
              ]),
            ),
          ),
        ],
      );

  Widget header() => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          height: 160,
          child: CustomPaint(
            painter: HeroPainter(loop, lang.value == 'ar'),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: 0.64,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 20),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('SENSI PRO',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(tr('subtitle'), style: const TextStyle(color: gold, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );

  Widget chip(String label, bool active, VoidCallback onTap) => Press(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: active ? const LinearGradient(colors: [red, orange]) : null,
            color: active ? null : card,
            borderRadius: BorderRadius.circular(15),
            boxShadow: active ? [BoxShadow(color: red.withValues(alpha: 0.4), blurRadius: 14)] : null,
          ),
          child: FittedBox(
              fit: BoxFit.scaleDown, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
        ),
      );

  List<Widget> phoneList() {
    final brands = ['all', ...{for (final p in phones) p.brand}];
    final list = phones
        .where((p) => (query.trim().isNotEmpty || brand == 'all' || p.brand == brand) && matches(p, query))
        .toList();
    return [
      TextField(
        controller: search,
        onChanged: (v) => setState(() => query = v),
        decoration: InputDecoration(
          hintText: tr('hint'),
          prefixIcon: const Icon(Icons.search, color: orange),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    search.clear();
                    setState(() => query = '');
                  },
                ),
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 14),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final b in brands)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: chip(b == 'all' ? tr('all') : b, brand == b, () => setState(() => brand = b)),
            ),
        ]),
      ),
      const SizedBox(height: 18),
      Text('${tr('count')}: ${list.length}', style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.all(30),
          child: Text(tr('empty'), textAlign: TextAlign.center),
        ),
      for (var i = 0; i < list.length; i++) phoneCard(list[i], i),
    ];
  }

  Widget phoneCard(Sensi p, int i) => Entrance(
        key: ValueKey(p.name),
        index: i,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Press(
            onTap: () => gate(p),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: panel(),
              child: Row(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(gradient: fire, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.phone_android, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(tr(p.ram), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ]),
                ),
                IconButton(
                  icon: Icon(favorites.contains(p.name) ? Icons.star : Icons.star_border, color: gold),
                  onPressed: () => toggleFavorite(p.name),
                ),
                const Icon(Icons.lock_outline, color: orange),
              ]),
            ),
          ),
        ),
      );

  List<Widget> favoriteList() {
    final list = phones.where((p) => favorites.contains(p.name)).toList();
    return [
      if (list.isEmpty)
        Padding(padding: const EdgeInsets.all(30), child: Text(tr('fav_empty'), textAlign: TextAlign.center)),
      for (var i = 0; i < list.length; i++) phoneCard(list[i], i),
    ];
  }

  List<Widget> toolList() {
    Widget tool(int i, IconData icon, String key, VoidCallback onTap) => Entrance(
          index: i,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Press(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: panel(orange.withValues(alpha: 0.3)),
                child: Row(children: [
                  Icon(icon, color: orange, size: 30),
                  const SizedBox(width: 16),
                  Expanded(child: Text(tr(key), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  const Icon(Icons.chevron_right),
                ]),
              ),
            ),
          ),
        );
    return [
      tool(0, Icons.phonelink_setup, 'detect', detect),
      tool(1, Icons.menu_book, 'guide', () => open(const Guide())),
      tool(2, Icons.text_fields, 'names', () => open(const NameMaker())),
      if (contactEmail.isNotEmpty)
        tool(3, Icons.add_circle_outline, 'request',
            () => openLink(Uri.parse('mailto:$contactEmail?subject=Sensi%20Pro%20-%20new%20phone'))),
      const SizedBox(height: 8),
      custom(),
    ];
  }

  Widget custom() {
    const rams = ['2-3 GB', '4 GB', '6 GB', '8+ GB'];
    const hzs = ['60 Hz', '90 Hz', '120+ Hz'];
    final styles = [tr('onetap'), tr('spray'), tr('balanced')];
    Widget group(String title, List<String> items, int selected, ValueChanged<int> pick) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < items.length; i++)
                SizedBox(width: 130, child: chip(items[i], selected == i, () => setState(() => pick(i)))),
            ]),
          ]),
        );
    return Entrance(
      index: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: panel(orange.withValues(alpha: 0.3)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(tr('custom'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: gold)),
          ),
          group('RAM', rams, ram, (i) => ram = i),
          group(tr('refresh'), hzs, hz, (i) => hz = i),
          group(tr('style'), styles, style, (i) => style = i),
          FireButton(
            label: tr('generate'),
            onTap: () {
              final g = min(200, 192 + [6, 0, -3, -6][ram] + [0, -2, -5][hz] + [4, -4, 0][style]);
              final size = 46 + [3, 0, -1, -3][ram] + [0, 0, -1][hz] + [-2, 2, 0][style];
              gate(Sensi('custom', '${rams[ram]} • ${hzs[hz]}', rams[ram], g, g - 7, g - 14, g - 22,
                  g - 60, (g / 10).round(), 'keepDpi', size));
            },
          ),
        ]),
      ),
    );
  }
}

// زر ناري كينبض
class FireButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const FireButton({super.key, required this.label, required this.onTap});
  @override
  State<FireButton> createState() => _FireButtonState();
}

class _FireButtonState extends State<FireButton> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Press(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: fire,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: orange.withValues(alpha: 0.3 + c.value * 0.4), blurRadius: 10 + c.value * 18)],
            ),
            child: Text(widget.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ),
      );
}

class Result extends StatelessWidget {
  final Sensi s;
  const Result(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    final bars = <(String, int, Color)>[
      (tr('general'), s.general, red),
      (tr('reddot'), s.redDot, orange),
      (tr('x2'), s.x2, gold),
      (tr('x4'), s.x4, const Color(0xFFFF5C7A)),
      (tr('sniper'), s.sniper, const Color(0xFFB45CFF)),
      (tr('look'), s.look, const Color(0xFF2EC5FF)),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.name), backgroundColor: bg),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (var i = 0; i < bars.length; i++)
          Entrance(
            index: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: panel(),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: bars[i].$2.toDouble()),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => Column(children: [
                  Row(children: [
                    Expanded(child: Text(bars[i].$1)),
                    Text('${v.round()}',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: bars[i].$3)),
                  ]),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: v / 200,
                    minHeight: 9,
                    color: bars[i].$3,
                    backgroundColor: Colors.white10,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: box(
              'DPI',
              Text(tr(s.dpi),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: int.tryParse(s.dpi) != null ? 32 : 15,
                      fontWeight: FontWeight.w900, color: gold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: box(
              tr('button'),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: s.button + 14.0,
                  height: s.button + 14.0,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: red, width: 3),
                    boxShadow: [BoxShadow(color: red.withValues(alpha: 0.6), blurRadius: 18)],
                    color: card,
                  ),
                  child: Text('${s.button}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        if (int.tryParse(s.dpi) != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(tr('dpi_note'),
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.share),
          label: Text(tr('share')),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16), foregroundColor: Colors.greenAccent),
          onPressed: () {
            final text = '${s.name}\n${bars.map((b) => '${b.$1}: ${b.$2}').join('\n')}\n'
                'DPI: ${tr(s.dpi)}\nSensi Pro';
            openLink(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'));
          },
        ),
        const SizedBox(height: 12),
        FireButton(
          label: tr('copy'),
          onTap: () {
            final text = '${s.name}\n${bars.map((b) => '${b.$1}: ${b.$2}').join('\n')}\n'
                'DPI: ${tr(s.dpi)}\nFire button: ${s.button}%';
            Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
          },
        ),
        const SizedBox(height: 14),
        Text(tr('note'),
            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }

  Widget box(String title, Widget child) => Container(
        height: 150,
        decoration: panel(),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(title, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 10),
          SizedBox(height: 70, child: Center(child: child)),
        ]),
      );
}

// ===== الأدوات =====
const appVersion = 1;
const versionName = '1.0.0';
// حط الإيميل ديالك هنا باش يبان زر "اطلب إضافة هاتفك" (غادي يكون ظاهر للناس)
const contactEmail = '';
const updateUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/version.json';

Future<void> openLink(Uri uri) async {
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<void> checkUpdate(BuildContext context) async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final request = await client.getUrl(Uri.parse(updateUrl));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    client.close();
    final data = jsonDecode(body) as Map<String, dynamic>;
    if ((data['version'] as int) <= appVersion || !context.mounted) return;
    final link = (data['url'] ?? '') as String;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('update')),
        content: Text((data[lang.value] ?? tr('update')) as String),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('later'))),
          if (link.isNotEmpty) FilledButton(onPressed: () => openLink(Uri.parse(link)), child: Text(tr('update'))),
        ],
      ),
    );
  } catch (_) {}
}

Future<String> prop(String name) async {
  try {
    final r = await Process.run('getprop', [name]);
    return r.stdout.toString().trim();
  } catch (_) {
    return '';
  }
}

String squash(String v) => clean(v).replaceAll('5g', '').replaceAll('4g', '');

// كيحاول يعرف التيليفون. ما كيعرفش كاع الموديلات.
Future<(Sensi?, String)> detectPhone() async {
  final brand = await prop('ro.product.brand');
  final model = await prop('ro.product.model');
  final names = [
    await prop('ro.product.marketname'),
    await prop('ro.config.marketing_name'),
    await prop('ro.vendor.oppo.market.name'),
    model,
  ].where((n) => n.isNotEmpty).toList();

  // موديلات Samsung A بحال SM-A145F
  final m = RegExp(r'^SM-A(\d\d)(\d)').firstMatch(model);
  if (m != null) {
    final s = ['037', '047', '057', '217'].contains('${m[1]}${m[2]}') ? 's' : '';
    names.insert(0, 'A${m[1]}$s');
  }

  for (final n in names) {
    for (final p in phones) {
      final full = squash(p.name);
      final short = squash(p.name.substring(p.brand.length));
      final x = squash(n);
      if (x == full || x == short || squash('$brand $n') == full) return (p, n);
    }
  }
  return (null, '$brand $model'.trim());
}

class NameMaker extends StatefulWidget {
  const NameMaker({super.key});
  @override
  State<NameMaker> createState() => _NameMakerState();
}

class _NameMakerState extends State<NameMaker> {
  String name = 'Player';

  String shift(String v, int upper, int lower) => String.fromCharCodes(v.runes.map((c) {
        if (c >= 65 && c <= 90) return upper + c - 65;
        if (c >= 97 && c <= 122) return lower + c - 97;
        return c;
      }));

  @override
  Widget build(BuildContext context) {
    final bold = shift(name, 0x1D5D4, 0x1D5EE);
    final styles = [
      shift(name, 0x1D400, 0x1D41A),
      shift(name, 0x1D4D0, 0x1D4EA),
      shift(name, 0x1D56C, 0x1D586),
      bold,
      shift(name, 0x1D670, 0x1D68A),
      shift(name, 0xFF21, 0xFF41),
      shift(name, 0x24B6, 0x24D0),
      '꧁$bold꧂',
      '★彡$name彡★',
      '『$name』',
      '亗 $bold 亗',
      '× $bold ツ',
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('names')), backgroundColor: bg),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          maxLength: 12,
          onChanged: (v) => setState(() => name = v.isEmpty ? 'Player' : v),
          decoration: InputDecoration(
            hintText: tr('name_hint'),
            filled: true,
            fillColor: card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
          ),
        ),
        Text(tr('name_note'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 14),
        for (final s in styles)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Press(
              onTap: () {
                Clipboard.setData(ClipboardData(text: s));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: panel(),
                child: Row(children: [
                  Expanded(child: Text(s, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 20))),
                  const Icon(Icons.copy, color: orange),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class Guide extends StatelessWidget {
  const Guide({super.key});

  // رسم توضيحي لشاشة الإعدادات
  Widget screen(List<(IconData, String, bool)> rows) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24, width: 3)),
        child: Column(children: [
          for (final r in rows)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(10),
              decoration: panel(r.$3 ? orange : null),
              child: Row(children: [
                Icon(r.$1, size: 20, color: r.$3 ? orange : Colors.white54),
                const SizedBox(width: 10),
                Expanded(child: Text(r.$2, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13))),
                if (r.$3) const Icon(Icons.touch_app, color: gold),
              ]),
            ),
        ]),
      );

  Widget step(int n, String text, Widget picture) => Entrance(
        index: n,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: panel(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              CircleAvatar(radius: 15, backgroundColor: orange, child: Text('$n')),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ]),
            picture,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('guide')), backgroundColor: bg),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          step(1, tr('g1'), screen([(Icons.person, 'Free Fire', false), (Icons.settings, 'Settings', true)])),
          step(
              2,
              tr('g2'),
              screen([
                (Icons.gamepad, 'Controls', false),
                (Icons.tune, 'Sensitivity', true),
                (Icons.linear_scale, 'General  ━━━●━', false),
              ])),
          step(3, tr('g3'), screen([(Icons.info, 'About phone', false), (Icons.build, 'Build number  × 7', true)])),
          step(4, tr('g4'),
              screen([(Icons.code, 'Developer options', false), (Icons.straighten, 'Smallest width', true)])),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: panel(red),
            child: Row(children: [
              const Icon(Icons.warning_amber, color: gold),
              const SizedBox(width: 12),
              Expanded(child: Text(tr('g_warn'))),
            ]),
          ),
        ]),
      );
}
