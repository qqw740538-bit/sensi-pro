import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// IDs تجريبية من Google. بدلهم بديالك غير قبل النشر.
const rewardedId = 'ca-app-pub-3940256099942544/5224354917';
const bannerId = 'ca-app-pub-3940256099942544/6300978111';
const interstitialId = 'ca-app-pub-3940256099942544/1033173712';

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
  'tip': ['نصيحة اليوم', 'Tip of the day', 'Astuce du jour'],
  'random': ['اسم عشوائي 🎲', 'Random name 🎲', 'Pseudo au hasard 🎲'],
  'styles': ['عدد الزخارف', 'Styles', 'Styles'],
  'fav_empty_names': ['لا توجد زخارف محفوظة بعد.', 'No saved names yet.', 'Aucun pseudo enregistré.'],
  'image': ['مشاركة كصورة', 'Share as image', 'Partager en image'],
  'report': ['الحساسية لم تناسبني', 'This sensitivity does not suit me', 'Cette sensibilité ne me convient pas'],
  'report_hint': ['تم نسخ التفاصيل، الصقها في الاستمارة واكتب المشكلة', 'Details copied: paste them in the form and describe the problem', 'Détails copiés : collez-les dans le formulaire et décrivez le problème'],
  'new_version': ['نسخة جديدة متوفرة', 'New version available', 'Nouvelle version disponible'],
  'update_now': ['حدّث الآن', 'Update now', 'Mettre à jour'],
  'estimate': ['حساسية تقريبية حسب هاتفي', 'Estimate for my phone', 'Estimation pour mon téléphone'],
  'choose': ['اختر هاتفك من القائمة', 'Choose my phone', 'Choisir mon téléphone'],
  'share_app': ['شارك التطبيق مع أصدقائك', 'Share the app with friends', 'Partager l\'application'],
  'share_msg': ['جرّب تطبيق Sensi Pro لضبط حساسية فري فاير', 'Try Sensi Pro for Free Fire sensitivity settings', 'Essayez Sensi Pro pour la sensibilité Free Fire'],
  'adj_title': ['كيف تجد الحساسية؟', 'How does it feel?', 'Comment la trouvez-vous ?'],
  'too_fast': ['سريعة جدًا', 'Too fast', 'Trop rapide'],
  'too_heavy': ['ثقيلة', 'Too heavy', 'Trop lourde'],
  'reset': ['القيم الأصلية', 'Reset', 'Réinitialiser'],
  'adj_state': ['التعديل الحالي', 'Current change', 'Ajustement'],
  'gfx': ['إعدادات الرسومات المقترحة', 'Suggested graphics', 'Graphismes suggérés'],
  'gfx_q': ['الرسومات (Graphics)', 'Graphics', 'Graphismes'],
  'gfx_fps': ['الإطارات العالية (High FPS)', 'High FPS', 'FPS élevés'],
  'gfx_shadow': ['الظلال (Shadows)', 'Shadows', 'Ombres'],
  'gfx_off': ['إيقاف', 'Off', 'Désactivées'],
  'gfx_opt': ['اختياري', 'Optional', 'Facultatif'],
  'gfx_note': ['إذا لاحظت تقطيعًا أو سخونة، اخفض الرسومات.', 'If you notice lag or heat, lower the graphics.', 'En cas de lag ou de chauffe, baissez les graphismes.'],
  'no_form': ['الطلب غير متاح حاليًا، تأكد من الإنترنت', 'Requests are unavailable right now, check your connection', 'Demande indisponible, vérifiez votre connexion'],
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
  'system': ['نوع الهاتف', 'Phone type', 'Type de téléphone'],
  'size': ['حجم الشاشة', 'Screen size', 'Taille de l\'écran'],
  'small': ['صغيرة', 'Small', 'Petit'],
  'medium': ['متوسطة', 'Medium', 'Moyen'],
  'large': ['كبيرة', 'Large', 'Grand'],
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
  phones = buildPhones(prefs.getString('extra') ?? '');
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

// كل تيليفون: الموديل:القوة(1-5) والشاشة (a=60Hz, b=90Hz, c=120Hz أو كتر)
const catalog = <String, String>{
  'Samsung': 'A05:1a,A05s:2b,A06:1a,A07:2b,A14:2b,A15:2b,A16:2b,A17:3b,A24:2b,A25:3c,A26:3c,A34:3c,A35:3c,A36:3c,A37:3c,A54:4c,A55:4c,A56:4c,A57:4c,M15:2b,M16:3b,M35:3c,S23:5c,S23 Ultra:5c,S24:5c,S24 FE:4c,S24 Ultra:5c,S25:5c,S25 Plus:5c,S25 FE:5c,S25 Ultra:5c,S26:5c,S26 Plus:5c,S26 Ultra:5c,F15:2b,F16:3b,F55:3c,M06:1b,M34:3c,M36:3c,M55:4c,M56:4c,S23 FE:4c,S23 Plus:5c,S24 Plus:5c,S25 Edge:5c,Z Flip5:5c,Z Flip6:5c,Z Flip7:5c,Z Fold5:5c,Z Fold6:5c,Z Fold7:5c',
  'iPhone': '11:3a,12:4a,12 Pro:4a,12 Pro Max:4a,13:4a,13 Pro:5c,13 Pro Max:5c,14:4a,14 Plus:4a,14 Pro:5c,14 Pro Max:5c,15:4a,15 Plus:4a,15 Pro:5c,15 Pro Max:5c,16e:5a,16:5a,16 Plus:5a,16 Pro:5c,16 Pro Max:5c,17e:5a,17:5c,Air:5c,17 Pro:5c,17 Pro Max:5c',
  'Xiaomi': 'Redmi A3:1b,Redmi A4:1c,Redmi A5:1c,Redmi 13C:2b,Redmi 13:2b,Redmi 14C:2c,Redmi 15C:2c,Redmi 15:3c,Redmi Note 13:3c,Redmi Note 13 Pro:3c,Redmi Note 13 Pro Plus:4c,Redmi Note 14:3c,Redmi Note 14 Pro:3c,Redmi Note 14 Pro Plus:4c,Redmi Note 15:3c,Redmi Note 15 Pro:4c,Redmi Note 15 Pro Plus:4c,Poco C65:2b,Poco C75:2c,Poco C85:2c,Poco M6:2b,Poco M6 Pro:3c,Poco M7 Pro:3c,Poco X6:4c,Poco X6 Pro:4c,Poco X7:4c,Poco X7 Pro:5c,Poco F6:5c,Poco F6 Pro:5c,Poco F7:5c,Poco F7 Pro:5c,14T:4c,14T Pro:5c,15:5c,15T:4c,15T Pro:5c,Redmi 12:2b,Redmi 12C:1a,Redmi 14R:2c,Redmi Note 12:3c,Redmi Note 12 Pro:3c,Poco C71:1c,Poco M6 Plus:2c,Poco M7:2c,Poco X6 Neo:3c,13T:4c,13T Pro:5c,14:5c,14 Ultra:5c,15 Ultra:5c',
  'Infinix': 'Smart 8:1b,Smart 9:1c,Smart 10:1c,Hot 40i:2b,Hot 40:2b,Hot 40 Pro:3c,Hot 50i:2c,Hot 50:3c,Hot 50 Pro:3c,Hot 50 Pro Plus:3c,Hot 60i:2c,Hot 60 Pro:3c,Hot 60 Pro Plus:3c,Note 40:3c,Note 40 Pro:3c,Note 50:3c,Note 50 Pro:3c,GT 20 Pro:4c,GT 30 Pro:4c,Zero 40:4c,Smart 8 Plus:1b,Smart 8 Pro:1b,Hot 50 5G:2c,Hot 60:2c,Hot 60 5G:3c,Note 40 Pro Plus:3c,Note 50x:3c,Note 50 Pro Plus:4c,GT 10 Pro:4c,Zero 30:3c,Zero Flip:4c',
  'Tecno': 'Spark Go 1:1c,Spark Go 2:1c,Spark 20:2b,Spark 20C:1b,Spark 20 Pro:3c,Spark 30:2b,Spark 30C:2c,Spark 30 Pro:3c,Spark 40:2c,Spark 40 Pro:3c,Camon 30:3c,Camon 30 Pro:4c,Camon 40:3c,Camon 40 Pro:3c,Pova 6:3c,Pova 6 Pro:3c,Pova 7:3c,Pova 7 Pro:4c,Pop 8:1b,Pop 9:1c,Spark 20 Pro Plus:3c,Spark 30 5G:2c,Camon 30 Premier:4c,Camon 40 Premier:4c,Pova 6 Neo:2c,Pova 7 Ultra:4c,Phantom V Flip2:4c',
  'itel': 'A50:1a,A70:1a,A80:1c,A90:1c,P55:1b,P65:2c,S24:2b,S25:3c,S25 Ultra:3c,City 100:2c,Power 70:2c,RS4:3c,A60s:1a,A100:1c,P40:1a,P55 Plus:2b,P55 5G:2b,S23:2b,S23 Plus:2a,City 200:2c',
  'Oppo': 'A3x:2c,A3:2c,A5:2c,A5 Pro:3c,A60:2b,A80:3c,A6 Pro:3c,Reno 11:3c,Reno 12:3c,Reno 12 Pro:3c,Reno 13:4c,Reno 13 Pro:4c,Reno 14:4c,Reno 14 Pro:4c,Find X8:5c,Find X9:5c,A38:2b,A40:2b,A58:2b,A78:2b,A79:2b,Reno 11 F:3c,Reno 12 F:3c,Reno 13 F:3c,Reno 14 F:3c,Find X8 Pro:5c,Find N5:5c',
  'Realme': 'Note 50:1b,Note 60:1b,C61:1b,C63:2b,C65:2b,C71:1c,C75:2b,C85:2c,12:3c,12 Pro Plus:4c,13:3c,13 Pro:4c,14:4c,14 Pro:3c,15:4c,15 Pro:4c,GT 6:5c,GT 7:5c,GT 7 Pro:5c,C53:2b,C55:2b,C67:2b,11:3b,11 Pro:3c,11 Pro Plus:4c,12 Plus:3c,13 Plus:4c,14x:2c,P3:3c,P3 Pro:4c,GT 6T:5c,Note 70:1b',
  'Honor': 'X5b:1b,X6b:2b,X6c:2c,X7b:2b,X7c:2c,X8b:3b,X8c:3c,X9b:3c,X9c:3c,200:4c,200 Pro:5c,400:4c,400 Pro:5c,Magic7 Pro:5c,X5c:1c,X6a:1b,90 Lite:3b,200 Lite:3b,400 Lite:3c,Magic6 Pro:5c,Magic V3:5c',
  'Vivo': 'Y19s:2b,Y28:2b,Y29:2c,Y39:3c,V40:4c,V50:4c,V60:4c,iQOO Z9:4c,iQOO Neo 10:5c,Y04:1b,Y18:1b,Y19:1b,V30:4c,V40 Lite:3c,V50 Lite:3c,X100:5c,X200:5c,X200 Pro:5c',
  'OnePlus': 'Nord CE4:4c,Nord 4:4c,12:5c,13:5c,13R:5c,11:5c,Nord CE3:3c,Nord CE5:4c,Nord 5:5c,Open:5c,13s:5c',
  'Google': 'Pixel 7a:4b,Pixel 8:4c,Pixel 8a:4c,Pixel 9:5c,Pixel 9a:4c,Pixel 10:5c,Pixel 7:4b,Pixel 7 Pro:4c,Pixel 8 Pro:5c,Pixel 9 Pro:5c,Pixel 9 Pro XL:5c,Pixel 10 Pro:5c,Pixel 10 Pro XL:5c',
  'Huawei': 'Nova 12i:2b,Nova 13:3c,Pura 70:4c',
  'Motorola': 'Moto G05:1b,Moto G15:2b,Moto G35:2c,Moto G55:3c,Moto G85:3c,Edge 50:4c,Edge 50 Pro:4c,Edge 60:4c,Edge 60 Pro:5c,Razr 50:4c',
  'Nothing': 'Phone 2a:4c,Phone 3a:4c,Phone 3a Pro:4c,CMF Phone 1:3c',
};

