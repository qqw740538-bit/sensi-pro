import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// IDs تجريبية من Google. بدلهم بديالك غير قبل النشر.
const rewardedId = 'ca-app-pub-3940256099942544/5224354917';
const bannerId = 'ca-app-pub-3940256099942544/6300978111';

const red = Color(0xFFFF3B30);
const orange = Color(0xFFFF7A00);
const gold = Color(0xFFFFC400);
const bg = Color(0xFF09090B);
const card = Color(0xFF15151C);
const fire = LinearGradient(colors: [red, orange, gold]);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const App());
}

class Sensi {
  final String brand, name, ram, dpi;
  final int general, redDot, x2, x4, sniper, look, button;
  const Sensi(this.brand, this.name, this.ram, this.general, this.redDot, this.x2, this.x4,
      this.sniper, this.look, this.dpi, this.button);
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
  'iPhone': ['', '7 Plus,8,8 Plus,X,XR,XS,XS Max,SE 2020,11', '11 Pro,11 Pro Max,12,12 Pro Max,13,13 Pro Max,14,14 Pro Max,15,15 Pro Max,16,16 Pro Max'],
};

// قيم مقترحة كنقطة بداية حسب الفئة، ماشي رسمية.
List<Sensi> buildPhones() {
  final out = <Sensi>[];
  models.forEach((brand, tiers) {
    for (var t = 0; t < 3; t++) {
      for (final model in tiers[t].split(',').where((m) => m.isNotEmpty)) {
        final name = brand == 'iPhone' ? 'iPhone $model' : '$brand $model';
        final k = name.codeUnits.fold<int>(0, (a, c) => a + c) % 5 - 2;
        out.add(Sensi(
            brand,
            name,
            ['اقتصادي', 'متوسط', 'قوي'][t],
            [196, 190, 183][t] + k,
            [188, 182, 175][t] + k,
            [182, 175, 169][t] + k,
            [174, 167, 161][t] + k,
            [110, 118, 124][t] + k,
            [165, 157, 151][t] + k,
            brand == 'iPhone' ? '—' : '${[540, 590, 630][t] + k * 5}',
            [48, 45, 42][t] + k));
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
          textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
          fontFamily: GoogleFonts.cairo().fontFamily,
        ),
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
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
  HeroPainter(this.t) : super(repaint: t);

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

    final c = Offset(size.width * 0.22, size.height / 2);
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
  bool shouldRepaint(HeroPainter old) => false;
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
  String query = '', brand = 'الكل';
  final search = TextEditingController();
  RewardedAd? rewarded;
  BannerAd? banner;
  bool bannerReady = false, busy = false;

  @override
  void initState() {
    super.initState();
    loadRewarded();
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
            const Text('تفرج ف إعلان قصير باش تطلع الحساسية'),
            const SizedBox(height: 20),
            FireButton(label: 'شوف الإعلان', onTap: () => Navigator.pop(c, true)),
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا، من بعد')),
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
              header(),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: panel(),
                child: Row(children: [
                  Expanded(child: chip('قائمة الهواتف', tab == 0, () => setState(() => tab = 0))),
                  const SizedBox(width: 6),
                  Expanded(child: chip('مولد مخصص', tab == 1, () => setState(() => tab = 1))),
                ]),
              ),
              const SizedBox(height: 18),
              ...(tab == 0 ? phoneList() : [custom()]),
              const SizedBox(height: 24),
              Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('حول التطبيق'),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Sensi Pro'),
                      content: const Text(
                          'تطبيق غير رسمي، ما تابعش ل Garena. القيم مقترحة للبداية وتقدر تعدلها.'),
                      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('واخا'))],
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

  Widget header() => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          height: 160,
          child: CustomPaint(
            painter: HeroPainter(loop),
            child: const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 22),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('SENSI PRO',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  SizedBox(height: 4),
                  Text('الحساسية و DPI ديال تيليفونك', style: TextStyle(color: gold, fontSize: 13)),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget chip(String label, bool active, VoidCallback onTap) => Press(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: active ? const LinearGradient(colors: [red, orange]) : null,
            color: active ? null : card,
            borderRadius: BorderRadius.circular(15),
            boxShadow: active ? [BoxShadow(color: red.withValues(alpha: 0.4), blurRadius: 14)] : null,
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );

  List<Widget> phoneList() {
    final brands = ['الكل', ...{for (final p in phones) p.brand}];
    final list = phones
        .where((p) => (query.trim().isNotEmpty || brand == 'الكل' || p.brand == brand) && matches(p, query))
        .toList();
    return [
      TextField(
        controller: search,
        onChanged: (v) => setState(() => query = v),
        decoration: InputDecoration(
          hintText: 'كتب مثلا: a12 ولا note 11',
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
              padding: const EdgeInsets.only(left: 8),
              child: chip(b, brand == b, () => setState(() => brand = b)),
            ),
        ]),
      ),
      const SizedBox(height: 18),
      Text('${list.length} تيليفون', style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.all(30),
          child: Text('ما لقيناش هاد التيليفون. جرب "مولد مخصص".', textAlign: TextAlign.center),
        ),
      for (var i = 0; i < list.length; i++)
        Entrance(
          key: ValueKey(list[i].name),
          index: i,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Press(
              onTap: () => gate(list[i]),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: panel(),
                child: Row(children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(gradient: fire, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.phone_android, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(list[i].name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('${list[i].brand}  •  ${list[i].ram}',
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ]),
                  ),
                  const Icon(Icons.lock_outline, color: orange),
                ]),
              ),
            ),
          ),
        ),
    ];
  }

  Widget custom() {
    const rams = ['2-3 GB', '4 GB', '6 GB', '8+ GB'];
    const hzs = ['60 Hz', '90 Hz', '120+ Hz'];
    const styles = ['ون تاب', 'رش SMG', 'متوازن'];
    Widget group(String title, List<String> items, int selected, ValueChanged<int> pick) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < items.length; i++)
                IntrinsicWidth(child: chip(items[i], selected == i, () => setState(() => pick(i)))),
            ]),
          ]),
        );
    return Entrance(
      index: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: panel(orange.withValues(alpha: 0.3)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          group('RAM', rams, ram, (i) => ram = i),
          group('سرعة الشاشة', hzs, hz, (i) => hz = i),
          group('أسلوب اللعب', styles, style, (i) => style = i),
          FireButton(
            label: 'ولد الحساسية',
            onTap: () {
              final g = min(200, 192 + [6, 0, -3, -6][ram] + [0, -2, -5][hz] + [4, -4, 0][style]);
              final dpi = 580 + [-40, 0, 20, 45][ram] + [0, 15, 30][hz];
              final size = 46 + [3, 0, -1, -3][ram] + [0, 0, -1][hz] + [-2, 2, 0][style];
              gate(Sensi('مخصص', '${rams[ram]} • ${hzs[hz]}', rams[ram], g, g - 7, g - 14, g - 22,
                  118, 160, '$dpi', size));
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
      ('عام (General)', s.general, red),
      ('نقطة حمراء (Red Dot)', s.redDot, orange),
      ('2X Scope', s.x2, gold),
      ('4X Scope', s.x4, const Color(0xFFFF5C7A)),
      ('القناصة (Sniper)', s.sniper, const Color(0xFFB45CFF)),
      ('نظرة حرة (Free Look)', s.look, const Color(0xFF2EC5FF)),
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
              Text(s.dpi, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: gold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: box(
              'حجم زر الضرب',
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
        FireButton(
          label: 'نسخ الإعدادات',
          onTap: () {
            final text = '${s.name}\n${bars.map((b) => '${b.$1}: ${b.$2}').join('\n')}\n'
                'DPI: ${s.dpi}\nFire button: ${s.button}%';
            Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تنسخات ✅')));
          },
        ),
        const SizedBox(height: 14),
        const Text('قيم مقترحة للبداية، عدلها على حساب اللعب ديالك.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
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
