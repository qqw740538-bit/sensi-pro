import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

// قيم مقترحة كنقطة بداية، ماشي رسمية.
const phones = <Sensi>[
  Sensi('Samsung', 'Galaxy A12 / A13', '4GB', 196, 188, 182, 175, 110, 165, '540', 48),
  Sensi('Samsung', 'Galaxy A24 / A25', '6GB', 192, 185, 178, 170, 115, 160, '580', 45),
  Sensi('Samsung', 'Galaxy A34 / A54', '8GB', 189, 180, 174, 166, 120, 155, '600', 44),
  Sensi('Samsung', 'Galaxy S21 / S22 / S23', '8GB+', 182, 175, 168, 160, 125, 150, '620', 42),
  Sensi('Xiaomi', 'Redmi 9A / 9C / 10C', '3GB', 200, 194, 188, 180, 105, 170, '520', 50),
  Sensi('Xiaomi', 'Redmi Note 11 / 12', '6GB', 195, 186, 180, 172, 115, 160, '590', 46),
  Sensi('Xiaomi', 'Redmi Note 13 Pro', '8GB', 190, 182, 175, 168, 120, 155, '610', 44),
  Sensi('Xiaomi', 'Poco X3 Pro / X6 Pro', '8GB', 186, 178, 170, 164, 125, 150, '640', 43),
  Sensi('iPhone', 'iPhone 8 Plus / X / XR', '3GB', 190, 184, 176, 168, 115, 160, '—', 47),
  Sensi('iPhone', 'iPhone 11 / 12 / 13', '4GB', 185, 178, 172, 165, 120, 155, '—', 45),
  Sensi('iPhone', 'iPhone 14 / 15 Pro Max', '6GB+', 180, 172, 166, 158, 120, 150, '—', 42),
  Sensi('Oppo', 'Oppo A54 / A57 / A78', '6GB', 196, 188, 182, 174, 112, 162, '560', 47),
  Sensi('Oppo', 'Reno 8 / 10 / 11', '8GB', 191, 183, 176, 168, 118, 158, '600', 45),
  Sensi('Realme', 'Realme C53 / C55 / C67', '6GB', 197, 189, 183, 175, 110, 165, '575', 48),
  Sensi('Realme', 'Realme 11 Pro / GT Neo', '8GB', 188, 180, 173, 165, 122, 152, '625', 43),
  Sensi('Infinix', 'Hot 30 / Hot 40 Pro', '8GB', 195, 187, 180, 172, 114, 160, '585', 46),
  Sensi('Infinix', 'GT 10 Pro / GT 20 Pro', '8GB', 187, 179, 172, 164, 120, 154, '630', 43),
  Sensi('Huawei', 'Nova 9 / Nova 11i', '8GB', 192, 184, 177, 169, 116, 158, '590', 45),
  Sensi('Huawei', 'Y9a / Y70', '6GB', 198, 190, 184, 176, 110, 165, '550', 48),
];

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
              const Text('تطبيق غير رسمي، ما تابعش ل Garena',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.white38)),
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
        .where((p) =>
            (brand == 'الكل' || p.brand == brand) &&
            '${p.brand} ${p.name}'.toLowerCase().contains(query.toLowerCase().trim()))
        .toList();
    return [
      TextFormField(
        initialValue: query,
        onChanged: (v) => setState(() => query = v),
        decoration: InputDecoration(
          hintText: 'قلب على التيليفون ديالك',
          prefixIcon: const Icon(Icons.search, color: orange),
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
                      Text('${list[i].brand}  •  RAM ${list[i].ram}',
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