// تيليفونات قدام مازال الناس كيلعبو بيهم
const classics = <String, String>{
  'Samsung': 'A01:1a,A02:1a,A02s:1a,A03:1a,A03s:1a,A03 Core:1a,A04:1a,A04s:1b,A10:1a,A10s:1a,A11:1a,A12:1a,A13:2a,A20:1a,A20s:1a,A21s:2a,A22:2b,A23:2b,A30:2a,A30s:2a,A31:2a,A32:2b,A33:3b,A50:2a,A50s:2a,A51:3a,A52:3b,A52s:3c,A53:3c,A70:3a,A71:3a,A72:3b,A73:3c,M11:1a,M12:1b,M13:2a,M14:2b,M21:2a,M31:2a,M32:2b,M33:3c,M51:3a,M52:3c,M53:3c,J5 Prime:1a,J6:1a,J7 Prime:1a,J7 Pro:1a,S9:3a,S10:3a,S10 Plus:3a,S20:4c,S20 FE:4c,S21:5c,S21 FE:4c,S21 Ultra:5c,S22:5c,S22 Ultra:5c,Note 9:3a,Note 10:4a,Note 20:4a,Note 20 Ultra:5c',
  'iPhone': '6s:1a,6s Plus:1a,7:2a,7 Plus:2a,8:2a,8 Plus:2a,SE 2020:3a,SE 2022:3a,X:3a,XR:3a,XS:3a,XS Max:3a,11 Pro:4a,11 Pro Max:4a,12 mini:4a,13 mini:4a',
  'Xiaomi': 'Redmi 9:2a,Redmi 9A:1a,Redmi 9C:1a,Redmi 9T:2a,Redmi 10:2b,Redmi 10A:1a,Redmi 10C:2a,Redmi A1:1a,Redmi A2:1a,Redmi Note 8:2a,Redmi Note 8 Pro:3a,Redmi Note 9:2a,Redmi Note 9S:2a,Redmi Note 9 Pro:3a,Redmi Note 10:3a,Redmi Note 10S:3a,Redmi Note 10 Pro:3c,Redmi Note 11:3b,Redmi Note 11S:3b,Redmi Note 11 Pro:3c,Poco M3:2a,Poco M4 Pro:3b,Poco X3:3c,Poco X3 Pro:4c,Poco X4 Pro:3c,Poco X5:3c,Poco X5 Pro:4c,Poco F3:4c,Poco F4:4c,Poco F5:5c,11T:4c,12:5c,12T:5c,13:5c',
  'Oppo': 'A5s:1a,A12:1a,A15:1a,A16:1a,A17:1a,A31:1a,A53:2b,A54:2a,A57:1a,A74:2a,A76:2b,A77:2a,A96:2b,A98:3c,F11 Pro:2a,Reno 5:3b,Reno 6:3b,Reno 7:3b,Reno 8:3b,Reno 10:3c',
  'Realme': 'C11:1a,C15:1a,C21:1a,C21Y:1a,C25:2a,C25s:2a,C30:1a,C31:1a,C33:1a,C35:2a,C51:2b,6:3b,7:3b,8:3a,9i:2b,9 Pro:3c,10:3b',
  'Vivo': 'Y11:1a,Y12s:1a,Y15s:1a,Y16:1a,Y17s:1b,Y20:1a,Y21:1a,Y22:1a,Y33s:2a,Y36:2b,V21:3b,V23:3c,V25:3c,V27:4c,V29:4c',
  'Infinix': 'Smart 5:1a,Smart 6:1a,Smart 7:1a,Hot 9:1a,Hot 10:2a,Hot 10 Play:1a,Hot 11:2a,Hot 11S:2b,Hot 12:2b,Hot 20:2b,Hot 30:2b,Note 10:2a,Note 11:2a,Note 12:3a,Note 30:3c',
  'Tecno': 'Spark 7:1a,Spark 8:1a,Spark 10:2b,Camon 18:2b,Camon 19:2a,Camon 20:3a,Pova 2:2a,Pova 4:2b,Pova 5:3c',
  'Huawei': 'Y9 Prime 2019:2a,P30 Lite:2a,P30:3a,Nova 5T:3a',
};

