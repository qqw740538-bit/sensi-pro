import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// IDs تجريبية من Google. بدلهم بديالك غير قبل النشر.
const rewardedId = 'ca-app-pub-3940256099942544/5224354917';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const App());
}

class Phone {
  final String brand, name;
  final int tier; // 0 ضعيف، 1 متوسط، 2 قوي
  const Phone(this.brand, this.name, this.tier);
}

List<Phone> group(String brand, int tier, List<String> names) =>
    names.map((n) => Phone(brand, n, tier)).toList();

final phones = <Phone>[
  ...group('Samsung', 0, ['Galaxy A05', 'Galaxy A05s', 'Galaxy A06', 'Galaxy A14', 'Galaxy A15']),
  ...group('Samsung', 1, ['Galaxy A25', 'Galaxy A34', 'Galaxy A35', 'Galaxy A54', 'Galaxy A55']),
  ...group('Samsung', 2, ['Galaxy S22', 'Galaxy S23', 'Galaxy S24', 'Galaxy S24 Ultra']),
  ...group('Xiaomi', 0, ['Redmi 12C', 'Redmi 13C', 'Redmi A3', 'Redmi 12']),
  ...group('Xiaomi', 1, ['Redmi Note 12', 'Redmi Note 13', 'Redmi Note 13 Pro', 'Poco X6']),
  ...group('Xiaomi', 2, ['Poco F5', 'Poco F6']),
  ...group('Oppo', 0, ['A17', 'A18', 'A38']),
  ...group('Oppo', 1, ['A78', 'Reno 8', 'Reno 11']),
  ...group('Realme', 0, ['C53', 'C55', 'C67']),
  ...group('Realme', 1, ['11 Pro', '12 Pro']),
  ...group('Infinix', 0, ['Smart 8', 'Hot 30', 'Hot 40i']),
  ...group('Infinix', 1, ['Note 30', 'Note 40', 'GT 20 Pro']),
  ...group('Tecno', 0, ['Spark 10', 'Spark 20']),
  ...group('Tecno', 1, ['Camon 20', 'Pova 6']),
  ...group('iPhone', 1, ['iPhone 8 Plus', 'iPhone XR', 'iPhone 11']),
  ...group('iPhone', 2, ['iPhone 12', 'iPhone 13', 'iPhone 14', 'iPhone 15']),
];

// قيم مقترحة كنقطة بداية، ماشي رسمية. عدلها من التجربة.
Map<String, String> settingsFor(Phone p) {
  final base = [
    [195, 185, 175, 165, 90, 150],
    [185, 175, 165, 155, 80, 140],
    [175, 165, 155, 145, 70, 130],
  ][p.tier];
  // فرق صغير بين تيليفونات نفس الفئة
  final shift = p.name.codeUnits.fold(0, (a, b) => a + b) % 5 - 2;
  final labels = ['General (عام)', 'Red Dot', '2x Scope', '4x Scope', 'AWM Scope', 'Free Look'];
  return {
    for (var i = 0; i < labels.length; i++) labels[i]: '${base[i] + shift}',
    'DPI': p.brand == 'iPhone' ? 'ما كيتبدلش' : ['440', '460', '480'][p.tier],
    'حجم زر الضرب': '${[48, 45, 42][p.tier] + shift}%',
  };
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Sensi Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange, brightness: Brightness.dark),
        ),
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String query = '';
  RewardedAd? ad;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    loadAd();
  }

  void loadAd() {
    RewardedAd.load(
      adUnitId: rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (a) => ad = a,
        onAdFailedToLoad: (_) => ad = null,
      ),
    );
  }

  void open(Phone p) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => Result(p),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(a), child: child),
        ),
      ),
    );
  }

  Future<void> ask(Phone p) async {
    if (busy) return;
    busy = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(p.name),
        content: const Text('تفرج ف إعلان قصير باش تطلع الحساسية'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('شوف الإعلان')),
        ],
      ),
    );
    busy = false;
    if (ok != true || !mounted) return;

    final current = ad;
    ad = null;
    if (current == null) {
      // إلا ما تحملش الإعلان، ما نحبسوش المستعمل
      loadAd();
      open(p);
      return;
    }
    var earned = false;
    current.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        loadAd();
        if (earned && mounted) open(p);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        loadAd();
        if (mounted) open(p);
      },
    );
    current.show(onUserEarnedReward: (_, __) => earned = true);
  }

  @override
  Widget build(BuildContext context) {
    final list = phones
        .where((p) => '${p.brand} ${p.name}'.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('🔥 Sensi Pro'), centerTitle: true),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                hintText: 'قلب على التيليفون ديالك', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: ListTile(
                leading: const Icon(Icons.phone_android, color: Colors.orange),
                title: Text(list[i].name),
                subtitle: Text(list[i].brand),
                trailing: const Icon(Icons.lock_open),
                onTap: () => ask(list[i]),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('تطبيق غير رسمي، ما تابعش ل Garena', style: TextStyle(fontSize: 11)),
        ),
      ]),
    );
  }
}

class Result extends StatelessWidget {
  final Phone phone;
  const Result(this.phone, {super.key});

  @override
  Widget build(BuildContext context) {
    final items = settingsFor(phone).entries.toList();
    return Scaffold(
      appBar: AppBar(title: Text(phone.name)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        for (var i = 0; i < items.length; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 300 + i * 120),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, 40 * (1 - v)), child: child),
            ),
            child: Card(
              shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.orange), borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                title: Text(items[i].key),
                trailing: Text(items[i].value,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        const Text('هادي قيم مقترحة للبداية، جربها وعدل على حساب اللعب ديالك.', textAlign: TextAlign.center),
      ]),
    );
  }
}