// التيليفون الضعيف كياخد General طالع، والقوي ناقص. iPhone أقل.
Sensi makeSensi(String brand, String name, int level, String hz, {int? general, String? dpi, int? button, bool old = false}) {
  final l = level.clamp(1, 5).toInt();
  final ios = brand == 'iPhone';
  final screen = {'a': 0, 'b': 2, 'c': 4}[hz] ?? 0;
  final base = ios ? [162, 156, 150, 142, 134][l - 1] : [196, 188, 178, 168, 160][l - 1];
  // الشاشة الكبيرة والصغيرة كتبدل شوية، والتيليفون القديم كيحتاج حساسية طالعة
  final words = name.split(' ');
  bool has(List<String> list) => list.any(words.contains);
  final large = has(['XL', 'Fold']) ||
      words.any((w) => w.startsWith('Fold')) ||
      (ios && has(['Plus', 'Max'])) ||
      (brand == 'Samsung' && has(['Plus', 'Ultra']));
  final small = ['mini', 'SE', '6s', '7', '8'].any(words.contains) && ios && !large;
  final size = large ? -3 : (small ? 3 : 0);
  final g = (general ?? base - screen + size + (old ? 3 : 0)).clamp(0, 200).toInt();
  int less(int v) => max(0, g - v);
  return Sensi(
      brand,
      name,
      l <= 2 ? 'eco' : (l == 3 ? 'mid' : 'high'),
      g,
      less(8),
      less(16),
      less(24),
      less(70),
      less(25),
      dpi ?? (ios ? 'noDpi' : ['411', '430', '450', '470', '490'][l - 1]),
      button ?? [52, 49, 46, 43, 41][l - 1] + (large ? -2 : (small ? 2 : 0)));
}

String fullName(String brand, String model) => '$brand $model';

// extra: سطور من phones.txt ف GitHub
//   Brand|Model|القوة|الشاشة|General|DPI|الزر   (التلاتة اللخرين اختياريين)
//   -Brand|Model   باش تحيد تيليفون
List<Sensi> buildPhones([String extra = '']) {
  final all = <String, Sensi>{};
  catalog.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1]);
    }
  });
  classics.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1], old: true);
    }
  });
  for (var line in extra.split('\n')) {
    line = line.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final remove = line.startsWith('-');
    final f = (remove ? line.substring(1) : line).split('|').map((v) => v.trim()).toList();
    if (f.length < 2 || f[0].isEmpty || f[1].isEmpty) continue;
    final name = fullName(f[0], f[1]);
    if (remove) {
      all.remove(name);
      continue;
    }
    String? at(int i) => f.length > i && f[i].isNotEmpty ? f[i] : null;
    all[name] = makeSensi(f[0], name, int.tryParse(at(2) ?? '') ?? 3, at(3) ?? 'b',
        general: int.tryParse(at(4) ?? ''), dpi: at(5), button: int.tryParse(at(6) ?? ''));
  }
  return all.values.toList();
}

List<Sensi> phones = buildPhones();

const phonesUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/phones.txt';

// كيجيب التيليفونات الجداد من GitHub ويحفظهم ف التيليفون
Future<bool> refreshPhones() async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final request = await client.getUrl(Uri.parse(phonesUrl));
    final response = await request.close();
    if (response.statusCode != 200) return false;
    final body = await response.transform(utf8.decoder).join();
    client.close();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('extra', body);
    phones = buildPhones(body);
    return true;
  } catch (_) {
    return false;
  }
}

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
          fontFamily: 'Cairo',
        ),
        builder: (c, child) => ValueListenableBuilder<String>(
          valueListenable: lang,
          builder: (_, code, __) => Directionality(
              textDirection: code == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
        ),
        home: const Splash(),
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
          scale: down ? 0.94 : 1,
          duration: Duration(milliseconds: down ? 90 : 260),
          curve: down ? Curves.easeOut : Curves.easeOutBack,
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
  int tab = 0, ram = 1, hz = 0, style = 0, system = 0, screen = 1;
  String query = '', brand = 'all';
  final search = TextEditingController();
  final favorites = <String>{};
  RewardedAd? rewarded;
  BannerAd? banner;
  bool bannerReady = false, busy = false;
  int secretTaps = 0;

  @override
  void initState() {
    super.initState();
    loadRewarded();
    Interstitials.load();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => favorites.addAll(p.getStringList('fav') ?? []));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => checkUpdate(context));
    refreshPhones().then((changed) {
      if (changed && mounted) setState(() {});
    });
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
    final refresh = View.of(context).display.refreshRate;
    final (phone, model) = await detectPhone();
    if (!mounted) return;
    if (phone != null) {
      gate(phone);
      return;
    }
    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: card,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.phonelink_setup, size: 48, color: orange),
            const SizedBox(height: 10),
            Text(model, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            FireButton(label: tr('estimate'), onTap: () => Navigator.pop(c, 0)),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => Navigator.pop(c, 1), child: Text(tr('choose'))),
          ]),
        ),
      ),
    );
    if (choice == 0) {
      final estimate = await estimatePhone(model, refresh);
      if (mounted) gate(estimate);
    } else if (choice == 1 && mounted) {
      final picked = await Navigator.push<Sensi>(context, MaterialPageRoute(builder: (_) => const PickPhone()));
      if (picked == null) return;
      final p = await SharedPreferences.getInstance();
      await p.setString('mine', picked.name);
      if (mounted) gate(picked);
    }
  }

  Future<void> requestPhone() async {
    if (requestForm.isEmpty) await checkUpdate(context, silent: true);
    if (!mounted) return;
    if (requestForm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('no_form'))));
    } else {
      openLink(Uri.parse(requestForm));
    }
  }

  Future<void> shareApp() async {
    if (appUrl.isEmpty) await checkUpdate(context, silent: true);
    final text = '${tr('share_msg')}\n$appUrl'.trim();
    await openLink(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'));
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
        body: Embers(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
              topBar(),
              const SizedBox(height: 14),
              header(),
              const SizedBox(height: 18),
              tipCard(),
              const SizedBox(height: 14),
              tabs(),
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
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (++secretTaps < 7) return;
                            secretTaps = 0;
                            Navigator.pop(c);
                            openAdmin(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text('${tr('version')}: $versionName'),
                          ),
                        ),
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
        ),
        bottomNavigationBar: bannerReady
            ? SafeArea(
                child: SizedBox(
                    height: banner!.size.height.toDouble(), child: Center(child: SizedBox(
                      width: banner!.size.width.toDouble(), child: AdWidget(ad: banner!)))))
            : null,
      );

  // الخط البرتقالي كينزلق بنعومة بين التبويبات
  Widget tabs() => Container(
        height: 62,
        padding: const EdgeInsets.all(6),
        decoration: panel(),
        child: Stack(children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: AlignmentDirectional(tab - 1.0, 0),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeInOutCubicEmphasized,
              child: FractionallySizedBox(
                widthFactor: 1 / 3,
                heightFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [red, orange]),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: red.withValues(alpha: 0.4), blurRadius: 14)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(children: [
              for (final (i, key) in ['phones', 'favorites', 'tools'].indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => tab = i);
                    },
                    child: Center(
                      child: AnimatedScale(
                        scale: tab == i ? 1.08 : 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: Text(tr(key), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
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
                    Shimmer(
                      t: loop,
                      child: const Text('SENSI PRO',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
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
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: active ? const [red, orange] : const [card, card]),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: red.withValues(alpha: active ? 0.4 : 0), blurRadius: 14)],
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
          child: Column(children: [
            Text(tr('empty'), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FireButton(label: tr('request'), onTap: requestPhone),
          ]),
        ),
      for (var i = 0; i < list.length; i++) ...[
        if (i == 5) const Padding(key: ValueKey('ad'), padding: EdgeInsets.only(bottom: 14), child: AdBanner()),
        phoneCard(list[i], i),
      ],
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
          key: ValueKey('tool$i'),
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
      tool(1, Icons.menu_book, 'guide', () => Interstitials.then(() => open(const Guide()))),
      tool(2, Icons.text_fields, 'names', () => Interstitials.then(() => open(const NameMaker()))),
      tool(3, Icons.add_circle_outline, 'request', requestPhone),
      tool(4, Icons.share, 'share_app', shareApp),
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
    final sizes = [tr('small'), tr('medium'), tr('large')];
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
          group(tr('system'), const ['Android', 'iPhone'], system, (i) => system = i),
          group('RAM', rams, ram, (i) => ram = i),
          group(tr('refresh'), hzs, hz, (i) => hz = i),
          group(tr('style'), styles, style, (i) => style = i),
          group(tr('size'), sizes, screen, (i) => screen = i),
          FireButton(
            label: tr('generate'),
            onTap: () {
              final ios = system == 1;
              final level = ios ? [3, 3, 4, 5][ram] : ram + 1;
              final brandName = ios ? 'iPhone' : 'Android';
              final name = '$brandName • ${rams[ram]} • ${hzs[hz]}';
              final auto = makeSensi(brandName, name, level, 'abc'[hz]);
              gate(makeSensi(brandName, name, level, 'abc'[hz],
                  general: auto.general + [4, -4, 0][style],
                  button: auto.button + [-2, 2, 0][style] + [-2, 0, 2][screen]));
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

class Result extends StatefulWidget {
  final Sensi s;
  const Result(this.s, {super.key});
  @override
  State<Result> createState() => _ResultState();
}

class _ResultState extends State<Result> with TickerProviderStateMixin {
  late final AnimationController spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  late final AnimationController burst =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  // التعديل ديال المستعمل: كل درجة = 3 نقط
  int adj = 0;

  Sensi get s => widget.s;
  String get adjKey => 'adj_${s.name}';

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => adj = p.getInt(adjKey) ?? 0);
    });
  }

  @override
  void dispose() {
    spin.dispose();
    burst.dispose();
    super.dispose();
  }

  Future<void> setAdj(int v) async {
    setState(() => adj = v.clamp(-5, 5).toInt());
    final p = await SharedPreferences.getInstance();
    await p.setInt(adjKey, adj);
  }

  int fix(int v) => (v + adj * 3).clamp(0, 200).toInt();

  List<(String, String)> graphics() => switch (s.ram) {
        'eco' => [(tr('gfx_q'), 'Smooth'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_off'))],
        'mid' => [(tr('gfx_q'), 'Standard'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_off'))],
        _ => [(tr('gfx_q'), 'Ultra'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_opt'))],
      };

  @override
  Widget build(BuildContext context) {
    final bars = <(String, int, Color)>[
      (tr('general'), fix(s.general), red),
      (tr('reddot'), fix(s.redDot), orange),
      (tr('x2'), fix(s.x2), gold),
      (tr('x4'), fix(s.x4), const Color(0xFFFF5C7A)),
      (tr('sniper'), fix(s.sniper), const Color(0xFFB45CFF)),
      (tr('look'), fix(s.look), const Color(0xFF2EC5FF)),
    ];
    String summary() => '${s.name}\n${bars.map((b) => '${b.$1}: ${b.$2}').join('\n')}\n'
        'DPI: ${tr(s.dpi)}\nFire button: ${s.button}%\n'
        '${graphics().map((g) => '${g.$1}: ${g.$2}').join('\n')}';
    return Scaffold(
      appBar: AppBar(title: Text(s.name), backgroundColor: bg),
      bottomNavigationBar: const AdBanner(),
      body: Stack(children: [
        Embers(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Entrance(index: 0, child: gauge(bars[0].$1, bars[0].$2)),
            const SizedBox(height: 14),
            for (var i = 1; i < bars.length; i++) Entrance(index: i, child: bar(bars[i])),
            Entrance(index: 2, child: adjustCard()),
            Row(children: [
              Expanded(
                child: box(
                  'DPI',
                  Text(tr(s.dpi),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: int.tryParse(s.dpi) != null ? 32 : 15,
                          fontWeight: FontWeight.w900,
                          color: gold)),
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
            if (int.tryParse(s.dpi) != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(tr('dpi_note'),
                    textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ),
            const SizedBox(height: 14),
            Entrance(index: 3, child: graphicsCard()),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              icon: const Icon(Icons.share),
              label: Text(tr('share')),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16), foregroundColor: Colors.greenAccent),
              onPressed: () => openLink(
                  Uri.parse('https://wa.me/?text=${Uri.encodeComponent('${summary()}\nSensi Pro')}')),
            ),
            const SizedBox(height: 12),
            FireButton(
              label: tr('copy'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: summary()));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.image),
              label: Text(tr('image')),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16), foregroundColor: gold),
              onPressed: () async {
                try {
                  await shareImage(
                      s.name,
                      [
                        for (final b in bars) (b.$1, '${b.$2}', b.$3),
                        ('DPI', int.tryParse(s.dpi) != null ? s.dpi : '-', gold),
                        (tr('button'), '${s.button}%', red),
                      ],
                      lang.value == 'ar');
                } catch (_) {}
              },
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.feedback_outlined),
              label: Text(tr('report')),
              onPressed: () async {
                Clipboard.setData(ClipboardData(text: '${summary()}\n⚠️ '));
                final messenger = ScaffoldMessenger.of(context);
                messenger.showSnackBar(SnackBar(content: Text(tr('report_hint'))));
                if (requestForm.isEmpty) await checkUpdate(context, silent: true);
                if (requestForm.isNotEmpty) openLink(Uri.parse(requestForm));
              },
            ),
            const SizedBox(height: 14),
            Text(tr('note'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
        ),
        // انفجار الشرارات ملي كتبان الحساسية
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: BurstPainter(burst)))),
      ]),
    );
  }

  Widget gauge(String title, int value) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4A100C), Color(0xFF2A1608)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: orange.withValues(alpha: 0.6)),
          boxShadow: [BoxShadow(color: red.withValues(alpha: 0.35), blurRadius: 24)],
        ),
        child: Column(children: [
          Text(tr(s.ram), style: const TextStyle(color: gold)),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => SizedBox(
              width: 200,
              height: 200,
              child: CustomPaint(
                painter: GaugePainter(spin, v / 200),
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${v.round()}',
                        style: const TextStyle(fontSize: 52, height: 1.1, fontWeight: FontWeight.w900)),
                    Text(title, style: const TextStyle(color: Colors.white70)),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      );

  Widget bar((String, int, Color) b) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: panel(b.$3.withValues(alpha: 0.35)),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: b.$2.toDouble()),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Column(children: [
            Row(children: [
              Expanded(child: Text(b.$1)),
              Text('${v.round()}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: b.$3)),
            ]),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                boxShadow: [BoxShadow(color: b.$3.withValues(alpha: 0.25), blurRadius: 10)],
              ),
              child: LinearProgressIndicator(
                value: v / 200,
                minHeight: 9,
                color: b.$3,
                backgroundColor: const Color(0xFF26262E),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ]),
        ),
      );

  Widget adjustCard() {
    Widget button(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: Press(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: panel(orange),
              child: Column(children: [
                Icon(icon, color: orange),
                const SizedBox(height: 6),
                Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: panel(orange.withValues(alpha: 0.3)),
      child: Column(children: [
        Text(tr('adj_title'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: gold)),
        const SizedBox(height: 12),
        Row(children: [
          button(Icons.remove_circle_outline, tr('too_fast'), () => setAdj(adj - 1)),
          const SizedBox(width: 12),
          button(Icons.add_circle_outline, tr('too_heavy'), () => setAdj(adj + 1)),
        ]),
        if (adj != 0) ...[
          const SizedBox(height: 10),
          Text('${tr('adj_state')}: ${adj > 0 ? '+' : '-'}${adj.abs() * 3}',
              style: const TextStyle(color: Colors.white70)),
          TextButton(onPressed: () => setAdj(0), child: Text(tr('reset'))),
        ],
      ]),
    );
  }

  Widget graphicsCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: panel(const Color(0xFF2EC5FF).withValues(alpha: 0.4)),
        child: Column(children: [
          Text(tr('gfx'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 8),
          for (final g in graphics())
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Expanded(child: Text(g.$1)),
                Text(g.$2, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2EC5FF))),
              ]),
            ),
          const SizedBox(height: 8),
          Text(tr('gfx_note'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
      );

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

// ===== الإفكتات =====

// دائرة الحساسية: قوس كيتعمر وخط كيدور
class GaugePainter extends CustomPainter {
  final Animation<double> t;
  final double value;
  GaugePainter(this.t, this.value) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 14;
    final rect = Rect.fromCircle(center: c, radius: r);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 14
      ..color = Colors.white10;
    canvas.drawCircle(c, r, base);
    final sweep = 2 * pi * value.clamp(0.0, 1.0);
    canvas.drawArc(
        rect,
        -pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 18
          ..color = orange.withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawArc(
        rect,
        -pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 12
          ..color = orange);
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = gold;
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
          Rect.fromCircle(center: c, radius: r + 12), t.value * 2 * pi + i * 2 * pi / 3, 0.7, false, outer);
    }
  }

  @override
  bool shouldRepaint(GaugePainter old) => old.value != value;
}

// انفجار شرارات مرة وحدة
class BurstPainter extends CustomPainter {
  final Animation<double> t;
  BurstPainter(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v >= 1) return;
    final c = Offset(size.width / 2, 150);
    final rnd = Random(3);
    final d = Curves.easeOutCubic.transform(v);
    for (var i = 0; i < 60; i++) {
      final a = rnd.nextDouble() * 2 * pi;
      final far = (80 + rnd.nextDouble() * 220) * d;
      final p = c + Offset(cos(a), sin(a)) * far + Offset(0, 120 * v * v);
      canvas.drawCircle(p, (2 + rnd.nextDouble() * 3) * (1 - v),
          Paint()..color = [red, orange, gold][i % 3].withValues(alpha: 1 - v));
    }
  }

  @override
  bool shouldRepaint(BurstPainter old) => false;
}

// جمر طالع ف الخلفية
class Embers extends StatefulWidget {
  final Widget child;
  const Embers({super.key, required this.child});
  @override
  State<Embers> createState() => _EmbersState();
}

class _EmbersState extends State<Embers> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: EmberPainter(c)))),
        Positioned.fill(child: widget.child),
      ]);
}

class EmberPainter extends CustomPainter {
  final Animation<double> t;
  EmberPainter(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(11);
    for (var i = 0; i < 36; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final y0 = rnd.nextDouble();
      final speed = 1 + rnd.nextInt(2);
      final y = ((y0 - t.value * speed) % 1.0) * size.height;
      final x = x0 + 14 * sin(t.value * 2 * pi * 2 + i);
      final alpha = 0.15 + 0.45 * (y / size.height);
      canvas.drawCircle(Offset(x, y), 1 + rnd.nextDouble() * 2.5,
          Paint()..color = (i.isEven ? orange : red).withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(EmberPainter old) => false;
}

// لمعة كتدوز فوق الكتابة
class Shimmer extends StatelessWidget {
  final Animation<double> t;
  final Widget child;
  const Shimmer({super.key, required this.t, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: t,
        child: child,
        builder: (_, c) => ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-3 + t.value * 6, 0),
            end: Alignment(-1 + t.value * 6, 0),
            colors: const [Colors.white, gold, Colors.white],
          ).createShader(rect),
          child: c,
        ),
      );
}

// ===== شاشة الافتتاح =====
class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    c.forward().whenComplete(() {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const Home(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Embers(
          child: Center(
            child: AnimatedBuilder(
              animation: c,
              builder: (_, __) {
                final grow = Curves.easeOutBack.transform((c.value / 0.55).clamp(0.0, 1.0));
                final text = ((c.value - 0.35) / 0.35).clamp(0.0, 1.0);
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Transform.scale(
                    scale: grow,
                    child: SizedBox(width: 170, height: 170, child: CustomPaint(painter: LogoPainter(c.value))),
                  ),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: text,
                    child: const Text('SENSI PRO',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 3, color: orange)),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 160,
                    child: LinearProgressIndicator(
                      value: c.value,
                      minHeight: 5,
                      color: gold,
                      backgroundColor: Colors.white10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ),
      );
}

// اللوگو: هدف ديال التصويب
class LogoPainter extends CustomPainter {
  final double v;
  LogoPainter(this.v);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 12;
    canvas.drawCircle(
        c,
        r * 1.15,
        Paint()
          ..shader = RadialGradient(colors: [red.withValues(alpha: 0.6), Colors.transparent])
              .createShader(Rect.fromCircle(center: c, radius: r * 1.15)));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8
      ..color = orange;
    for (var i = 0; i < 4; i++) {
      final a = v * 2 * pi + i * pi / 2;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.8), a + 0.2, 1.15, false, line);
    }
    line
      ..color = gold
      ..strokeWidth = 7;
    for (var i = 0; i < 4; i++) {
      final d = Offset(cos(i * pi / 2), sin(i * pi / 2));
      canvas.drawLine(c + d * (r * 0.35), c + d * r, line);
    }
    canvas.drawCircle(c, 11, Paint()..color = red);
  }

  @override
  bool shouldRepaint(LogoPainter old) => old.v != v;
}

// ===== الأدوات =====
const appVersion = 5;
const versionName = '3.0.0';
// رابط Google Form، كيجي من version.json
String requestForm = '';
// رابط تحميل التطبيق، كيجي من version.json
String appUrl = '';
const updateUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/version.json';

Future<void> openLink(Uri uri) async {
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<void> checkUpdate(BuildContext context, {bool silent = false}) async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final request = await client.getUrl(Uri.parse(updateUrl));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    client.close();
    final data = jsonDecode(body) as Map<String, dynamic>;
    requestForm = (data['form'] ?? '').toString().trim();
    appUrl = (data['url'] ?? '').toString().trim();
    if (silent || (data['version'] as int) <= appVersion || !context.mounted) return;
    final link = (data['url'] ?? '') as String;
    final message = (data[lang.value] ?? tr('update')) as String;
    // بلا رابط ما كنسدوش التطبيق على الناس
    if (link.trim().isNotEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => UpdateDialog(message, link.trim()),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('update')),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('later')))],
      ),
    );
  } catch (_) {}
}

// ===== زخرفة الأسماء =====
const namesUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/names.txt';

String shiftName(String v, int upper, int lower) => String.fromCharCodes(v.runes.map((c) {
      if (c >= 65 && c <= 90) return upper + c - 65;
      if (c >= 97 && c <= 122) return lower + c - 97;
      return c;
    }));

const alphabets = <(int, int)>[
  (0x1D5D4, 0x1D5EE), (0x1D4D0, 0x1D4EA), (0x1D56C, 0x1D586), (0xFF21, 0xFF41), (0x1D400, 0x1D41A),
  (0x1D670, 0x1D68A), (0x1D468, 0x1D482), (0x1D63C, 0x1D656), (0x1D5A0, 0x1D5BA), (0x1D608, 0x1D622),
  (0x24B6, 0x24D0), (0x1F130, 0x1F130), (0x1F150, 0x1F150), (0x1F170, 0x1F170),
];

String styled(String name, int i) {
  final a = alphabets[i % alphabets.length];
  // المربعات والدوائر السودا فيها غير الحروف الكبيرة
  return shiftName(a.$1 == a.$2 ? name.toUpperCase() : name, a.$1, a.$2);
}

const frames = <String>[
  '꧁{n}꧂', '꧁༒{n}༒꧂', '★彡{n}彡★', '『{n}』', '【{n}】', '亗 {n} 亗', '× {n} ツ', '{n} ✿', '⚡{n}⚡', '☠ {n} ☠',
  '♛ {n} ♛', '︻╦╤─ {n}', '乂 {n} 乂', '◥꧁{n}꧂◤', '۝ {n} ۝', '么 {n} 么', '✦{n}✦', '彡{n}彡', '×͜× {n}', '{n}☂',
  '▄︻┻═┳一 {n}', '「{n}」', '《{n}》', '〖{n}〗', '⟦{n}⟧', '☆{n}☆', '✪ {n} ✪', '♡{n}♡', '❖ {n} ❖', '卍 {n}',
  '父 {n} 父', '々{n}々', '么{n}ツ', '亗{n}ツ', '彡★{n}★彡', '▓{n}▓', '░{n}░', '◤{n}◥', '⚔ {n} ⚔', '🔥{n}🔥',
  '👑{n}👑', '💀{n}💀', '☬ {n} ☬', '༺{n}༻', '༄{n}༄', '࿐{n}࿐', '{n}࿐', '꧁☆{n}☆꧂', '✞{n}✞', '♠{n}♠',
  '♤ {n} ♤', '☯ {n} ☯', '⚜ {n} ⚜', '➳{n}➳', '→{n}←', '»{n}«', '•{n}•', '☾{n}☽', '❄{n}❄', '✧{n}✧',
  'ツ{n}', '{n}乡', '꧁𓆩{n}𓆪꧂', '𓆩{n}𓆪', '∞{n}∞', '⌁{n}⌁', '▸{n}◂', '❰{n}❱', 'Ꮶ {n}', '✘{n}✘',
  '⛧{n}⛧', '♜{n}♜',
];

List<String> allStyles(String name, List<String> online) => [
      for (var i = 0; i < alphabets.length; i++) styled(name, i),
      for (var i = 0; i < frames.length; i++) frames[i].replaceAll('{n}', styled(name, i % 10)),
      name.split('').join(' '),
      name.split('').join('•'),
      name.split('').map((c) => '$c̲').join(),
      name.split('').map((c) => '$c̶').join(),
      for (final f in online) f.replaceAll('{n}', styled(name, 0)),
    ];

class NameMaker extends StatefulWidget {
  const NameMaker({super.key});
  @override
  State<NameMaker> createState() => _NameMakerState();
}

class _NameMakerState extends State<NameMaker> {
  String name = 'Player';
  String lucky = '';
  bool onlyFavorites = false;
  List<String> online = [];
  final favorites = <String>[];

  @override
  void initState() {
    super.initState();
    load();
  }

  List<String> parse(String body) => body
      .split('\n')
      .map((l) => l.trim())
      .where((l) => !l.startsWith('#') && l.contains('{n}'))
      .toList();

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      favorites.addAll(p.getStringList('fav_names') ?? []);
      online = parse(p.getString('names') ?? '');
    });
    final body = await fetchText(namesUrl);
    if (body == null) return;
    await p.setString('names', body);
    if (mounted) setState(() => online = parse(body));
  }

  void copy(String s) {
    Clipboard.setData(ClipboardData(text: s));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
  }

  Future<void> toggle(String s) async {
    setState(() => favorites.contains(s) ? favorites.remove(s) : favorites.add(s));
    final p = await SharedPreferences.getInstance();
    await p.setStringList('fav_names', favorites);
  }

  void random() {
    const words = ['Ghost', 'Shadow', 'Killer', 'Sniper', 'Dragon', 'Wolf', 'Joker', 'Venom', 'Ninja', 'Hunter',
      'Falcon', 'Reaper', 'Storm', 'Toxic', 'Legend', 'Atlas', 'Zoro', 'Blaze', 'Phantom', 'King'];
    final r = Random();
    final word = words[r.nextInt(words.length)];
    HapticFeedback.mediumImpact();
    setState(() => lucky = frames[r.nextInt(frames.length)].replaceAll('{n}', styled(word, r.nextInt(10))));
  }

  Widget row(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Press(
          onTap: () => copy(s),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: panel(),
            child: Row(children: [
              Expanded(child: Text(s, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 19))),
              IconButton(
                icon: Icon(favorites.contains(s) ? Icons.star : Icons.star_border, color: gold),
                onPressed: () => toggle(s),
              ),
              IconButton.filledTonal(icon: const Icon(Icons.copy, color: orange), onPressed: () => copy(s)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = onlyFavorites ? favorites : allStyles(name, online);
    return Scaffold(
      appBar: AppBar(title: Text(tr('names')), backgroundColor: bg, actions: [
        IconButton(
          icon: Icon(onlyFavorites ? Icons.star : Icons.star_border, color: gold),
          onPressed: () => setState(() => onlyFavorites = !onlyFavorites),
        ),
      ]),
      bottomNavigationBar: const AdBanner(),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length + 1,
        itemBuilder: (_, i) {
          if (i > 0) return row(list[i - 1]);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              initialValue: name == 'Player' ? '' : name,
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
            const SizedBox(height: 12),
            FireButton(label: tr('random'), onTap: random),
            const SizedBox(height: 12),
            if (lucky.isNotEmpty) row(lucky),
            Text('${tr('styles')}: ${list.length}',
                style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(tr('fav_empty_names'))),
          ]);
        },
      ),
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

// ===== أدوات الأنترنيت =====
Future<String?> fetchText(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode != 200) return null;
    return await response.transform(utf8.decoder).join();
  } catch (_) {
    return null;
  } finally {
    client.close();
  }
}

// ===== الإعلانات =====
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});
  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> with AutomaticKeepAliveClientMixin {
  BannerAd? ad;
  bool ready = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    ad = BannerAd(
      adUnitId: bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => ready = true);
        },
        onAdFailedToLoad: (a, _) {
          a.dispose();
          ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a = ad;
    if (!ready || a == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        height: a.size.height.toDouble(),
        child: Center(
          child: SizedBox(width: a.size.width.toDouble(), height: a.size.height.toDouble(), child: AdWidget(ad: a)),
        ),
      ),
    );
  }
}

// إعلان كامل: مرة ف كل 4 ديال فتحات الأدوات
class Interstitials {
  static InterstitialAd? ad;
  static int count = 0;

  static void load() {
    InterstitialAd.load(
      adUnitId: interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (a) => ad = a,
        onAdFailedToLoad: (_) => ad = null,
      ),
    );
  }

  static void then(VoidCallback next) {
    count++;
    final a = ad;
    if (count % 4 != 0 || a == null) {
      if (a == null) load();
      next();
      return;
    }
    ad = null;
    a.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (x) {
        x.dispose();
        load();
        next();
      },
      onAdFailedToShowFullScreenContent: (x, _) {
        x.dispose();
        load();
        next();
      },
    );
    a.show();
  }
}

// ===== نصيحة اليوم =====
const tips = <List<String>>[
  ['جرّب الحساسية في ساحة التدريب قبل دخول المباراة.', 'Try your sensitivity in the training ground before a match.', 'Testez la sensibilité à l\'entraînement avant un match.'],
  ['غيّر القيم قليلًا ثم العب عدة مباريات قبل تغييرها مجددًا.', 'Change values a little, then play a few matches before changing again.', 'Modifiez peu, puis jouez quelques parties avant de rechanger.'],
  ['أغلق التطبيقات المفتوحة قبل اللعب لتقليل التقطيع.', 'Close background apps before playing to reduce lag.', 'Fermez les applications avant de jouer pour réduire le lag.'],
  ['لا تلعب والهاتف في الشحن إذا كان يسخن.', 'Avoid playing while charging if the phone gets hot.', 'Évitez de jouer en charge si le téléphone chauffe.'],
  ['ضع زر الإطلاق في مكان يصل إليه إبهامك بسهولة.', 'Put the fire button where your thumb reaches it easily.', 'Placez le bouton de tir à portée facile du pouce.'],
  ['استعمل سماعة لتحديد مكان خطوات الأعداء.', 'Use earphones to locate enemy footsteps.', 'Utilisez des écouteurs pour situer les pas ennemis.'],
  ['خذ استراحة قصيرة بعد عدة مباريات.', 'Take a short break after a few matches.', 'Faites une petite pause après quelques parties.'],
  ['نظّف الشاشة قبل اللعب لتتحرك أصابعك بسلاسة.', 'Clean the screen so your fingers move smoothly.', 'Nettoyez l\'écran pour que vos doigts glissent bien.'],
  ['اترك مساحة تخزين فارغة حتى لا يبطؤ الهاتف.', 'Keep free storage so the phone does not slow down.', 'Gardez de l\'espace libre pour éviter les ralentissements.'],
  ['راقب الخريطة باستمرار ولا تبق في مكان مكشوف.', 'Watch the map and avoid staying in the open.', 'Surveillez la carte et évitez les zones découvertes.'],
];

Widget tipCard() {
  final day = DateTime.now().difference(DateTime(2026)).inDays;
  final text = tips[day.abs() % tips.length][languages.keys.toList().indexOf(lang.value)];
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: panel(gold.withValues(alpha: 0.4)),
    child: Row(children: [
      const Icon(Icons.lightbulb, color: gold),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('tip'), style: const TextStyle(color: gold, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13)),
        ]),
      ),
    ]),
  );
}

// ===== صورة الحساسية للمشاركة =====
Future<void> shareImage(String title, List<(String, String, Color)> rows, bool rtl) async {
  const w = 1080.0;
  final h = 430.0 + rows.length * 105.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, w, h);
  canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A0A08), Color(0xFF140A06), bg],
        ).createShader(rect));

  void write(String text, double y, double size, Color color,
      {TextAlign align = TextAlign.center, TextDirection direction = TextDirection.ltr}) {
    final painter = TextPainter(
      text: TextSpan(
          text: text, style: TextStyle(fontFamily: 'Cairo', fontSize: size, color: color, fontWeight: FontWeight.w900)),
      textAlign: align,
      textDirection: direction,
    )..layout(minWidth: w - 160, maxWidth: w - 160);
    painter.paint(canvas, Offset(80, y));
  }

  write('SENSI PRO', 60, 72, orange);
  write(title, 180, 48, Colors.white);
  for (var i = 0; i < rows.length; i++) {
    final y = 300.0 + i * 105.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(50, y, w - 100, 90), const Radius.circular(24)),
        Paint()..color = card);
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    write(rows[i].$1, y + 14, 36, Colors.white70, align: TextAlign.start, direction: direction);
    write(rows[i].$2, y + 12, 40, rows[i].$3, align: TextAlign.end, direction: direction);
  }
  write('🎯 Sensi Pro', h - 100, 36, gold);

  final image = await recorder.endRecording().toImage(w.toInt(), h.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final file = File('${Directory.systemTemp.path}/sensi_pro.png');
  await file.writeAsBytes(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'image/png')]));
}

// ===== ميساج التحديث الإجباري =====
class UpdateDialog extends StatelessWidget {
  final String message, link;
  const UpdateDialog(this.message, this.link, {super.key});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: orange.withValues(alpha: 0.7), width: 1.5),
                boxShadow: [BoxShadow(color: orange.withValues(alpha: 0.4), blurRadius: 36)],
              ),
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: const BoxDecoration(
                      gradient: fire,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                    ),
                    child: const Icon(Icons.rocket_launch, size: 64, color: Colors.white),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Text(tr('new_version'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: gold)),
                      const SizedBox(height: 12),
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 22),
                      FireButton(label: tr('update_now'), onTap: () => openLink(Uri.parse(link))),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

// ===== اكتشاف التيليفون =====
const modelsUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/models.txt';

// رموز Samsung اللي ما كيتفهموش بالقاعدة العادية
const codes = <String, String>{
  'SM-A032': 'A03 Core', 'SM-A107': 'A10s', 'SM-A207': 'A20s', 'SM-A307': 'A30s', 'SM-A507': 'A50s',
  'SM-A528': 'A52s', 'SM-S901': 'S22', 'SM-S908': 'S22 Ultra', 'SM-S911': 'S23', 'SM-S916': 'S23 Plus',
  'SM-S918': 'S23 Ultra', 'SM-S711': 'S23 FE', 'SM-S921': 'S24', 'SM-S926': 'S24 Plus', 'SM-S928': 'S24 Ultra',
  'SM-S721': 'S24 FE', 'SM-S931': 'S25', 'SM-S936': 'S25 Plus', 'SM-S938': 'S25 Ultra', 'SM-G991': 'S21',
  'SM-G998': 'S21 Ultra', 'SM-G990': 'S21 FE', 'SM-G980': 'S20', 'SM-G981': 'S20', 'SM-G780': 'S20 FE',
  'SM-G781': 'S20 FE', 'SM-G973': 'S10', 'SM-G975': 'S10 Plus', 'SM-G960': 'S9', 'SM-N960': 'Note 9',
  'SM-N970': 'Note 10', 'SM-N980': 'Note 20', 'SM-N981': 'Note 20', 'SM-N985': 'Note 20 Ultra',
  'SM-N986': 'Note 20 Ultra', 'SM-M127': 'M12', 'SM-M135': 'M13', 'SM-M146': 'M14', 'SM-M315': 'M31',
  'SM-M325': 'M32', 'SM-M336': 'M33', 'SM-M515': 'M51', 'SM-G610': 'J7 Prime', 'SM-G570': 'J5 Prime',
  'SM-J600': 'J6', 'SM-J730': 'J7 Pro',
};

Future<String> prop(String name) async {
  try {
    final r = await Process.run('getprop', [name]);
    return r.stdout.toString().trim();
  } catch (_) {
    return '';
  }
}

String squash(String v) => clean(v).replaceAll('5g', '').replaceAll('4g', '');

Sensi? findPhone(String brand, String name) {
  final x = squash(name);
  final b = squash(brand);
  // الأول: الماركة والموديل بجوج، باش "A50" ديال itel ما تتخلطش مع Samsung
  for (final p in phones) {
    final full = squash(p.name);
    if (x == full || squash('$brand $name') == full) return p;
  }
  for (final p in phones) {
    final maker = squash(p.brand);
    final same = b.contains(maker) || (maker == 'xiaomi' && (b == 'redmi' || b == 'poco'));
    if (same && x == squash(p.name.substring(p.brand.length))) return p;
  }
  return null;
}

// كيرجع التيليفون إلى لقاه، ومعاه رمز الموديل
Future<(Sensi?, String)> detectPhone() async {
  final brand = await prop('ro.product.brand');
  final model = await prop('ro.product.model');
  final prefs = await SharedPreferences.getInstance();
  final online = await fetchText(modelsUrl);
  if (online != null) await prefs.setString('models', online);

  final candidates = <(String, String)>[];
  // models.txt: رمز|الماركة|الموديل
  for (final line in (online ?? prefs.getString('models') ?? '').split('\n')) {
    final f = line.split('|').map((v) => v.trim()).toList();
    if (f.length >= 3 && !line.startsWith('#') && f[0].toLowerCase() == model.toLowerCase()) {
      candidates.insert(0, (f[1], f[2]));
    }
  }
  for (final key in [
    'ro.product.marketname',
    'ro.config.marketing_name',
    'ro.vendor.oppo.market.name',
    'ro.vendor.oplus.market.name',
    'ro.vivo.market.name',
    'ro.product.odm.marketname',
    'ro.product.vendor.marketname',
  ]) {
    final n = await prop(key);
    if (n.isNotEmpty) candidates.add((brand, n));
  }
  if (model.startsWith('SM-')) {
    final known = model.length >= 7 ? codes[model.substring(0, 7)] : null;
    final a = RegExp(r'^SM-A(\d\d)(\d)').firstMatch(model);
    if (known != null) {
      candidates.add(('Samsung', known));
    } else if (a != null) {
      final s = ['037', '047', '057', '217'].contains('${a[1]}${a[2]}') ? 's' : '';
      candidates.add(('Samsung', 'A${a[1]}$s'));
    }
  }
  candidates.add((brand, model));

  for (final (b, n) in candidates) {
    final p = findPhone(b, n);
    if (p != null) return (p, model);
  }
  final saved = prefs.getString('mine');
  for (final p in phones) {
    if (p.name == saved) return (p, model);
  }
  return (null, '$brand $model'.trim());
}

// تقدير على حساب الرام وسرعة الشاشة
Future<Sensi> estimatePhone(String label, double refresh) async {
  var gb = 4.0;
  try {
    final info = await File('/proc/meminfo').readAsString();
    final m = RegExp(r'MemTotal:\s+(\d+)').firstMatch(info);
    if (m != null) gb = int.parse(m[1]!) / 1048576;
  } catch (_) {}
  final level = gb <= 3.2 ? 1 : (gb <= 4.5 ? 2 : (gb <= 8 ? 3 : 4));
  final hz = refresh >= 110 ? 'c' : (refresh >= 85 ? 'b' : 'a');
  return makeSensi('Android', label.isEmpty ? 'Android' : label, level, hz);
}

// الاختيار اليدوي ديال التيليفون
class PickPhone extends StatefulWidget {
  const PickPhone({super.key});
  @override
  State<PickPhone> createState() => _PickPhoneState();
}

class _PickPhoneState extends State<PickPhone> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final list = phones.where((p) => matches(p, query)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('choose')), backgroundColor: bg),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: tr('hint'),
              filled: true,
              fillColor: card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.phone_android, color: orange),
              title: Text(list[i].name),
              onTap: () => Navigator.pop(context, list[i]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ===== شاشة التحكم (غير لمول التطبيق) =====
// بلا مفتاح GitHub حتى واحد ما يقدر يبدل والو
const repoApi = 'https://api.github.com/repos/qqw740538-bit/sensi-pro/contents/';

class GitHub {
  final String token;
  GitHub(this.token);

  Future<(int, Map<String, dynamic>)> call(String method, String file, [Map<String, dynamic>? body]) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.openUrl(method, Uri.parse('$repoApi$file'));
      request.headers.set('Authorization', 'Bearer $token');
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('Cache-Control', 'no-cache');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      final data = jsonDecode(text);
      return (response.statusCode, data is Map<String, dynamic> ? data : <String, dynamic>{});
    } finally {
      client.close();
    }
  }

  String problem(int status) => switch (status) {
        401 => 'المفتاح غالط ولا سالا',
        403 || 404 => 'المفتاح ما عندوش الصلاحية (Contents: Read and write)',
        409 || 422 => 'الملف تبدل، عاود حاول',
        _ => 'خطأ $status',
      };

  // كيرجع محتوى الملف ورقمو (sha). ملف ما كاينش = خاوي
  Future<(String, String?)> read(String file) async {
    final (status, data) = await call('GET', file);
    if (status == 404) return ('', null);
    if (status != 200) throw problem(status);
    final content = (data['content'] as String).replaceAll(RegExp(r'\s'), '');
    return (utf8.decode(base64Decode(content)), data['sha'] as String);
  }

  Future<void> write(String file, String content, String? sha) async {
    final (status, _) = await call('PUT', file, {
      'message': 'Update $file from app',
      'content': base64Encode(utf8.encode(content)),
      if (sha != null) 'sha': sha,
    });
    if (status != 200 && status != 201) throw problem(status);
  }

  Future<String> addLine(String file, String line) async {
    final (old, sha) = await read(file);
    final next = '${old.trimRight()}\n$line\n';
    await write(file, next, sha);
    return next;
  }
}

Future<void> openAdmin(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (!context.mounted) return;
  final saved = prefs.getString('admin_code') ?? '';
  var typed = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(saved.isEmpty ? 'اختار كود سري جديد' : 'دخل الكود السري'),
      content: TextField(autofocus: true, obscureText: true, onChanged: (v) => typed = v),
      actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('دخول'))],
    ),
  );
  if (ok != true || typed.length < 4 || (saved.isNotEmpty && typed != saved)) {
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(saved.isEmpty ? 'الكود خاصو 4 حروف على الأقل' : 'الكود غالط')));
    }
    return;
  }
  if (saved.isEmpty) await prefs.setString('admin_code', typed);
  if (!context.mounted) return;
  Navigator.push(context, MaterialPageRoute(builder: (_) => const Admin()));
}

class Admin extends StatefulWidget {
  const Admin({super.key});
  @override
  State<Admin> createState() => _AdminState();
}

class _AdminState extends State<Admin> {
  final fields = <String, TextEditingController>{};
  bool busy = false;

  TextEditingController f(String key) => fields.putIfAbsent(key, TextEditingController.new);
  String v(String key) => f(key).text.trim().replaceAll('|', ' ');
  GitHub get github => GitHub(f('token').text.trim());

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => f('token').text = p.getString('admin_token') ?? '');
    });
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> run(Future<void> Function() job, [String done = 'تحفظ ✅ (الناس غيشوفوه من بعد 5 دقايق)']) async {
    if (busy) return;
    if (f('token').text.trim().isEmpty) return say('لصق المفتاح أولاً');
    setState(() => busy = true);
    try {
      await job();
      say(done);
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> saveToken() => run(() async {
        await github.read('version.json');
        final p = await SharedPreferences.getInstance();
        await p.setString('admin_token', f('token').text.trim());
      }, 'المفتاح تحفظ ✅');

  Future<void> savePhones(String line) async {
    final next = await github.addLine('phones.txt', line);
    final p = await SharedPreferences.getInstance();
    await p.setString('extra', next);
    phones = buildPhones(next);
  }

  Future<void> addPhone() async {
    if (v('brand').isEmpty || v('model').isEmpty) return say('كتب الماركة والموديل');
    final level = v('level').isEmpty ? '3' : v('level');
    final hz = v('hz').isEmpty ? 'b' : v('hz').toLowerCase();
    if (!['1', '2', '3', '4', '5'].contains(level)) return say('القوة من 1 حتى 5');
    if (!['a', 'b', 'c'].contains(hz)) return say('الشاشة a ولا b ولا c');
    await run(() => savePhones('${v('brand')}|${v('model')}|$level|$hz|${v('general')}|${v('dpi')}|${v('button')}'));
  }

  Future<void> removePhone() async {
    if (v('brand').isEmpty || v('model').isEmpty) return say('كتب الماركة والموديل');
    await run(() => savePhones('-${v('brand')}|${v('model')}'));
  }

  Future<void> pick() async {
    final p = await Navigator.push<Sensi>(context, MaterialPageRoute(builder: (_) => const PickPhone()));
    if (p == null || !mounted) return;
    setState(() {
      f('brand').text = p.brand;
      f('model').text = p.name.substring(p.brand.length).trim();
      f('level').text = p.ram == 'eco' ? '2' : (p.ram == 'mid' ? '3' : '4');
      f('hz').text = 'b';
      f('general').text = '${p.general}';
      f('dpi').text = int.tryParse(p.dpi) != null ? p.dpi : '';
      f('button').text = '${p.button}';
    });
  }

  Future<void> loadVersion() => run(() async {
        final (text, _) = await github.read('version.json');
        final data = jsonDecode(text) as Map<String, dynamic>;
        for (final key in ['version', 'form', 'url', 'ar', 'en', 'fr']) {
          f('v_$key').text = '${data[key] ?? ''}';
        }
      }, 'تقرا الملف ✅');

  Future<void> saveVersion() async {
    final number = int.tryParse(v('v_version'));
    if (number == null) return say('برك "قرا الملف" أولاً');
    if (number > appVersion) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('رد البال ⚠️'),
          content: const Text('كلشي اللي عندو نسخة أقدم غيتسد عليه التطبيق حتى يثبت الجديد. '
              'واش التطبيق الجديد تبنى ✅ والرابط خدام؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('أه')),
          ],
        ),
      );
      if (sure != true) return;
    }
    await run(() async {
      final (_, sha) = await github.read('version.json');
      final data = <String, dynamic>{'version': number};
      for (final key in ['form', 'url', 'ar', 'en', 'fr']) {
        data[key] = f('v_$key').text.trim();
      }
      await github.write('version.json', const JsonEncoder.withIndent('  ').convert(data), sha);
    });
  }

  Future<void> editFile(String file) => run(() async {
        final (text, sha) = await github.read(file);
        if (!mounted) return;
        final editor = TextEditingController(text: text);
        final save = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (c) => Scaffold(
              appBar: AppBar(title: Text(file), backgroundColor: bg, actions: [
                IconButton(icon: const Icon(Icons.save, color: orange), onPressed: () => Navigator.pop(c, true)),
              ]),
              body: Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: editor,
                  expands: true,
                  maxLines: null,
                  textDirection: TextDirection.ltr,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),
            ),
          ),
        );
        if (save != true) throw 'ما تبدل والو';
        await github.write(file, editor.text, sha);
        if (file == 'phones.txt') {
          final p = await SharedPreferences.getInstance();
          await p.setString('extra', editor.text);
          phones = buildPhones(editor.text);
        }
      });

  Widget input(String key, String label, {bool secret = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: f(key),
          obscureText: secret,
          decoration: InputDecoration(labelText: label, filled: true, fillColor: bg),
        ),
      );

  Widget section(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: panel(orange.withValues(alpha: 0.3)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 10),
          ...children,
        ]),
      );

  Widget action(String label, VoidCallback onTap) =>
      Padding(padding: const EdgeInsets.only(top: 6), child: FilledButton(onPressed: onTap, child: Text(label)));

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('شاشة التحكم'), backgroundColor: bg),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (busy) const LinearProgressIndicator(color: orange),
              section('1. المفتاح (مرة وحدة)', [
                input('token', 'github_pat_...', secret: true),
                action('جرب واحفظ المفتاح', saveToken),
              ]),
              section('2. التيليفونات', [
                action('اختار تيليفون كاين باش تبدلو', pick),
                const SizedBox(height: 10),
                input('brand', 'الماركة (Samsung)'),
                input('model', 'الموديل (A18)'),
                input('level', 'القوة من 1 حتى 5'),
                input('hz', 'الشاشة: a=60 b=90 c=120'),
                input('general', 'General (اختياري)'),
                input('dpi', 'DPI (اختياري)'),
                input('button', 'زر الضرب % (اختياري)'),
                action('زيد / بدل', addPhone),
                action('حيد هاد التيليفون', removePhone),
                action('شوف وصلح phones.txt', () => editFile('phones.txt')),
              ]),
              section('3. التحديث والاستمارة', [
                action('قرا الملف', loadVersion),
                const SizedBox(height: 10),
                input('v_version', 'رقم النسخة (هاد التطبيق: $appVersion)'),
                input('v_form', 'رابط الاستمارة'),
                input('v_url', 'رابط التحميل'),
                input('v_ar', 'الميساج بالعربية'),
                input('v_en', 'Message (English)'),
                input('v_fr', 'Message (français)'),
                action('احفظ', saveVersion),
              ]),
              section('4. حاجات أخرى', [
                const Text('names.txt: كل سطر زخرفة فيها {n}\nmodels.txt: رمز|الماركة|الموديل'),
                action('الزخارف (names.txt)', () => editFile('names.txt')),
                action('رموز الموديلات (models.txt)', () => editFile('models.txt')),
              ]),
            ]),
          ),
        ),
      );
}
