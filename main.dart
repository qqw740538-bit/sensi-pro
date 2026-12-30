import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:image_picker/image_picker.dart';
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

const languages = <String, String>{
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
  'es': 'Español',
  'pt': 'Português',
  'tr': 'Türkçe',
  'id': 'Bahasa Indonesia',
  'hi': 'हिन्दी',
  'ru': 'Русский',
  'de': 'Deutsch',
  'it': 'Italiano',
  'vi': 'Tiếng Việt',
  'th': 'ไทย',
};
const flags = <String, String>{
  'ar': '🇸🇦', 'en': '🇬🇧', 'fr': '🇫🇷', 'es': '🇪🇸', 'pt': '🇧🇷', 'tr': '🇹🇷', 'id': '🇮🇩',
  'hi': '🇮🇳', 'ru': '🇷🇺', 'de': '🇩🇪', 'it': '🇮🇹', 'vi': '🇻🇳', 'th': '🇹🇭',
};
final lang = ValueNotifier<String>('ar');

// الترتيب: العربية، الإنجليزية، الفرنسية
const texts = <String, List<String>>{
  'contact': ['تواصل معنا', 'Contact us', 'Nous contacter'],
  'chat_hint': ['اكتب رسالتك...', 'Write your message...', 'Écrivez votre message...'],
  'chat_empty': ['ابدأ المحادثة: اطلب هاتفاً أو أبلغ عن مشكلة.', 'Say hello, request a phone or report a problem.', 'Dites bonjour, demandez un téléphone ou signalez un problème.'],
  'chat_off': ['المحادثة غير متاحة حالياً.', 'Chat is unavailable right now.', 'Le chat est indisponible pour le moment.'],
  'send': ['إرسال', 'Send', 'Envoyer'],
  'rate_q': ['هل ناسبتك هذه الحساسية؟', 'Did this sensitivity suit you?', 'Cette sensibilité vous a-t-elle convenu ?'],
  'rate_yes': ['ناسبتني', 'It suits me', 'Elle me convient'],
  'rate_no': ['لم تناسبني', 'Not for me', 'Pas pour moi'],
  'rate_stat': ['%p% قالوا إنها ناسبتهم (%c تقييم)', '%p% say it suits them (%c votes)', '%p% disent qu\'elle convient (%c votes)'],
  'rate_thanks': ['شكراً على تقييمك', 'Thanks for your feedback', 'Merci pour votre avis'],
  'settings': ['الإعدادات', 'Settings', 'Paramètres'],
  'sound': ['الأصوات', 'Sounds', 'Sons'],
  'haptics': ['الاهتزاز', 'Vibration', 'Vibration'],
  'notif': ['إشعار نصيحة اليوم', 'Daily tip notification', 'Notification de l\'astuce du jour'],
  'tip_notif': ['افتح التطبيق لتعرف نصيحة اليوم', 'Open the app to see today\'s tip', 'Ouvrez l\'application pour l\'astuce du jour'],
  'backup': ['نسخة احتياطية', 'Backup', 'Sauvegarde'],
  'backup_make': ['نسخ رمز النسخة الاحتياطية', 'Copy backup code', 'Copier le code de sauvegarde'],
  'backup_restore': ['استرجاع من رمز', 'Restore from code', 'Restaurer depuis un code'],
  'backup_hint': ['الصق الرمز هنا', 'Paste the code here', 'Collez le code ici'],
  'backup_info': ['انسخ الرمز واحتفظ به. الصقه في هاتف جديد للاسترجاع.', 'Copy the code and keep it. Paste it on a new phone to restore.', 'Copiez le code et gardez-le. Collez-le sur un nouveau téléphone pour restaurer.'],
  'backup_done': ['تم الاسترجاع ✅', 'Restored ✅', 'Restauré ✅'],
  'ping': ['فحص الإنترنت', 'Internet test', 'Test internet'],
  'ping_run': ['ابدأ الفحص', 'Start test', 'Lancer le test'],
  'ping_great': ['ممتاز للعب', 'Great for gaming', 'Excellent pour jouer'],
  'ping_ok': ['مقبول للعب', 'Playable', 'Jouable'],
  'ping_bad': ['اتصال ضعيف', 'Weak connection', 'Connexion faible'],
  'ping_fail': ['فشل الفحص، تحقق من الاتصال.', 'Test failed. Check your connection.', 'Échec du test. Vérifiez la connexion.'],
  'ping_note': ['فحص تقريبي وليس خادم اللعبة.', 'Approximate test, not the game server.', 'Test approximatif, pas le serveur du jeu.'],
  'check': ['فحص الهاتف', 'Phone check', 'Vérifier le téléphone'],
  'chk_ram': ['الذاكرة الفارغة', 'Free memory', 'Mémoire libre'],
  'chk_storage': ['المساحة الفارغة', 'Free storage', 'Stockage libre'],
  'chk_battery': ['البطارية', 'Battery', 'Batterie'],
  'chk_temp': ['الحرارة', 'Temperature', 'Température'],
  'chk_na': ['غير متاح', 'Not available', 'Indisponible'],
  'adv_ram': ['الذاكرة قليلة: أغلق تطبيقات الخلفية قبل اللعب.', 'Memory is low: close background apps before playing.', 'Mémoire faible : fermez les applications en arrière-plan avant de jouer.'],
  'adv_hot': ['الهاتف ساخن: خذ استراحة ولا تلعب أثناء الشحن.', 'The phone is hot: take a break and avoid charging while playing.', 'Le téléphone chauffe : faites une pause et ne jouez pas en charge.'],
  'adv_storage': ['المساحة شبه ممتلئة: حرّر بعض المساحة.', 'Storage is almost full: free some space.', 'Stockage presque plein : libérez de l\'espace.'],
  'adv_ok': ['هاتفك مناسب للعب.', 'Your phone looks fine for gaming.', 'Votre téléphone convient pour jouer.'],
  'unlock': ['شاهد إعلاناً لفتح الزخارف الحصرية', 'Watch an ad to unlock exclusive styles', 'Regardez une pub pour débloquer les styles exclusifs'],
  'premium': ['زخارف حصرية', 'Exclusive styles', 'Styles exclusifs'],
  'shared': ['عدد المشاركات', 'Shares', 'Partages'],
  'adm_title': ['شاشة التحكم', 'Control panel', 'Panneau de contrôle'],
  'adm_inbox': ['الرسائل', 'Messages', 'Messages'],
  'adm_stats': ['الإحصائيات', 'Statistics', 'Statistiques'],
  'adm_token': ['1. مفتاح GitHub (مرة واحدة)', '1. GitHub token (once)', '1. Jeton GitHub (une fois)'],
  'adm_token_save': ['تجربة المفتاح وحفظه', 'Test and save token', 'Tester et enregistrer le jeton'],
  'adm_phones': ['2. الهواتف', '2. Phones', '2. Téléphones'],
  'adm_pick': ['اختيار هاتف موجود لتعديله', 'Pick an existing phone to edit', 'Choisir un téléphone à modifier'],
  'adm_brand': ['العلامة (Samsung)', 'Brand (Samsung)', 'Marque (Samsung)'],
  'adm_model': ['الطراز (A18)', 'Model (A18)', 'Modèle (A18)'],
  'adm_level': ['القوة من 1 إلى 5', 'Power from 1 to 5', 'Puissance de 1 à 5'],
  'adm_hz': ['الشاشة: a=60 b=90 c=120', 'Screen: a=60 b=90 c=120', 'Écran : a=60 b=90 c=120'],
  'adm_general': ['General (اختياري)', 'General (optional)', 'General (facultatif)'],
  'adm_dpi': ['DPI (اختياري)', 'DPI (optional)', 'DPI (facultatif)'],
  'adm_btn': ['حجم زر الإطلاق % (اختياري)', 'Fire button % (optional)', 'Bouton de tir % (facultatif)'],
  'adm_add': ['إضافة / تعديل', 'Add / edit', 'Ajouter / modifier'],
  'adm_remove': ['حذف هذا الهاتف', 'Remove this phone', 'Supprimer ce téléphone'],
  'adm_edit_file': ['تعديل الملف مباشرة', 'Edit the file directly', 'Modifier le fichier'],
  'adm_update': ['3. التحديث والإعدادات', '3. Update and settings', '3. Mise à jour et réglages'],
  'adm_read': ['قراءة الملف', 'Read the file', 'Lire le fichier'],
  'adm_ver': ['رقم النسخة (هذا التطبيق: %n)', 'Version number (this app: %n)', 'Numéro de version (cette app : %n)'],
  'adm_form': ['رابط الاستمارة (اختياري)', 'Form link (optional)', 'Lien du formulaire (facultatif)'],
  'adm_url': ['رابط التحميل', 'Download link', 'Lien de téléchargement'],
  'adm_msg_ar': ['رسالة التحديث بالعربية', 'Update message (Arabic)', 'Message de mise à jour (arabe)'],
  'adm_msg_en': ['رسالة التحديث بالإنجليزية', 'Update message (English)', 'Message de mise à jour (anglais)'],
  'adm_msg_fr': ['رسالة التحديث بالفرنسية', 'Update message (French)', 'Message de mise à jour (français)'],
  'adm_fb_key': ['Firebase API key', 'Firebase API key', 'Firebase API key'],
  'adm_fb_project': ['Firebase Project ID', 'Firebase Project ID', 'Firebase Project ID'],
  'adm_save': ['حفظ', 'Save', 'Enregistrer'],
  'adm_firebase': ['4. المحادثة والإحصائيات (Firebase)', '4. Chat and stats (Firebase)', '4. Chat et statistiques (Firebase)'],
  'adm_uid': ['معرّفك', 'Your ID', 'Votre identifiant'],
  'adm_rules': ['نسخ قواعد Firestore', 'Copy Firestore rules', 'Copier les règles Firestore'],
  'adm_copied': ['تم النسخ ✅', 'Copied ✅', 'Copié ✅'],
  'adm_saved': ['تم الحفظ ✅ (يراه الناس بعد دقائق)', 'Saved ✅ (visible to everyone in a few minutes)', 'Enregistré ✅ (visible dans quelques minutes)'],
  'adm_need_token': ['الصق المفتاح أولاً', 'Paste the token first', 'Collez d\'abord le jeton'],
  'adm_files': ['5. ملفات أخرى', '5. Other files', '5. Autres fichiers'],
  'adm_code_new': ['اختر رمزاً سرياً جديداً', 'Choose a new secret code', 'Choisissez un nouveau code secret'],
  'adm_code_enter': ['أدخل الرمز السري', 'Enter the secret code', 'Entrez le code secret'],
  'adm_enter': ['دخول', 'Enter', 'Entrer'],
  'adm_code_wrong': ['الرمز غير صحيح', 'Wrong code', 'Code incorrect'],
  'adm_code_short': ['الرمز 4 أحرف على الأقل', 'At least 4 characters', 'Au moins 4 caractères'],
  'adm_warn_title': ['تنبيه ⚠️', 'Warning ⚠️', 'Attention ⚠️'],
  'adm_warn_body': ['سيُغلق التطبيق على من لديه نسخة أقدم حتى يثبّت الجديد. هل النسخة الجديدة جاهزة والرابط يعمل؟', 'Everyone on an older version will be blocked until they update. Is the new build ready and the link working?', 'Les anciennes versions seront bloquées jusqu\'à la mise à jour. La nouvelle version est-elle prête et le lien fonctionne-t-il ?'],
  'adm_yes': ['نعم', 'Yes', 'Oui'],
  'adm_no': ['لا', 'No', 'Non'],
  'adm_views': ['مشاهدات', 'Views', 'Vues'],
  'adm_votes': ['تقييمات', 'Votes', 'Votes'],
  'adm_no_data': ['لا توجد بيانات بعد', 'No data yet', 'Pas encore de données'],
  'st_views': ['المشاهدات', 'Views', 'Vues'],
  'st_yes': ['يناسبني', 'Suits me', 'Me convient'],
  'st_no': ['لا يناسبني', 'Not for me', 'Pas pour moi'],
  'st_phones': ['هواتف', 'Phones', 'Téléphones'],
  'st_rate': ['نسبة الرضا', 'Satisfaction', 'Satisfaction'],
  'st_none': ['لا تقييمات بعد', 'No ratings yet', 'Pas encore de notes'],
  'notif_new': ['رسالة جديدة', 'New message', 'Nouveau message'],
  'notif_title': ['فعّل الإشعارات', 'Enable notifications', 'Activez les notifications'],
  'notif_body': ['الإشعارات مطفأة. فعّلها لتصلك الرسائل والنصائح.', 'Notifications are off. Turn them on to receive messages and tips.', 'Les notifications sont désactivées. Activez-les pour recevoir messages et conseils.'],
  'notif_open': ['فتح الإعدادات', 'Open settings', 'Ouvrir les réglages'],
  'names_lock': ['شاهد إعلاناً طويلاً لفتح أكثر من 200 زخرفة', 'Watch a long ad to unlock 200+ styles', 'Regardez une longue pub pour débloquer 200+ styles'],
  'st_review': ['هواتف تحتاج مراجعة', 'Phones to review', 'Téléphones à revoir'],
  'compare': ['مقارنة هاتفين', 'Compare two phones', 'Comparer deux téléphones'],
  'compare_pick': ['اختر هاتفاً', 'Choose a phone', 'Choisir un téléphone'],
  'compare_hint': ['اختر هاتفين لترى الفرق بينهما.', 'Choose two phones to see the difference.', 'Choisissez deux téléphones pour voir la différence.'],
  'nc_title': ['لا يوجد اتصال بالإنترنت', 'No internet connection', 'Pas de connexion internet'],
  'nc_hint': ['تحقق من الشبكة ثم أعد فتح الصفحة.', 'Check your network, then reopen this page.', 'Vérifiez le réseau puis rouvrez la page.'],
  'adv_title': ['إعدادات متقدمة حسب أسلوب اللعب', 'Advanced settings by play style', 'Réglages avancés selon le style'],
  'adv_balanced': ['متوازن', 'Balanced', 'Équilibré'],
  'adv_close': ['قتال قريب', 'Close combat', 'Combat rapproché'],
  'adv_sniper': ['قنص بعيد', 'Long range', 'Longue portée'],
  'adv_unlock': ['شاهد إعلاناً لفتحها', 'Watch an ad to unlock', 'Regardez une pub pour débloquer'],
  'adv_open': ['مفتوحة لمدة 30 دقيقة', 'Unlocked for 30 minutes', 'Débloqué pour 30 minutes'],
  'w1_t': ['اختر هاتفك', 'Pick your phone', 'Choisissez votre téléphone'],
  'w1_d': ['ابحث عن هاتفك بين أكثر من 1200 هاتف.', 'Find your phone among more than 1200 models.', 'Trouvez votre téléphone parmi plus de 1200 modèles.'],
  'w2_t': ['انسخ الحساسية', 'Copy the sensitivity', 'Copiez la sensibilité'],
  'w2_d': ['ضع القيم في إعدادات Free Fire وعدّلها حسب لعبك.', 'Enter the values in Free Fire settings and adjust them to your play.', 'Saisissez les valeurs dans Free Fire et ajustez-les à votre jeu.'],
  'w3_t': ['قيّم وشارك', 'Rate and share', 'Notez et partagez'],
  'w3_d': ['قيّم النتيجة وراسلنا وشارك التطبيق مع أصدقائك.', 'Rate the result, chat with us and share the app with friends.', 'Notez le résultat, écrivez-nous et partagez l\'application.'],
  'w_next': ['التالي', 'Next', 'Suivant'],
  'w_skip': ['تخطي', 'Skip', 'Passer'],
  'w_start': ['أوافق وأبدأ', 'I agree, start', 'J\'accepte, commencer'],
  'w_note': ['بالضغط على الزر فإنك توافق على الشروط وسياسة الخصوصية.', 'By tapping the button you agree to the Terms and the Privacy Policy.', 'En appuyant sur le bouton, vous acceptez les conditions et la politique de confidentialité.'],
  'w_terms': ['شروط الاستخدام', 'Terms of Use', 'Conditions d\'utilisation'],
  'w_privacy': ['سياسة الخصوصية', 'Privacy Policy', 'Politique de confidentialité'],
  'legal_terms': ['شروط الاستخدام\n\n1. Sensi X تطبيق مستقل غير رسمي، وليس تابعاً لشركة Garena ولا لـ Free Fire. Free Fire علامة تجارية لأصحابها.\n2. القيم المعروضة اقتراحات للبداية، والنتيجة تختلف من لاعب لآخر ومن هاتف لآخر. استعمالها على مسؤوليتك.\n3. يعرض التطبيق إعلانات. بعض الميزات تُفتح بمشاهدة إعلان اختيارياً.\n4. لا تسئ استعمال المحادثة (لا إزعاج ولا محتوى مسيء).\n5. قد نغيّر الميزات أو نوقفها في أي وقت، ولا نضمن عمل التطبيق دون انقطاع.\n6. باستمرارك في الاستعمال فأنت توافق على هذه الشروط وعلى سياسة الخصوصية.', 'Terms of Use\n\n1. Sensi X is an independent, unofficial app. It is not affiliated with Garena or Free Fire. Free Fire is a trademark of its owners.\n2. The values shown are starting suggestions. Results vary between players and phones. You use them at your own risk.\n3. The app shows ads. Some features can be unlocked by optionally watching an ad.\n4. Do not abuse the chat (no harassment or offensive content).\n5. We may change or remove features at any time, and we do not guarantee uninterrupted service.\n6. By continuing to use the app you agree to these terms and to the Privacy Policy.', 'Conditions d\'utilisation\n\n1. Sensi X est une application indépendante et non officielle. Elle n\'est liée ni à Garena ni à Free Fire. Free Fire est une marque de ses propriétaires.\n2. Les valeurs affichées sont des suggestions de départ. Les résultats varient selon les joueurs et les téléphones. Vous les utilisez à vos risques.\n3. L\'application affiche des publicités. Certaines fonctions se débloquent en regardant une publicité, de façon facultative.\n4. N\'abusez pas du chat (ni harcèlement ni contenu offensant).\n5. Nous pouvons modifier ou retirer des fonctions à tout moment et ne garantissons pas un service sans interruption.\n6. En continuant à utiliser l\'application, vous acceptez ces conditions et la politique de confidentialité.'],
  'legal_privacy': ['سياسة الخصوصية\n\nما الذي نجمعه\n• معرّف مجهول يُنشأ عبر Firebase عند استعمال المحادثة أو التقييم. لا نطلب اسمك ولا بريدك ولا رقم هاتفك.\n• الرسائل التي ترسلها في المحادثة، وطراز هاتفك إن أرسلته في طلب.\n• تقييماتك (يناسبني / لا يناسبني) وعدد مشاهدات الهواتف، دون ربطها بهويتك.\n• الإعلانات: قد تستعمل Google AdMob معرّف الإعلانات في جهازك لعرض الإعلانات، وقد تكون مخصصة حسب إعدادات جهازك ومنطقتك.\n\nما يبقى في جهازك فقط\nاللغة والمفضلة والإعدادات ورمز النسخ الاحتياطي.\n\nالمشاركة\nلا نبيع بياناتك. تعالج Google (Firebase وAdMob) البيانات وفق سياساتها الخاصة.\n\nالأطفال\nالتطبيق غير موجه للأطفال دون 13 سنة.\n\nالحذف والتواصل\nلطلب حذف بيانات محادثتك أو لأي سؤال، راسلنا من داخل التطبيق: الأدوات ثم تواصل معنا.\n\nالتغييرات\nقد نحدّث هذه السياسة، وتظهر النسخة الأحدث داخل التطبيق.', 'Privacy Policy\n\nWhat we collect\n• An anonymous ID created through Firebase when you use chat or ratings. We do not ask for your name, email or phone number.\n• Messages you send in the chat, and your phone model if you include it in a request.\n• Your ratings (suits me / not for me) and phone view counts, not linked to your identity.\n• Ads: Google AdMob may use your device advertising ID to show ads, which may be personalized depending on your device settings and region.\n\nWhat stays on your device only\nLanguage, favorites, settings and your backup code.\n\nSharing\nWe do not sell your data. Google (Firebase and AdMob) processes data under its own policies.\n\nChildren\nThe app is not directed to children under 13.\n\nDeletion and contact\nTo ask for deletion of your chat data, or for any question, message us inside the app: Tools, then Contact us.\n\nChanges\nWe may update this policy. The latest version is always shown inside the app.', 'Politique de confidentialité\n\nCe que nous collectons\n• Un identifiant anonyme créé via Firebase lorsque vous utilisez le chat ou les notes. Nous ne demandons ni votre nom, ni votre e-mail, ni votre numéro.\n• Les messages envoyés dans le chat, et le modèle de votre téléphone si vous l\'indiquez dans une demande.\n• Vos notes (me convient / pas pour moi) et le nombre de vues des téléphones, sans lien avec votre identité.\n• Publicités : Google AdMob peut utiliser l\'identifiant publicitaire de votre appareil, éventuellement pour des annonces personnalisées selon vos réglages et votre région.\n\nCe qui reste uniquement sur votre appareil\nLa langue, les favoris, les réglages et votre code de sauvegarde.\n\nPartage\nNous ne vendons pas vos données. Google (Firebase et AdMob) traite les données selon ses propres politiques.\n\nEnfants\nL\'application ne s\'adresse pas aux enfants de moins de 13 ans.\n\nSuppression et contact\nPour demander la suppression de vos données de chat ou pour toute question, écrivez-nous dans l\'application : Outils, puis Nous contacter.\n\nModifications\nNous pouvons mettre à jour cette politique. La dernière version est toujours affichée dans l\'application.'],
  'adm_preview': ['عرض الإعدادات المحسوبة', 'Preview computed settings', 'Aperçu des réglages'],
  'adm_reply': ['اكتب ردك...', 'Write your reply...', 'Écrivez votre réponse...'],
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
  'share_msg': ['جرّب تطبيق Sensi X لضبط حساسية فري فاير', 'Try Sensi X for Free Fire sensitivity settings', 'Essayez Sensi X pour la sensibilité Free Fire'],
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
  'sec_basics': ['الأساسيات', 'Basics', 'Essentiels'],
  'sec_tools': ['أدوات', 'Tools', 'Outils'],
  'sec_account': ['حسابي', 'My account', 'Mon compte'],
  'f_pick_img': ['اختر صورة من المعرض', 'Pick image from gallery', 'Choisir une image'],
  'adm_uploading': ['جارٍ رفع الصورة...', 'Uploading image...', 'Téléversement...'],
  'adm_translating': ['جارٍ الحفظ والترجمة...', 'Saving and translating...', 'Enregistrement et traduction...'],
  'need_net': ['هذه الميزة تحتاج اتصالاً بالإنترنت. شغّل الإنترنت وحاول مرة أخرى.', 'This feature needs an internet connection. Turn it on and try again.', 'Cette fonction nécessite une connexion Internet. Activez-la et réessayez.'],
  'pick_color': ['اختر اللون', 'Pick a color', 'Choisir une couleur'],
  'color_default': ['الافتراضي', 'Default', 'Par défaut'],
  'sub_pay': ['ادفع', 'Pay', 'Payer'],
  'al_s': ['البداية', 'Start', 'Début'],
  'al_c': ['الوسط', 'Center', 'Centre'],
  'al_e': ['النهاية', 'End', 'Fin'],
  'f_title': ['العنوان', 'Title', 'Titre'],
  'f_text': ['النص', 'Text', 'Texte'],
  'f_color': ['اللون', 'Color', 'Couleur'],
  'f_size': ['الحجم', 'Size', 'Taille'],
  'f_height': ['الارتفاع', 'Height', 'Hauteur'],
  'f_badge': ['شارة (مثل: الأوفر)', 'Badge (e.g. Best value)', 'Badge (ex. Le plus avantageux)'],
  'f_plan_name': ['اسم الخطة (مثل: 7 أيام)', 'Plan name (e.g. 7 days)', 'Nom de l\'offre (ex. 7 jours)'],
  'f_end': ['ينتهي العرض', 'Offer ends', 'Fin de l\'offre'],
  'f_pick_end': ['اختر التاريخ والوقت', 'Pick date and time', 'Choisir la date et l\'heure'],
  'f_img': ['رابط الصورة', 'Image link', 'Lien de l\'image'],
  'blk_heading': ['عنوان', 'Heading', 'Titre'],
  'blk_text': ['نص', 'Text', 'Texte'],
  'blk_link': ['زر رابط', 'Link button', 'Bouton lien'],
  'blk_card': ['بطاقة', 'Card', 'Carte'],
  'blk_banner': ['بانر ملوّن', 'Color banner', 'Bannière'],
  'blk_plan': ['خطة اشتراك', 'Subscription plan', 'Offre d\'abonnement'],
  'blk_offer': ['عرض بعدّاد تنازلي', 'Countdown offer', 'Offre à compte à rebours'],
  'blk_image': ['صورة', 'Image', 'Image'],
  'blk_space': ['مسافة فارغة', 'Empty space', 'Espace vide'],
  'blk_d_heading': ['عنوان كبير بلون وحجم تختارهما', 'Big title with your color and size', 'Grand titre'],
  'blk_d_text': ['فقرة نص عادية', 'Plain paragraph', 'Paragraphe simple'],
  'blk_d_link': ['زر يفتح رابطاً', 'Button that opens a link', 'Bouton qui ouvre un lien'],
  'blk_d_card': ['بطاقة بإطار ملوّن وعنوان ونص', 'Bordered card with title and text', 'Carte avec cadre coloré'],
  'blk_d_banner': ['شريط ملوّن لإعلان مهم', 'Colored bar for an announcement', 'Bandeau coloré'],
  'blk_d_plan': ['بطاقة خطة بالاسم والسعر وزر الدفع', 'Plan card with name, price and pay button', 'Carte d\'offre avec prix et bouton'],
  'blk_d_offer': ['عرض محدود الوقت بعدّاد حي', 'Limited-time offer with live countdown', 'Offre limitée avec compte à rebours'],
  'blk_d_image': ['صورة من رابط', 'Image from a link', 'Image depuis un lien'],
  'blk_d_space': ['فراغ بين القطع', 'Space between pieces', 'Espace entre les éléments'],
  'adm_add_piece': ['إضافة قطعة', 'Add a piece', 'Ajouter un élément'],
  'adm_publish': ['نشر للجميع', 'Publish to everyone', 'Publier pour tous'],
  'adm_draft_btn': ['حفظ مسودة', 'Save draft', 'Enregistrer le brouillon'],
  'adm_draft_saved': ['تم حفظ المسودة ✅', 'Draft saved ✅', 'Brouillon enregistré ✅'],
  'adm_draft_ask': ['لديك مسودة غير منشورة. هل تسترجعها؟', 'You have an unpublished draft. Restore it?', 'Vous avez un brouillon non publié. Le restaurer ?'],
  'adm_history': ['النسخ السابقة', 'Previous versions', 'Versions précédentes'],
  'adm_restore_q': ['العودة لهذه النسخة؟ (سيتم نشرها للجميع)', 'Go back to this version? (it will be published to everyone)', 'Revenir à cette version ? (elle sera publiée pour tous)'],
  'adm_no_history': ['لا توجد نسخ سابقة بعد', 'No previous versions yet', 'Pas encore de versions précédentes'],
  'adm_restored': ['تمت العودة للنسخة السابقة ✅', 'Restored ✅', 'Version restaurée ✅'],
  'adm_page_visitor': ['صفحة الزوار (قبل الاشتراك)', 'Visitors page (before subscribing)', 'Page visiteurs (avant abonnement)'],
  'adm_page_active': ['صفحة المشتركين', 'Subscribers page', 'Page abonnés'],
  'adm_page_hint': ['إن تُركت فارغة يرى المشترك الصفحة العادية.', 'If left empty, subscribers see the normal page.', 'Si vide, les abonnés voient la page normale.'],
  'sub_noname': ['(بلا اسم، يراه المدير فقط)', '(no name, only you can see it)', '(sans nom, visible par vous seul)'],
  'sub_active': ['اشتراكك مفعّل ✅', 'Your subscription is active ✅', 'Abonnement actif ✅'],
  'sub_until': ['ينتهي في', 'Ends on', 'Se termine le'],
  'sub_want': ['اشتراك / دفعت', 'Subscribe / I paid', 'S\'abonner / J\'ai payé'],
  'sub_msg': ['أريد الاشتراك. هذا إثبات الدفع:', 'I want to subscribe. Proof of payment:', 'Je veux m\'abonner. Preuve de paiement :'],
  'sub_code': ['أدخل الكود', 'Enter your code', 'Entrez votre code'],
  'sub_activate': ['تفعيل', 'Activate', 'Activer'],
  'sub_ok': ['تم التفعيل ✅', 'Activated ✅', 'Activé ✅'],
  'sub_bad': ['الكود غير صحيح', 'Wrong code', 'Code incorrect'],
  'sub_used': ['هذا الكود مستعمل من قبل', 'This code was already used', 'Ce code a déjà été utilisé'],
  'sub_expired': ['انتهت صلاحية الكود', 'This code has expired', 'Ce code a expiré'],
  'sub_price': ['السعر', 'Price', 'Prix'],
  'sub_copy': ['نسخ', 'Copy', 'Copier'],
  'sub_preview': ['معاينة', 'Preview', 'Aperçu'],
  'adm_sub': ['⭐ الاشتراك (الاسم والصفحة والسعر)', '⭐ Subscription (name, page, price)', '⭐ Abonnement (nom, page, prix)'],
  'adm_sub_open': ['فتح محرر الاشتراك', 'Open subscription editor', 'Ouvrir l\'éditeur d\'abonnement'],
  'adm_sub_title': ['اسم الزر (فارغ = مخفي عن الناس)', 'Button name (empty = hidden from users)', 'Nom du bouton (vide = masqué)'],
  'adm_sub_days': ['عدد أيام الاشتراك', 'Subscription days', 'Jours d\'abonnement'],
  'adm_sub_prefix': ['بداية الكود (مثل SX)', 'Code prefix (e.g. SX)', 'Début du code (ex. SX)'],
  'adm_sub_color': ['لون الزر', 'Button color', 'Couleur du bouton'],
  'adm_sub_prices': ['الأسعار: سطر لكل بلد مثل MA=50 درهم، وسطر default=\$5', 'Prices: one line per country like MA=50 MAD, plus a line default=\$5', 'Prix : une ligne par pays comme MA=50 MAD, plus une ligne default=\$5'],
  'adm_sub_add': ['إضافة:', 'Add:', 'Ajouter :'],
  'adm_sub_h': ['عنوان', 'Heading', 'Titre'],
  'adm_sub_t': ['نص', 'Text', 'Texte'],
  'adm_sub_l': ['زر رابط', 'Link button', 'Bouton lien'],
  'adm_sub_label': ['النص على الزر', 'Button label', 'Texte du bouton'],
  'adm_gen_code': ['إنشاء كود اشتراك', 'Create subscription code', 'Créer un code d\'abonnement'],
  'adm_code_fail': ['تعذر إنشاء الكود. حدّث قواعد Firestore ثم أعد المحاولة.', 'Could not create the code. Update the Firestore rules and retry.', 'Impossible de créer le code. Mettez à jour les règles Firestore.'],
};

const more = <String, Map<String, String>>{
  'es': {
    'subtitle': 'Sensibilidad y DPI para tu teléfono',
    'phones': 'Teléfonos',
    'favorites': 'Favoritos',
    'tools': 'Herramientas',
    'custom': 'Personalizado',
    'about': 'Acerca de',
    'ok': 'Aceptar',
    'hint': 'Ejemplo: a12 o note 11',
    'all': 'Todos',
    'count': 'Teléfonos encontrados',
    'eco': 'Gama de entrada',
    'mid': 'Gama media',
    'high': 'Gama alta',
    'refresh': 'Frecuencia de pantalla',
    'style': 'Estilo de juego',
    'onetap': 'Un toque',
    'spray': 'Ráfaga SMG',
    'balanced': 'Equilibrado',
    'generate': 'Generar',
    'button': 'Tamaño del botón de disparo',
    'copy': 'Copiar ajustes',
    'copied': 'Copiado ✅',
    'share': 'Compartir en WhatsApp',
    'image': 'Compartir como imagen',
    'new_version': 'Nueva versión disponible',
    'update_now': 'Actualizar ahora',
    'estimate': 'Estimación para mi teléfono',
    'choose': 'Elegir mi teléfono',
    'share_app': 'Comparte la app con amigos',
    'share_msg': 'Prueba Sensi X para la sensibilidad de Free Fire',
    'adj_title': '¿Cómo se siente?',
    'too_fast': 'Muy rápida',
    'too_heavy': 'Muy pesada',
    'reset': 'Restablecer',
    'adj_state': 'Cambio actual',
    'gfx': 'Gráficos sugeridos',
    'gfx_q': 'Gráficos',
    'gfx_fps': 'FPS altos',
    'gfx_shadow': 'Sombras',
    'gfx_off': 'Apagado',
    'gfx_opt': 'Opcional',
    'detect': 'Detectar mi teléfono',
    'names': 'Estilos de nombre',
    'name_hint': 'Escribe tu nombre',
    'guide': 'Guía ilustrada',
    'update': 'Actualizar',
    'later': 'Ahora no',
    'watch': 'Ver anuncio',
    'ad_text': 'Mira un anuncio corto para ver los ajustes',
    'version': 'Versión',
    'phones_total': 'Teléfonos',
    'langs': 'Idiomas',
    'system': 'Tipo de teléfono',
    'size': 'Tamaño de pantalla',
    'small': 'Pequeña',
    'medium': 'Mediana',
    'large': 'Grande',
    'tip': 'Consejo del día',
    'random': 'Nombre aleatorio 🎲',
    'styles': 'Estilos',
    'noDpi': 'No necesita DPI',
    'keepDpi': 'Dejar igual',
    'contact': 'Contáctanos',
    'chat_hint': 'Escribe tu mensaje...',
    'send': 'Enviar',
    'rate_q': '¿Te sirvió esta sensibilidad?',
    'rate_yes': 'Me sirve',
    'rate_no': 'No me sirve',
    'rate_stat': 'Al %p% le sirve (%c votos)',
    'rate_thanks': 'Gracias por tu opinión',
    'settings': 'Ajustes',
    'sound': 'Sonidos',
    'haptics': 'Vibración',
    'notif': 'Notificación de consejo diario',
    'tip_notif': 'Abre la app para ver el consejo de hoy',
    'backup': 'Copia de seguridad',
    'backup_make': 'Copiar código de respaldo',
    'backup_restore': 'Restaurar desde código',
    'backup_done': 'Restaurado ✅',
    'ping': 'Prueba de internet',
    'ping_run': 'Iniciar prueba',
    'ping_great': 'Excelente para jugar',
    'ping_ok': 'Jugable',
    'ping_bad': 'Conexión débil',
    'check': 'Revisar teléfono',
    'unlock': 'Mira un anuncio para desbloquear estilos exclusivos',
    'premium': 'Estilos exclusivos',
    'shared': 'Compartidos',
    'report': 'Esta sensibilidad no me sirve',
    'chat_empty': 'Saluda, pide un teléfono o informa de un problema.',
    'chat_off': 'El chat no está disponible ahora.',
    'chk_ram': 'Memoria libre',
    'chk_storage': 'Almacenamiento libre',
    'chk_battery': 'Batería',
    'chk_temp': 'Temperatura',
    'chk_na': 'No disponible',
    'adv_ram': 'Poca memoria: cierra apps en segundo plano antes de jugar.',
    'adv_hot': 'El teléfono está caliente: descansa y no juegues cargando.',
    'adv_storage': 'Almacenamiento casi lleno: libera espacio.',
    'adv_ok': 'Tu teléfono está bien para jugar.',
    'ping_fail': 'La prueba falló. Revisa tu conexión.',
    'ping_note': 'Prueba aproximada, no es el servidor del juego.',
    'backup_hint': 'Pega el código aquí',
    'backup_info': 'Copia el código y guárdalo. Pégalo en un teléfono nuevo para restaurar.',
  },
  'pt': {
    'subtitle': 'Sensibilidade e DPI para o seu celular',
    'phones': 'Celulares',
    'favorites': 'Favoritos',
    'tools': 'Ferramentas',
    'custom': 'Personalizado',
    'about': 'Sobre',
    'ok': 'OK',
    'hint': 'Exemplo: a12 ou note 11',
    'all': 'Todos',
    'count': 'Celulares encontrados',
    'eco': 'Básico',
    'mid': 'Intermediário',
    'high': 'Topo de linha',
    'refresh': 'Taxa de atualização da tela',
    'style': 'Estilo de jogo',
    'onetap': 'Um toque',
    'spray': 'Rajada SMG',
    'balanced': 'Equilibrado',
    'generate': 'Gerar',
    'button': 'Tamanho do botão de tiro',
    'copy': 'Copiar ajustes',
    'copied': 'Copiado ✅',
    'share': 'Compartilhar no WhatsApp',
    'image': 'Compartilhar como imagem',
    'new_version': 'Nova versão disponível',
    'update_now': 'Atualizar agora',
    'estimate': 'Estimativa para meu celular',
    'choose': 'Escolher meu celular',
    'share_app': 'Compartilhe o app com amigos',
    'share_msg': 'Experimente o Sensi X para a sensibilidade do Free Fire',
    'adj_title': 'Como está a sensação?',
    'too_fast': 'Rápida demais',
    'too_heavy': 'Pesada demais',
    'reset': 'Redefinir',
    'adj_state': 'Mudança atual',
    'gfx': 'Gráficos sugeridos',
    'gfx_q': 'Gráficos',
    'gfx_fps': 'FPS alto',
    'gfx_shadow': 'Sombras',
    'gfx_off': 'Desligado',
    'gfx_opt': 'Opcional',
    'detect': 'Detectar meu celular',
    'names': 'Estilos de nome',
    'name_hint': 'Digite seu nome',
    'guide': 'Guia ilustrado',
    'update': 'Atualizar',
    'later': 'Agora não',
    'watch': 'Ver anúncio',
    'ad_text': 'Veja um anúncio curto para ver os ajustes',
    'version': 'Versão',
    'phones_total': 'Celulares',
    'langs': 'Idiomas',
    'system': 'Tipo de celular',
    'size': 'Tamanho da tela',
    'small': 'Pequena',
    'medium': 'Média',
    'large': 'Grande',
    'tip': 'Dica do dia',
    'random': 'Nome aleatório 🎲',
    'styles': 'Estilos',
    'noDpi': 'Não precisa de DPI',
    'keepDpi': 'Deixar como está',
    'contact': 'Fale conosco',
    'chat_hint': 'Escreva sua mensagem...',
    'send': 'Enviar',
    'rate_q': 'Esta sensibilidade serviu para você?',
    'rate_yes': 'Serviu',
    'rate_no': 'Não serviu',
    'rate_stat': '%p% dizem que serviu (%c votos)',
    'rate_thanks': 'Obrigado pela avaliação',
    'settings': 'Configurações',
    'sound': 'Sons',
    'haptics': 'Vibração',
    'notif': 'Notificação da dica diária',
    'tip_notif': 'Abra o app para ver a dica de hoje',
    'backup': 'Backup',
    'backup_make': 'Copiar código de backup',
    'backup_restore': 'Restaurar pelo código',
    'backup_done': 'Restaurado ✅',
    'ping': 'Teste de internet',
    'ping_run': 'Iniciar teste',
    'ping_great': 'Ótimo para jogar',
    'ping_ok': 'Jogável',
    'ping_bad': 'Conexão fraca',
    'check': 'Verificar celular',
    'unlock': 'Veja um anúncio para liberar estilos exclusivos',
    'premium': 'Estilos exclusivos',
    'shared': 'Compartilhamentos',
    'report': 'Esta sensibilidade não serviu',
    'chat_empty': 'Diga olá, peça um celular ou relate um problema.',
    'chat_off': 'O chat está indisponível agora.',
    'chk_ram': 'Memória livre',
    'chk_storage': 'Armazenamento livre',
    'chk_battery': 'Bateria',
    'chk_temp': 'Temperatura',
    'chk_na': 'Indisponível',
    'adv_ram': 'Pouca memória: feche apps em segundo plano antes de jogar.',
    'adv_hot': 'O celular está quente: faça uma pausa e não jogue carregando.',
    'adv_storage': 'Armazenamento quase cheio: libere espaço.',
    'adv_ok': 'Seu celular está bom para jogar.',
    'ping_fail': 'O teste falhou. Verifique sua conexão.',
    'ping_note': 'Teste aproximado, não é o servidor do jogo.',
    'backup_hint': 'Cole o código aqui',
    'backup_info': 'Copie o código e guarde. Cole em um celular novo para restaurar.',
  },
  'tr': {
    'subtitle': 'Telefonunuz için hassasiyet ve DPI',
    'phones': 'Telefonlar',
    'favorites': 'Favoriler',
    'tools': 'Araçlar',
    'custom': 'Özel',
    'about': 'Hakkında',
    'ok': 'Tamam',
    'hint': 'Örnek: a12 veya note 11',
    'all': 'Tümü',
    'count': 'Bulunan telefonlar',
    'eco': 'Giriş seviyesi',
    'mid': 'Orta seviye',
    'high': 'Üst seviye',
    'refresh': 'Ekran yenileme hızı',
    'style': 'Oyun tarzı',
    'onetap': 'Tek dokunuş',
    'spray': 'SMG seri atış',
    'balanced': 'Dengeli',
    'generate': 'Oluştur',
    'button': 'Ateş düğmesi boyutu',
    'copy': 'Ayarları kopyala',
    'copied': 'Kopyalandı ✅',
    'share': 'WhatsApp\'ta paylaş',
    'image': 'Resim olarak paylaş',
    'new_version': 'Yeni sürüm mevcut',
    'update_now': 'Şimdi güncelle',
    'estimate': 'Telefonum için tahmin',
    'choose': 'Telefonumu seç',
    'share_app': 'Uygulamayı arkadaşlarınla paylaş',
    'share_msg': 'Free Fire hassasiyeti için Sensi X\'i dene',
    'adj_title': 'Nasıl hissettiriyor?',
    'too_fast': 'Çok hızlı',
    'too_heavy': 'Çok ağır',
    'reset': 'Sıfırla',
    'adj_state': 'Mevcut değişiklik',
    'gfx': 'Önerilen grafikler',
    'gfx_q': 'Grafikler',
    'gfx_fps': 'Yüksek FPS',
    'gfx_shadow': 'Gölgeler',
    'gfx_off': 'Kapalı',
    'gfx_opt': 'İsteğe bağlı',
    'detect': 'Telefonumu algıla',
    'names': 'İsim stilleri',
    'name_hint': 'Adını yaz',
    'guide': 'Resimli rehber',
    'update': 'Güncelle',
    'later': 'Şimdi değil',
    'watch': 'Reklam izle',
    'ad_text': 'Ayarları görmek için kısa bir reklam izle',
    'version': 'Sürüm',
    'phones_total': 'Telefonlar',
    'langs': 'Diller',
    'system': 'Telefon türü',
    'size': 'Ekran boyutu',
    'small': 'Küçük',
    'medium': 'Orta',
    'large': 'Büyük',
    'tip': 'Günün ipucu',
    'random': 'Rastgele isim 🎲',
    'styles': 'Stiller',
    'noDpi': 'DPI gerekmez',
    'keepDpi': 'Olduğu gibi bırak',
    'contact': 'Bize ulaşın',
    'chat_hint': 'Mesajınızı yazın...',
    'send': 'Gönder',
    'rate_q': 'Bu hassasiyet size uydu mu?',
    'rate_yes': 'Uydu',
    'rate_no': 'Uymadı',
    'rate_stat': '%p% uydu dedi (%c oy)',
    'rate_thanks': 'Geri bildirim için teşekkürler',
    'settings': 'Ayarlar',
    'sound': 'Sesler',
    'haptics': 'Titreşim',
    'notif': 'Günlük ipucu bildirimi',
    'tip_notif': 'Bugünün ipucu için uygulamayı aç',
    'backup': 'Yedek',
    'backup_make': 'Yedek kodunu kopyala',
    'backup_restore': 'Koddan geri yükle',
    'backup_done': 'Geri yüklendi ✅',
    'ping': 'İnternet testi',
    'ping_run': 'Testi başlat',
    'ping_great': 'Oyun için harika',
    'ping_ok': 'Oynanabilir',
    'ping_bad': 'Zayıf bağlantı',
    'check': 'Telefon kontrolü',
    'unlock': 'Özel stilleri açmak için reklam izle',
    'premium': 'Özel stiller',
    'shared': 'Paylaşımlar',
    'report': 'Bu hassasiyet bana uymadı',
    'chat_empty': 'Merhaba de, telefon iste veya sorun bildir.',
    'chat_off': 'Sohbet şu anda kullanılamıyor.',
    'chk_ram': 'Boş bellek',
    'chk_storage': 'Boş depolama',
    'chk_battery': 'Pil',
    'chk_temp': 'Sıcaklık',
    'chk_na': 'Mevcut değil',
    'adv_ram': 'Bellek az: oynamadan önce arka plan uygulamalarını kapat.',
    'adv_hot': 'Telefon sıcak: ara ver ve şarjdayken oynama.',
    'adv_storage': 'Depolama neredeyse dolu: yer aç.',
    'adv_ok': 'Telefonun oyun için uygun görünüyor.',
    'ping_fail': 'Test başarısız. Bağlantını kontrol et.',
    'ping_note': 'Yaklaşık test, oyun sunucusu değil.',
    'backup_hint': 'Kodu buraya yapıştır',
    'backup_info': 'Kodu kopyala ve sakla. Geri yüklemek için yeni telefona yapıştır.',
  },
  'id': {
    'subtitle': 'Sensitivitas dan DPI untuk ponselmu',
    'phones': 'Ponsel',
    'favorites': 'Favorit',
    'tools': 'Alat',
    'custom': 'Kustom',
    'about': 'Tentang',
    'ok': 'OK',
    'hint': 'Contoh: a12 atau note 11',
    'all': 'Semua',
    'count': 'Ponsel ditemukan',
    'eco': 'Entry level',
    'mid': 'Menengah',
    'high': 'Kelas atas',
    'refresh': 'Refresh rate layar',
    'style': 'Gaya bermain',
    'onetap': 'Satu tap',
    'spray': 'Semprot SMG',
    'balanced': 'Seimbang',
    'generate': 'Buat',
    'button': 'Ukuran tombol tembak',
    'copy': 'Salin pengaturan',
    'copied': 'Tersalin ✅',
    'share': 'Bagikan di WhatsApp',
    'image': 'Bagikan sebagai gambar',
    'new_version': 'Versi baru tersedia',
    'update_now': 'Perbarui sekarang',
    'estimate': 'Perkiraan untuk ponselku',
    'choose': 'Pilih ponselku',
    'share_app': 'Bagikan aplikasi ke teman',
    'share_msg': 'Coba Sensi X untuk sensitivitas Free Fire',
    'adj_title': 'Bagaimana rasanya?',
    'too_fast': 'Terlalu cepat',
    'too_heavy': 'Terlalu berat',
    'reset': 'Atur ulang',
    'adj_state': 'Perubahan saat ini',
    'gfx': 'Grafik yang disarankan',
    'gfx_q': 'Grafik',
    'gfx_fps': 'FPS tinggi',
    'gfx_shadow': 'Bayangan',
    'gfx_off': 'Mati',
    'gfx_opt': 'Opsional',
    'detect': 'Deteksi ponselku',
    'names': 'Gaya nama',
    'name_hint': 'Ketik namamu',
    'guide': 'Panduan bergambar',
    'update': 'Perbarui',
    'later': 'Nanti saja',
    'watch': 'Tonton iklan',
    'ad_text': 'Tonton iklan singkat untuk melihat pengaturan',
    'version': 'Versi',
    'phones_total': 'Ponsel',
    'langs': 'Bahasa',
    'system': 'Tipe ponsel',
    'size': 'Ukuran layar',
    'small': 'Kecil',
    'medium': 'Sedang',
    'large': 'Besar',
    'tip': 'Tips hari ini',
    'random': 'Nama acak 🎲',
    'styles': 'Gaya',
    'noDpi': 'Tidak perlu DPI',
    'keepDpi': 'Biarkan',
    'contact': 'Hubungi kami',
    'chat_hint': 'Tulis pesanmu...',
    'send': 'Kirim',
    'rate_q': 'Apakah sensitivitas ini cocok?',
    'rate_yes': 'Cocok',
    'rate_no': 'Tidak cocok',
    'rate_stat': '%p% bilang cocok (%c suara)',
    'rate_thanks': 'Terima kasih atas masukanmu',
    'settings': 'Pengaturan',
    'sound': 'Suara',
    'haptics': 'Getar',
    'notif': 'Notifikasi tips harian',
    'tip_notif': 'Buka aplikasi untuk melihat tips hari ini',
    'backup': 'Cadangan',
    'backup_make': 'Salin kode cadangan',
    'backup_restore': 'Pulihkan dari kode',
    'backup_done': 'Dipulihkan ✅',
    'ping': 'Tes internet',
    'ping_run': 'Mulai tes',
    'ping_great': 'Bagus untuk bermain',
    'ping_ok': 'Masih bisa dimainkan',
    'ping_bad': 'Koneksi lemah',
    'check': 'Cek ponsel',
    'unlock': 'Tonton iklan untuk membuka gaya eksklusif',
    'premium': 'Gaya eksklusif',
    'shared': 'Dibagikan',
    'report': 'Sensitivitas ini tidak cocok',
    'chat_empty': 'Sapa kami, minta ponsel, atau laporkan masalah.',
    'chat_off': 'Obrolan tidak tersedia saat ini.',
    'chk_ram': 'Memori kosong',
    'chk_storage': 'Penyimpanan kosong',
    'chk_battery': 'Baterai',
    'chk_temp': 'Suhu',
    'chk_na': 'Tidak tersedia',
    'adv_ram': 'Memori rendah: tutup aplikasi latar sebelum bermain.',
    'adv_hot': 'Ponsel panas: istirahat dan jangan main sambil mengisi daya.',
    'adv_storage': 'Penyimpanan hampir penuh: kosongkan ruang.',
    'adv_ok': 'Ponselmu cukup baik untuk bermain.',
    'ping_fail': 'Tes gagal. Periksa koneksimu.',
    'ping_note': 'Tes perkiraan, bukan server game.',
    'backup_hint': 'Tempel kode di sini',
    'backup_info': 'Salin kode dan simpan. Tempel di ponsel baru untuk memulihkan.',
  },
  'hi': {
    'subtitle': 'आपके फ़ोन के लिए सेंसिटिविटी और DPI',
    'phones': 'फ़ोन',
    'favorites': 'पसंदीदा',
    'tools': 'टूल्स',
    'custom': 'कस्टम',
    'about': 'जानकारी',
    'ok': 'ठीक है',
    'hint': 'उदाहरण: a12 या note 11',
    'all': 'सभी',
    'count': 'मिले फ़ोन',
    'eco': 'एंट्री लेवल',
    'mid': 'मिड रेंज',
    'high': 'हाई एंड',
    'refresh': 'स्क्रीन रिफ्रेश रेट',
    'style': 'खेलने का तरीका',
    'onetap': 'वन टैप',
    'spray': 'SMG स्प्रे',
    'balanced': 'संतुलित',
    'generate': 'बनाएँ',
    'button': 'फ़ायर बटन का आकार',
    'copy': 'सेटिंग कॉपी करें',
    'copied': 'कॉपी हो गया ✅',
    'share': 'WhatsApp पर शेयर करें',
    'image': 'इमेज के रूप में शेयर करें',
    'new_version': 'नया वर्ज़न उपलब्ध है',
    'update_now': 'अभी अपडेट करें',
    'estimate': 'मेरे फ़ोन का अनुमान',
    'choose': 'मेरा फ़ोन चुनें',
    'share_app': 'दोस्तों के साथ ऐप शेयर करें',
    'share_msg': 'Free Fire सेंसिटिविटी के लिए Sensi X आज़माएँ',
    'adj_title': 'कैसा लग रहा है?',
    'too_fast': 'बहुत तेज़',
    'too_heavy': 'बहुत भारी',
    'reset': 'रीसेट',
    'adj_state': 'मौजूदा बदलाव',
    'gfx': 'सुझाए गए ग्राफ़िक्स',
    'gfx_q': 'ग्राफ़िक्स',
    'gfx_fps': 'हाई FPS',
    'gfx_shadow': 'शैडो',
    'gfx_off': 'बंद',
    'gfx_opt': 'वैकल्पिक',
    'detect': 'मेरा फ़ोन पहचानें',
    'names': 'नाम स्टाइल',
    'name_hint': 'अपना नाम लिखें',
    'guide': 'चित्र गाइड',
    'update': 'अपडेट',
    'later': 'अभी नहीं',
    'watch': 'विज्ञापन देखें',
    'ad_text': 'सेटिंग देखने के लिए छोटा विज्ञापन देखें',
    'version': 'वर्ज़न',
    'phones_total': 'फ़ोन',
    'langs': 'भाषाएँ',
    'system': 'फ़ोन का प्रकार',
    'size': 'स्क्रीन का आकार',
    'small': 'छोटा',
    'medium': 'मध्यम',
    'large': 'बड़ा',
    'tip': 'आज की टिप',
    'random': 'रैंडम नाम 🎲',
    'styles': 'स्टाइल',
    'noDpi': 'DPI की ज़रूरत नहीं',
    'keepDpi': 'जैसा है वैसा रखें',
    'contact': 'हमसे संपर्क करें',
    'chat_hint': 'अपना संदेश लिखें...',
    'send': 'भेजें',
    'rate_q': 'क्या यह सेंसिटिविटी आपके लिए ठीक रही?',
    'rate_yes': 'ठीक रही',
    'rate_no': 'ठीक नहीं रही',
    'rate_stat': '%p% को ठीक लगी (%c वोट)',
    'rate_thanks': 'आपके फ़ीडबैक के लिए धन्यवाद',
    'settings': 'सेटिंग्स',
    'sound': 'आवाज़ें',
    'haptics': 'वाइब्रेशन',
    'notif': 'रोज़ की टिप का नोटिफ़िकेशन',
    'tip_notif': 'आज की टिप देखने के लिए ऐप खोलें',
    'backup': 'बैकअप',
    'backup_make': 'बैकअप कोड कॉपी करें',
    'backup_restore': 'कोड से रिस्टोर करें',
    'backup_done': 'रिस्टोर हो गया ✅',
    'ping': 'इंटरनेट टेस्ट',
    'ping_run': 'टेस्ट शुरू करें',
    'ping_great': 'गेमिंग के लिए बढ़िया',
    'ping_ok': 'खेलने लायक',
    'ping_bad': 'कमज़ोर कनेक्शन',
    'check': 'फ़ोन जाँच',
    'unlock': 'खास स्टाइल खोलने के लिए विज्ञापन देखें',
    'premium': 'खास स्टाइल',
    'shared': 'शेयर',
    'report': 'यह सेंसिटिविटी मेरे लिए ठीक नहीं रही',
    'chat_empty': 'नमस्ते कहें, फ़ोन का अनुरोध करें या समस्या बताएँ।',
    'chat_off': 'चैट अभी उपलब्ध नहीं है।',
    'chk_ram': 'खाली मेमोरी',
    'chk_storage': 'खाली स्टोरेज',
    'chk_battery': 'बैटरी',
    'chk_temp': 'तापमान',
    'chk_na': 'उपलब्ध नहीं',
    'adv_ram': 'मेमोरी कम है: खेलने से पहले बैकग्राउंड ऐप बंद करें।',
    'adv_hot': 'फ़ोन गर्म है: ब्रेक लें और चार्जिंग में न खेलें।',
    'adv_storage': 'स्टोरेज लगभग भरा है: जगह खाली करें।',
    'adv_ok': 'आपका फ़ोन गेमिंग के लिए ठीक है।',
    'ping_fail': 'टेस्ट विफल रहा। कनेक्शन जाँचें।',
    'ping_note': 'अनुमानित टेस्ट, गेम सर्वर नहीं।',
    'backup_hint': 'कोड यहाँ पेस्ट करें',
    'backup_info': 'कोड कॉपी करके रखें। रिस्टोर के लिए नए फ़ोन में पेस्ट करें।',
  },
  'ru': {
    'subtitle': 'Чувствительность и DPI для вашего телефона',
    'phones': 'Телефоны',
    'favorites': 'Избранное',
    'tools': 'Инструменты',
    'custom': 'Свои настройки',
    'about': 'О приложении',
    'ok': 'ОК',
    'hint': 'Пример: a12 или note 11',
    'all': 'Все',
    'count': 'Найдено телефонов',
    'eco': 'Бюджетный',
    'mid': 'Средний',
    'high': 'Флагман',
    'refresh': 'Частота обновления экрана',
    'style': 'Стиль игры',
    'onetap': 'Один тап',
    'spray': 'Очередь SMG',
    'balanced': 'Сбалансированный',
    'generate': 'Создать',
    'button': 'Размер кнопки огня',
    'copy': 'Копировать настройки',
    'copied': 'Скопировано ✅',
    'share': 'Поделиться в WhatsApp',
    'image': 'Поделиться картинкой',
    'new_version': 'Доступна новая версия',
    'update_now': 'Обновить сейчас',
    'estimate': 'Оценка для моего телефона',
    'choose': 'Выбрать мой телефон',
    'share_app': 'Поделитесь приложением с друзьями',
    'share_msg': 'Попробуйте Sensi X для чувствительности Free Fire',
    'adj_title': 'Как ощущается?',
    'too_fast': 'Слишком быстро',
    'too_heavy': 'Слишком тяжело',
    'reset': 'Сбросить',
    'adj_state': 'Текущее изменение',
    'gfx': 'Рекомендуемая графика',
    'gfx_q': 'Графика',
    'gfx_fps': 'Высокий FPS',
    'gfx_shadow': 'Тени',
    'gfx_off': 'Выкл.',
    'gfx_opt': 'По желанию',
    'detect': 'Определить мой телефон',
    'names': 'Стили ника',
    'name_hint': 'Введите ник',
    'guide': 'Иллюстрированная инструкция',
    'update': 'Обновить',
    'later': 'Не сейчас',
    'watch': 'Смотреть рекламу',
    'ad_text': 'Посмотрите короткую рекламу, чтобы увидеть настройки',
    'version': 'Версия',
    'phones_total': 'Телефоны',
    'langs': 'Языки',
    'system': 'Тип телефона',
    'size': 'Размер экрана',
    'small': 'Малый',
    'medium': 'Средний',
    'large': 'Большой',
    'tip': 'Совет дня',
    'random': 'Случайный ник 🎲',
    'styles': 'Стили',
    'noDpi': 'DPI не нужен',
    'keepDpi': 'Оставить как есть',
    'contact': 'Связаться с нами',
    'chat_hint': 'Напишите сообщение...',
    'send': 'Отправить',
    'rate_q': 'Подошла ли вам эта чувствительность?',
    'rate_yes': 'Подходит',
    'rate_no': 'Не подходит',
    'rate_stat': '%p% говорят, что подходит (%c голосов)',
    'rate_thanks': 'Спасибо за отзыв',
    'settings': 'Настройки',
    'sound': 'Звуки',
    'haptics': 'Вибрация',
    'notif': 'Уведомление с советом дня',
    'tip_notif': 'Откройте приложение, чтобы увидеть совет дня',
    'backup': 'Резервная копия',
    'backup_make': 'Скопировать код копии',
    'backup_restore': 'Восстановить по коду',
    'backup_done': 'Восстановлено ✅',
    'ping': 'Проверка интернета',
    'ping_run': 'Начать проверку',
    'ping_great': 'Отлично для игры',
    'ping_ok': 'Играбельно',
    'ping_bad': 'Слабое соединение',
    'check': 'Проверка телефона',
    'unlock': 'Посмотрите рекламу, чтобы открыть эксклюзивные стили',
    'premium': 'Эксклюзивные стили',
    'shared': 'Поделились',
    'report': 'Эта чувствительность мне не подошла',
    'chat_empty': 'Поздоровайтесь, попросите телефон или сообщите о проблеме.',
    'chat_off': 'Чат сейчас недоступен.',
    'chk_ram': 'Свободная память',
    'chk_storage': 'Свободное место',
    'chk_battery': 'Батарея',
    'chk_temp': 'Температура',
    'chk_na': 'Недоступно',
    'adv_ram': 'Мало памяти: закройте фоновые приложения перед игрой.',
    'adv_hot': 'Телефон горячий: сделайте перерыв и не играйте во время зарядки.',
    'adv_storage': 'Память почти заполнена: освободите место.',
    'adv_ok': 'Ваш телефон подходит для игр.',
    'ping_fail': 'Тест не удался. Проверьте соединение.',
    'ping_note': 'Приблизительный тест, не сервер игры.',
    'backup_hint': 'Вставьте код сюда',
    'backup_info': 'Скопируйте код и сохраните. Вставьте на новом телефоне для восстановления.',
  },
  'de': {
    'subtitle': 'Empfindlichkeit und DPI für dein Handy',
    'phones': 'Handys',
    'favorites': 'Favoriten',
    'tools': 'Werkzeuge',
    'custom': 'Eigene',
    'about': 'Über',
    'ok': 'OK',
    'hint': 'Beispiel: a12 oder note 11',
    'all': 'Alle',
    'count': 'Gefundene Handys',
    'eco': 'Einsteiger',
    'mid': 'Mittelklasse',
    'high': 'Oberklasse',
    'refresh': 'Bildwiederholrate',
    'style': 'Spielstil',
    'onetap': 'Ein Tipp',
    'spray': 'SMG-Feuerstoß',
    'balanced': 'Ausgewogen',
    'generate': 'Erstellen',
    'button': 'Größe der Feuertaste',
    'copy': 'Einstellungen kopieren',
    'copied': 'Kopiert ✅',
    'share': 'Auf WhatsApp teilen',
    'image': 'Als Bild teilen',
    'new_version': 'Neue Version verfügbar',
    'update_now': 'Jetzt aktualisieren',
    'estimate': 'Schätzung für mein Handy',
    'choose': 'Mein Handy wählen',
    'share_app': 'Teile die App mit Freunden',
    'share_msg': 'Probiere Sensi X für Free-Fire-Empfindlichkeit',
    'adj_title': 'Wie fühlt es sich an?',
    'too_fast': 'Zu schnell',
    'too_heavy': 'Zu schwer',
    'reset': 'Zurücksetzen',
    'adj_state': 'Aktuelle Änderung',
    'gfx': 'Empfohlene Grafik',
    'gfx_q': 'Grafik',
    'gfx_fps': 'Hohe FPS',
    'gfx_shadow': 'Schatten',
    'gfx_off': 'Aus',
    'gfx_opt': 'Optional',
    'detect': 'Mein Handy erkennen',
    'names': 'Namensstile',
    'name_hint': 'Namen eingeben',
    'guide': 'Bebilderte Anleitung',
    'update': 'Aktualisieren',
    'later': 'Nicht jetzt',
    'watch': 'Werbung ansehen',
    'ad_text': 'Sieh dir kurz eine Werbung an, um die Einstellungen zu sehen',
    'version': 'Version',
    'phones_total': 'Handys',
    'langs': 'Sprachen',
    'system': 'Handytyp',
    'size': 'Bildschirmgröße',
    'small': 'Klein',
    'medium': 'Mittel',
    'large': 'Groß',
    'tip': 'Tipp des Tages',
    'random': 'Zufälliger Name 🎲',
    'styles': 'Stile',
    'noDpi': 'Kein DPI nötig',
    'keepDpi': 'Unverändert lassen',
    'contact': 'Kontakt',
    'chat_hint': 'Schreibe deine Nachricht...',
    'send': 'Senden',
    'rate_q': 'Hat dir diese Empfindlichkeit gepasst?',
    'rate_yes': 'Passt',
    'rate_no': 'Passt nicht',
    'rate_stat': '%p% sagen, sie passt (%c Stimmen)',
    'rate_thanks': 'Danke für dein Feedback',
    'settings': 'Einstellungen',
    'sound': 'Töne',
    'haptics': 'Vibration',
    'notif': 'Benachrichtigung zum Tagestipp',
    'tip_notif': 'Öffne die App für den Tipp des Tages',
    'backup': 'Sicherung',
    'backup_make': 'Sicherungscode kopieren',
    'backup_restore': 'Aus Code wiederherstellen',
    'backup_done': 'Wiederhergestellt ✅',
    'ping': 'Internettest',
    'ping_run': 'Test starten',
    'ping_great': 'Super zum Spielen',
    'ping_ok': 'Spielbar',
    'ping_bad': 'Schwache Verbindung',
    'check': 'Handy-Check',
    'unlock': 'Sieh dir Werbung an, um exklusive Stile freizuschalten',
    'premium': 'Exklusive Stile',
    'shared': 'Geteilt',
    'report': 'Diese Empfindlichkeit passt mir nicht',
    'chat_empty': 'Sag Hallo, frage nach einem Handy oder melde ein Problem.',
    'chat_off': 'Der Chat ist gerade nicht verfügbar.',
    'chk_ram': 'Freier Speicher (RAM)',
    'chk_storage': 'Freier Speicherplatz',
    'chk_battery': 'Akku',
    'chk_temp': 'Temperatur',
    'chk_na': 'Nicht verfügbar',
    'adv_ram': 'Wenig Arbeitsspeicher: schließe Hintergrund-Apps vor dem Spielen.',
    'adv_hot': 'Das Handy ist heiß: mach Pause und spiele nicht beim Laden.',
    'adv_storage': 'Speicher fast voll: schaffe Platz.',
    'adv_ok': 'Dein Handy ist gut zum Spielen geeignet.',
    'ping_fail': 'Test fehlgeschlagen. Prüfe deine Verbindung.',
    'ping_note': 'Ungefährer Test, nicht der Spielserver.',
    'backup_hint': 'Code hier einfügen',
    'backup_info': 'Code kopieren und aufbewahren. Auf einem neuen Handy einfügen, um wiederherzustellen.',
  },
  'it': {
    'subtitle': 'Sensibilità e DPI per il tuo telefono',
    'phones': 'Telefoni',
    'favorites': 'Preferiti',
    'tools': 'Strumenti',
    'custom': 'Personalizzato',
    'about': 'Informazioni',
    'ok': 'OK',
    'hint': 'Esempio: a12 o note 11',
    'all': 'Tutti',
    'count': 'Telefoni trovati',
    'eco': 'Base',
    'mid': 'Fascia media',
    'high': 'Fascia alta',
    'refresh': 'Frequenza di aggiornamento',
    'style': 'Stile di gioco',
    'onetap': 'Un tocco',
    'spray': 'Raffica SMG',
    'balanced': 'Bilanciato',
    'generate': 'Genera',
    'button': 'Dimensione tasto di fuoco',
    'copy': 'Copia impostazioni',
    'copied': 'Copiato ✅',
    'share': 'Condividi su WhatsApp',
    'image': 'Condividi come immagine',
    'new_version': 'Nuova versione disponibile',
    'update_now': 'Aggiorna ora',
    'estimate': 'Stima per il mio telefono',
    'choose': 'Scegli il mio telefono',
    'share_app': 'Condividi l\'app con gli amici',
    'share_msg': 'Prova Sensi X per la sensibilità di Free Fire',
    'adj_title': 'Come ti sembra?',
    'too_fast': 'Troppo veloce',
    'too_heavy': 'Troppo pesante',
    'reset': 'Reimposta',
    'adj_state': 'Modifica attuale',
    'gfx': 'Grafica consigliata',
    'gfx_q': 'Grafica',
    'gfx_fps': 'FPS alti',
    'gfx_shadow': 'Ombre',
    'gfx_off': 'Spento',
    'gfx_opt': 'Facoltativo',
    'detect': 'Rileva il mio telefono',
    'names': 'Stili del nome',
    'name_hint': 'Scrivi il tuo nome',
    'guide': 'Guida illustrata',
    'update': 'Aggiorna',
    'later': 'Non ora',
    'watch': 'Guarda l\'annuncio',
    'ad_text': 'Guarda un breve annuncio per vedere le impostazioni',
    'version': 'Versione',
    'phones_total': 'Telefoni',
    'langs': 'Lingue',
    'system': 'Tipo di telefono',
    'size': 'Dimensione schermo',
    'small': 'Piccolo',
    'medium': 'Medio',
    'large': 'Grande',
    'tip': 'Consiglio del giorno',
    'random': 'Nome casuale 🎲',
    'styles': 'Stili',
    'noDpi': 'DPI non necessario',
    'keepDpi': 'Lascia così',
    'contact': 'Contattaci',
    'chat_hint': 'Scrivi il tuo messaggio...',
    'send': 'Invia',
    'rate_q': 'Questa sensibilità ti è andata bene?',
    'rate_yes': 'Mi va bene',
    'rate_no': 'Non fa per me',
    'rate_stat': 'Al %p% va bene (%c voti)',
    'rate_thanks': 'Grazie per il feedback',
    'settings': 'Impostazioni',
    'sound': 'Suoni',
    'haptics': 'Vibrazione',
    'notif': 'Notifica del consiglio giornaliero',
    'tip_notif': 'Apri l\'app per vedere il consiglio di oggi',
    'backup': 'Backup',
    'backup_make': 'Copia codice di backup',
    'backup_restore': 'Ripristina da codice',
    'backup_done': 'Ripristinato ✅',
    'ping': 'Test internet',
    'ping_run': 'Avvia test',
    'ping_great': 'Ottimo per giocare',
    'ping_ok': 'Giocabile',
    'ping_bad': 'Connessione debole',
    'check': 'Controllo telefono',
    'unlock': 'Guarda un annuncio per sbloccare stili esclusivi',
    'premium': 'Stili esclusivi',
    'shared': 'Condivisioni',
    'report': 'Questa sensibilità non fa per me',
    'chat_empty': 'Saluta, chiedi un telefono o segnala un problema.',
    'chat_off': 'La chat non è disponibile ora.',
    'chk_ram': 'Memoria libera',
    'chk_storage': 'Spazio libero',
    'chk_battery': 'Batteria',
    'chk_temp': 'Temperatura',
    'chk_na': 'Non disponibile',
    'adv_ram': 'Poca memoria: chiudi le app in background prima di giocare.',
    'adv_hot': 'Il telefono è caldo: fai una pausa e non giocare in carica.',
    'adv_storage': 'Spazio quasi pieno: libera memoria.',
    'adv_ok': 'Il tuo telefono va bene per giocare.',
    'ping_fail': 'Test fallito. Controlla la connessione.',
    'ping_note': 'Test approssimativo, non il server del gioco.',
    'backup_hint': 'Incolla qui il codice',
    'backup_info': 'Copia il codice e conservalo. Incollalo su un nuovo telefono per ripristinare.',
  },
  'vi': {
    'subtitle': 'Độ nhạy và DPI cho điện thoại của bạn',
    'phones': 'Điện thoại',
    'favorites': 'Yêu thích',
    'tools': 'Công cụ',
    'custom': 'Tùy chỉnh',
    'about': 'Giới thiệu',
    'ok': 'OK',
    'hint': 'Ví dụ: a12 hoặc note 11',
    'all': 'Tất cả',
    'count': 'Số điện thoại tìm thấy',
    'eco': 'Phổ thông',
    'mid': 'Tầm trung',
    'high': 'Cao cấp',
    'refresh': 'Tần số quét màn hình',
    'style': 'Lối chơi',
    'onetap': 'Một chạm',
    'spray': 'Xả SMG',
    'balanced': 'Cân bằng',
    'generate': 'Tạo',
    'button': 'Kích thước nút bắn',
    'copy': 'Sao chép cài đặt',
    'copied': 'Đã sao chép ✅',
    'share': 'Chia sẻ qua WhatsApp',
    'image': 'Chia sẻ dạng ảnh',
    'new_version': 'Có phiên bản mới',
    'update_now': 'Cập nhật ngay',
    'estimate': 'Ước tính cho điện thoại của tôi',
    'choose': 'Chọn điện thoại của tôi',
    'share_app': 'Chia sẻ ứng dụng với bạn bè',
    'share_msg': 'Thử Sensi X cho độ nhạy Free Fire',
    'adj_title': 'Cảm giác thế nào?',
    'too_fast': 'Quá nhanh',
    'too_heavy': 'Quá nặng',
    'reset': 'Đặt lại',
    'adj_state': 'Thay đổi hiện tại',
    'gfx': 'Đồ họa đề xuất',
    'gfx_q': 'Đồ họa',
    'gfx_fps': 'FPS cao',
    'gfx_shadow': 'Bóng đổ',
    'gfx_off': 'Tắt',
    'gfx_opt': 'Tùy chọn',
    'detect': 'Nhận diện điện thoại',
    'names': 'Kiểu tên',
    'name_hint': 'Nhập tên của bạn',
    'guide': 'Hướng dẫn có hình',
    'update': 'Cập nhật',
    'later': 'Để sau',
    'watch': 'Xem quảng cáo',
    'ad_text': 'Xem quảng cáo ngắn để xem cài đặt',
    'version': 'Phiên bản',
    'phones_total': 'Điện thoại',
    'langs': 'Ngôn ngữ',
    'system': 'Loại điện thoại',
    'size': 'Kích thước màn hình',
    'small': 'Nhỏ',
    'medium': 'Vừa',
    'large': 'Lớn',
    'tip': 'Mẹo hôm nay',
    'random': 'Tên ngẫu nhiên 🎲',
    'styles': 'Kiểu',
    'noDpi': 'Không cần DPI',
    'keepDpi': 'Giữ nguyên',
    'contact': 'Liên hệ',
    'chat_hint': 'Nhập tin nhắn...',
    'send': 'Gửi',
    'rate_q': 'Độ nhạy này có hợp với bạn không?',
    'rate_yes': 'Hợp',
    'rate_no': 'Không hợp',
    'rate_stat': '%p% nói là hợp (%c phiếu)',
    'rate_thanks': 'Cảm ơn phản hồi của bạn',
    'settings': 'Cài đặt',
    'sound': 'Âm thanh',
    'haptics': 'Rung',
    'notif': 'Thông báo mẹo hằng ngày',
    'tip_notif': 'Mở ứng dụng để xem mẹo hôm nay',
    'backup': 'Sao lưu',
    'backup_make': 'Sao chép mã sao lưu',
    'backup_restore': 'Khôi phục từ mã',
    'backup_done': 'Đã khôi phục ✅',
    'ping': 'Kiểm tra internet',
    'ping_run': 'Bắt đầu kiểm tra',
    'ping_great': 'Rất tốt để chơi',
    'ping_ok': 'Chơi được',
    'ping_bad': 'Kết nối yếu',
    'check': 'Kiểm tra điện thoại',
    'unlock': 'Xem quảng cáo để mở kiểu độc quyền',
    'premium': 'Kiểu độc quyền',
    'shared': 'Lượt chia sẻ',
    'report': 'Độ nhạy này không hợp với tôi',
    'chat_empty': 'Hãy chào, yêu cầu điện thoại hoặc báo lỗi.',
    'chat_off': 'Trò chuyện hiện không khả dụng.',
    'chk_ram': 'Bộ nhớ trống',
    'chk_storage': 'Dung lượng trống',
    'chk_battery': 'Pin',
    'chk_temp': 'Nhiệt độ',
    'chk_na': 'Không có',
    'adv_ram': 'Bộ nhớ thấp: hãy đóng ứng dụng nền trước khi chơi.',
    'adv_hot': 'Máy nóng: hãy nghỉ và đừng chơi khi đang sạc.',
    'adv_storage': 'Bộ nhớ gần đầy: hãy giải phóng dung lượng.',
    'adv_ok': 'Điện thoại của bạn ổn để chơi game.',
    'ping_fail': 'Kiểm tra thất bại. Hãy xem lại kết nối.',
    'ping_note': 'Kiểm tra gần đúng, không phải máy chủ game.',
    'backup_hint': 'Dán mã vào đây',
    'backup_info': 'Sao chép mã và giữ lại. Dán vào điện thoại mới để khôi phục.',
  },
  'th': {
    'subtitle': 'ความไวและ DPI สำหรับมือถือของคุณ',
    'phones': 'มือถือ',
    'favorites': 'รายการโปรด',
    'tools': 'เครื่องมือ',
    'custom': 'กำหนดเอง',
    'about': 'เกี่ยวกับ',
    'ok': 'ตกลง',
    'hint': 'ตัวอย่าง: a12 หรือ note 11',
    'all': 'ทั้งหมด',
    'count': 'มือถือที่พบ',
    'eco': 'ระดับเริ่มต้น',
    'mid': 'ระดับกลาง',
    'high': 'ระดับสูง',
    'refresh': 'อัตรารีเฟรชหน้าจอ',
    'style': 'สไตล์การเล่น',
    'onetap': 'แตะครั้งเดียว',
    'spray': 'ยิงรัว SMG',
    'balanced': 'สมดุล',
    'generate': 'สร้าง',
    'button': 'ขนาดปุ่มยิง',
    'copy': 'คัดลอกการตั้งค่า',
    'copied': 'คัดลอกแล้ว ✅',
    'share': 'แชร์ใน WhatsApp',
    'image': 'แชร์เป็นรูปภาพ',
    'new_version': 'มีเวอร์ชันใหม่',
    'update_now': 'อัปเดตเลย',
    'estimate': 'ค่าประมาณสำหรับมือถือของฉัน',
    'choose': 'เลือกมือถือของฉัน',
    'share_app': 'แชร์แอปให้เพื่อน',
    'share_msg': 'ลอง Sensi X สำหรับความไว Free Fire',
    'adj_title': 'รู้สึกอย่างไร?',
    'too_fast': 'เร็วเกินไป',
    'too_heavy': 'หนักเกินไป',
    'reset': 'รีเซ็ต',
    'adj_state': 'การเปลี่ยนแปลงปัจจุบัน',
    'gfx': 'กราฟิกที่แนะนำ',
    'gfx_q': 'กราฟิก',
    'gfx_fps': 'FPS สูง',
    'gfx_shadow': 'เงา',
    'gfx_off': 'ปิด',
    'gfx_opt': 'ตัวเลือก',
    'detect': 'ตรวจหามือถือของฉัน',
    'names': 'สไตล์ชื่อ',
    'name_hint': 'พิมพ์ชื่อของคุณ',
    'guide': 'คู่มือภาพประกอบ',
    'update': 'อัปเดต',
    'later': 'ไว้ทีหลัง',
    'watch': 'ดูโฆษณา',
    'ad_text': 'ดูโฆษณาสั้น ๆ เพื่อดูการตั้งค่า',
    'version': 'เวอร์ชัน',
    'phones_total': 'มือถือ',
    'langs': 'ภาษา',
    'system': 'ประเภทมือถือ',
    'size': 'ขนาดหน้าจอ',
    'small': 'เล็ก',
    'medium': 'กลาง',
    'large': 'ใหญ่',
    'tip': 'เคล็ดลับวันนี้',
    'random': 'ชื่อสุ่ม 🎲',
    'styles': 'สไตล์',
    'noDpi': 'ไม่ต้องใช้ DPI',
    'keepDpi': 'ปล่อยไว้',
    'contact': 'ติดต่อเรา',
    'chat_hint': 'พิมพ์ข้อความของคุณ...',
    'send': 'ส่ง',
    'rate_q': 'ความไวนี้เหมาะกับคุณไหม?',
    'rate_yes': 'เหมาะ',
    'rate_no': 'ไม่เหมาะ',
    'rate_stat': '%p% บอกว่าเหมาะ (%c โหวต)',
    'rate_thanks': 'ขอบคุณสำหรับความคิดเห็น',
    'settings': 'การตั้งค่า',
    'sound': 'เสียง',
    'haptics': 'การสั่น',
    'notif': 'แจ้งเตือนเคล็ดลับรายวัน',
    'tip_notif': 'เปิดแอปเพื่อดูเคล็ดลับวันนี้',
    'backup': 'สำรองข้อมูล',
    'backup_make': 'คัดลอกรหัสสำรอง',
    'backup_restore': 'กู้คืนจากรหัส',
    'backup_done': 'กู้คืนแล้ว ✅',
    'ping': 'ทดสอบอินเทอร์เน็ต',
    'ping_run': 'เริ่มทดสอบ',
    'ping_great': 'เหมาะกับการเล่นมาก',
    'ping_ok': 'เล่นได้',
    'ping_bad': 'สัญญาณอ่อน',
    'check': 'ตรวจมือถือ',
    'unlock': 'ดูโฆษณาเพื่อปลดล็อกสไตล์พิเศษ',
    'premium': 'สไตล์พิเศษ',
    'shared': 'จำนวนการแชร์',
    'report': 'ความไวนี้ไม่เหมาะกับฉัน',
    'chat_empty': 'ทักทาย ขอมือถือ หรือแจ้งปัญหา',
    'chat_off': 'แชทไม่พร้อมใช้งานตอนนี้',
    'chk_ram': 'หน่วยความจำว่าง',
    'chk_storage': 'พื้นที่เก็บข้อมูลว่าง',
    'chk_battery': 'แบตเตอรี่',
    'chk_temp': 'อุณหภูมิ',
    'chk_na': 'ไม่พร้อมใช้งาน',
    'adv_ram': 'หน่วยความจำต่ำ: ปิดแอปพื้นหลังก่อนเล่น',
    'adv_hot': 'เครื่องร้อน: พักก่อนและอย่าเล่นขณะชาร์จ',
    'adv_storage': 'พื้นที่เกือบเต็ม: เคลียร์พื้นที่',
    'adv_ok': 'มือถือของคุณเหมาะกับการเล่นเกม',
    'ping_fail': 'ทดสอบไม่สำเร็จ ตรวจสอบการเชื่อมต่อ',
    'ping_note': 'เป็นการทดสอบโดยประมาณ ไม่ใช่เซิร์ฟเวอร์เกม',
    'backup_hint': 'วางรหัสที่นี่',
    'backup_info': 'คัดลอกรหัสและเก็บไว้ วางในมือถือเครื่องใหม่เพื่อกู้คืน',
  },
};

// العربية والإنجليزية والفرنسية ف texts، والباقي ف more، وإلا الإنجليزية
String tr(String key) {
  final row = texts[key];
  if (row == null) return key;
  final i = const ['ar', 'en', 'fr'].indexOf(lang.value);
  if (i >= 0) return row[i];
  return more[lang.value]?[key] ?? row[1];
}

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
  soundOn = prefs.getBool('sound') ?? true;
  hapticOn = prefs.getBool('haptic') ?? true;
  fbKey = prefs.getString('fb_key') ?? '';
  fbProject = prefs.getString('fb_project') ?? '';
  isAdminDevice = (prefs.getString('admin_code') ?? '').isNotEmpty && (prefs.getString('admin_token') ?? '').isNotEmpty;
  subUntil = prefs.getInt('sub_until') ?? 0;
  try {
    final saved = jsonDecode(prefs.getString('cfg') ?? '{}');
    if (saved is Map<String, dynamic>) cfg = saved;
  } catch (_) {}
  await initNotifications();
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
  'Tecno': 'Spark Go 1:1c,Spark Go 2:1c,Spark 20:2b,Spark 20C:1b,Spark 20 Pro:3c,Spark 30:2b,Spark 30C:2c,Spark 30 Pro:3c,Spark 40:2c,Spark 40 Pro:3c,Camon 30:3c,Camon 30 Pro:4c,Camon 40:3c,Camon 40 Pro:4c,Pova 6:3c,Pova 6 Pro:3c,Pova 7:3c,Pova 7 Pro:4c,Pop 8:1b,Pop 9:1c,Spark 20 Pro Plus:3c,Spark 30 5G:2c,Camon 30 Premier:4c,Camon 40 Premier:4c,Pova 6 Neo:2c,Pova 7 Ultra:4c,Phantom V Flip2:4c',
  'itel': 'A50:1a,A70:1a,A80:1c,A90:1c,P55:1b,P65:2c,S24:2b,S25:3c,S25 Ultra:3c,City 100:2c,Power 70:2c,RS4:3c,A60s:1a,A100:1c,P40:1a,P55 Plus:2b,P55 5G:2b,S23:2b,S23 Plus:2a,City 200:2c',
  'Oppo': 'A3x:2c,A3:2c,A5:2c,A5 Pro:3c,A60:2b,A80:3c,A6 Pro:3c,Reno 11:3c,Reno 12:3c,Reno 12 Pro:3c,Reno 13:4c,Reno 13 Pro:4c,Reno 14:4c,Reno 14 Pro:4c,Find X8:5c,Find X9:5c,A38:2b,A40:2b,A58:2b,A78:2b,A79:2b,Reno 11 F:3c,Reno 12 F:3c,Reno 13 F:3c,Reno 14 F:3c,Find X8 Pro:5c,Find N5:5c',
  'Realme': 'Note 50:1b,Note 60:1b,C61:1b,C63:2b,C65:2b,C71:1c,C75:2b,C85:2c,12:3c,12 Pro Plus:4c,13:3c,13 Pro:4c,14:3c,14 Pro:4c,15:4c,15 Pro:4c,GT 6:5c,GT 7:5c,GT 7 Pro:5c,C53:2b,C55:2b,C67:2b,11:3b,11 Pro:3c,11 Pro Plus:4c,12 Plus:3c,13 Plus:4c,14x:2c,P3:3c,P3 Pro:4c,GT 6T:5c,Note 70:1b',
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

// هواتف زدناها (حديثة)
const added = <String, String>{
  'Samsung': 'M54:4c,F14:2b,F34:3c,F54:4c,A04e:1a,M05:1a,F06:1b,F36:3c',
  'Xiaomi': 'Redmi Note 14S:3c,Redmi 13 5G:2c,Redmi Note 13 5G:3c,Redmi 12 5G:2c,Poco M7 Plus:2c,Poco C61:1b,Poco C55:1b,Poco C40:1a,Poco M5:2b,Poco M5s:2b,Poco X4 GT:4c',
  'Infinix': 'Hot 30i:2b,Hot 30 Play:2b,Note 30 Pro:3c,Note 12 Pro:3c,Smart 7 HD:1a,Zero Ultra:4c',
  'Tecno': 'Spark 10 Pro:3c,Spark 10C:1b,Spark 9:1a,Spark 9 Pro:2b,Camon 20 Pro:3c,Pop 7:1a,Pop 7 Pro:1a,Phantom X2:4c,Pova 5 Pro:3c',
  'itel': 'A05s:1a,A58:1a,A60:1a,A49:1a,P38:1a,Vision 3:1a',
  'Realme': 'Narzo 60:3c,Narzo 70:3c,Narzo 70x:2c,Narzo 50:2b,9:3b,9 Pro Plus:4c,GT Neo 5:5c',
  'Oppo': 'A17k:1a,A18:2b,A57s:1a,Reno 10 Pro:4c,Reno 11 Pro:4c,A3 Pro:2c,Find X6:5c',
  'Vivo': 'Y02:1a,Y17:1a,Y27:2b,Y56:2c,Y100:3c,T2x:2c,T3:3c,T3x:3c,V29e:3c,V30e:3c,Y200:3c,X90:5c',
  'Honor': 'X7a:2b,X8a:3b,X9a:3c,Magic5 Lite:3c,70:4c,50 Lite:3b',
  'Motorola': 'Moto G14:1b,Moto G24:2b,Moto G34:2c,Moto G54:3c,Moto G84:3c,Edge 40:4c,Edge 40 Neo:3c,Moto E13:1a,Moto E14:1a',
  'Nokia': 'G21:1a,G42:2b,C32:1a,C21 Plus:1a',
};

// التيليفون الضعيف كياخد General طالع، والقوي ناقص. iPhone أقل.
Sensi makeSensi(String brand, String name, int level, String hz, {int? general, String? dpi, int? button, bool old = false}) {
  final l = level.clamp(1, 5).toInt();
  final ios = brand == 'iPhone';
  final screen = {'a': 0, 'b': 2, 'c': 4}[hz] ?? 0;
  // ضبط جديد حسب آخر تحديثات اللعبة: الهواتف الضعيفة كتزيد شوية، والقوية كتنقص شوية
  final base = ios ? [164, 156, 150, 140, 132][l - 1] : [198, 188, 178, 166, 158][l - 1];
  // فرق صغير ثابت لكل هاتف باش ما يكونوش كولهم نفس الأرقام
  final h = name.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff);
  final jitter = h % 5 - 2;
  final buttonJitter = (h ~/ 7) % 3 - 1;
  // الشاشة الكبيرة والصغيرة كتبدل شوية، والتيليفون القديم كيحتاج حساسية طالعة
  final words = name.split(' ');
  bool has(List<String> list) => list.any(words.contains);
  final large = has(['XL', 'Fold']) ||
      words.any((w) => w.startsWith('Fold')) ||
      (ios && has(['Plus', 'Max'])) ||
      (brand == 'Samsung' && has(['Plus', 'Ultra']));
  final small = ['mini', 'SE', '6s', '7', '8'].any(words.contains) && ios && !large;
  final size = large ? -3 : (small ? 3 : 0);
  final g = (general ?? base - screen + size + jitter + (old ? 3 : 0)).clamp(0, 200).toInt();
  int less(int v) => max(0, g - v);
  return Sensi(
      brand,
      name,
      l <= 2 ? 'eco' : (l == 3 ? 'mid' : 'high'),
      g,
      less(7),
      less(15),
      less(23),
      less(68),
      less(24),
      dpi ?? (ios ? 'noDpi' : ['411', '430', '450', '470', '490'][l - 1]),
      button ?? [52, 49, 46, 43, 41][l - 1] + (large ? -2 : (small ? 2 : 0)) + buttonJitter);
}

String fullName(String brand, String model) => '$brand $model';

// extra: سطور من phones.txt ف GitHub
//   Brand|Model|القوة|الشاشة|General|DPI|الزر   (التلاتة اللخرين اختياريين)
//   -Brand|Model   باش تحيد تيليفون
const fresh = <String, String>{
  'Samsung': 'A06 5G:2b,S22 Plus:5c,S21 Plus:5c,S20 Plus:4c,S20 Ultra:5c,Z Flip4:5c,Z Flip3:4c,Z Fold4:5c,Z Fold3:5c,F23:3c,F22:2b,A80:3a,A90 5G:4a,Note 10 Plus:4a,M30s:2a,M40:3a,F62:3b',
  'Xiaomi': 'Redmi Note 11 Pro Plus:3c,Redmi Note 12 Pro Plus:4c,Redmi Note 12S:3c,Redmi Note 12 5G:3c,Redmi Note 10 5G:3b,Redmi Note 14 5G:3c,Redmi Note 13R:3b,Redmi 11 Prime:2b,Redmi 10 Prime:2b,Redmi K40:5c,Redmi K50:5c,Redmi K60:5c,Redmi K70:5c,Redmi K80:5c,Mi 11 Lite:3b,Mi 11:5c,Mi 11 Ultra:5c,Mi 10T:5c,Mi 10T Pro:5c,Poco M4 5G:2b,Poco F3 GT:5c,Poco X2:3c,13 Lite:3c,13 Pro:5c,12 Lite:3c,12 Pro:5c,12X:4c,14 Civi:4c,Poco F4 GT:5c,Poco C3:1a',
  'Infinix': 'Hot 20 5G:2b,Hot 30 5G:2b,Hot 20S:2b,Hot 10S:2b,Note 10 Pro:3b,Note 11 Pro:3b,Note 11S:2b,Note 12 5G:3c,Note 12 VIP:3c,Note 12i:2b,Note 12 Turbo:3b,Note 30 5G:3c,Note 30 VIP:3c,Note 30i:2b,Note 40 5G:3c,Note 40x:2c,Note 40S:3c,Zero 30 5G:3c,Zero X Pro:3b,Zero 20:2b,GT 30:4c',
  'Tecno': 'Spark 10 5G:2b,Camon 19 Pro:3c,Camon 20 Premier:4c,Camon 20 Pro 5G:3c,Camon 17 Pro:3b,Camon 18 Premier:3b,Pova Neo 3:2b,Pova 4 Pro:3b,Phantom X:4c,Phantom X2 Pro:4c,Phantom V Fold:4c,Phantom V Flip:4c',
  'Oppo': 'A56 5G:2b,A55:2b,A74 5G:2b,A97:3c,Reno 6 Pro:4c,Reno 7 Pro:4c,Reno 8 Pro:4c,Reno 15:4c,Reno 15 Pro:4c,F23:3c,F25 Pro:3c,F27:3c,F27 Pro Plus:3c,K10:3c,K11:3c,Find X3 Pro:5c,Find X5:5c,Find X5 Pro:5c,Find X7:5c,Find X7 Ultra:5c,Find N3:5c,Find N3 Flip:4c',
  'Realme': '6 Pro:3b,8 5G:2b,9 5G:2b,9 5G Speed:3c,10 Pro:3c,10 Pro Plus:3c,8i:2b,Narzo 30:2b,Narzo 30 Pro:3b,Narzo 50 Pro:3b,Narzo 60x:2b,Narzo 60 Pro:3c,Narzo 70 Pro:3c,Narzo 70 Turbo:4c,Narzo 80 Pro:4c,Narzo 80x:2c,Narzo N53:1b,Narzo N55:2b,Narzo N61:1b,Narzo N65:2c,GT Neo 2:5c,GT Neo 3:5c,GT Neo 6:5c,GT Neo 6 SE:5c,GT 5:5c,GT 5 Pro:5c,GT 2 Pro:5c,GT 3:5c,GT Master:4c,X2 Pro:4c,X3:4c,X7 Pro:4c,X50 Pro:4c,12 Pro:4c,12x:2c,15T:3c,15x:3c',
  'Vivo': 'Y33T:2b,Y72:2b,Y76:2b,Y77:2b,Y78:3c,Y100A:3c,Y200e:3c,Y300:3c,Y28s:2b,Y29s:2c,Y58:3c,V25 Pro:3c,V27 Pro:3c,V29 Pro:4c,V29 Lite:3b,V30 Pro:4c,V40e:3c,X60:4c,X70 Pro:5c,X80:5c,X80 Pro:5c,X90 Pro:5c,X100 Pro:5c,X200 FE:5c,X Fold3:5c,T1:3c,T1 5G:3c,T2:3c,T2 Pro:3c,T3 Pro:4c,T3 Lite:2b,T4:4c,T4 Pro:4c,iQOO 7:5c,iQOO 9:5c,iQOO 11:5c,iQOO 12:5c,iQOO 13:5c,iQOO Neo 7:5c,iQOO Neo 9 Pro:5c,iQOO Neo 6:5c,iQOO Z7:3c,iQOO Z7x:3c,iQOO Z9x:3c,iQOO Z10:4c,iQOO Z9s:4c',
  'OnePlus': '10 Pro:5c,10T:5c,10R:4c,9:5c,9 Pro:5c,9R:4c,8:4b,8 Pro:5c,8T:5c,7T:4b,7 Pro:4b,Nord:4b,Nord 2:4b,Nord 2T:4b,Nord 3:5c,Nord CE 2:3b,Nord CE 2 Lite:2b,Nord CE 3 Lite:2b,Nord N10:3b,Nord N30:2b,Ace 3:5c,Ace 3 Pro:5c,15:5c,15R:5c',
  'Huawei': 'P60 Pro:5c,P50:4c,P40 Pro:4b,Mate 50:5c,Mate 60 Pro:5c,Nova 9:3c,Nova 10:3c,Nova 11:3c,Nova 12:3c,Nova Y70:2a,Nova Y90:2a,Y9s:2a',
  'Honor': '50:4c,60:4c,60 SE:3c,70 Lite:2c,80:4c,90:4c,100:4c,Magic4:5c,Magic4 Pro:5c,Magic5:5c,Magic5 Pro:5c,Magic6:5c,Magic6 Lite:3c,Magic7:5c,Magic V2:5c,Magic V5:5c,X5 Plus:1b,X6:1b,X7:2b,X8:2b,X8 5G:2c,X9 5G:3c,X7d:2c,X9d:3c,400 Smart:2c',
  'Motorola': 'Moto G30:2b,Moto G32:2b,Moto G53:2b,Moto G60:2b,Moto G62:2b,Moto G72:2b,Moto G73:2c,Moto G100:4c,Moto G200:4c,Moto G23:2b,Moto G24 Power:2b,Moto G45:2b,Moto G75:3c,Moto G Stylus 5G:2b,Edge 20:3c,Edge 20 Pro:4c,Edge 20 Fusion:3c,Edge 30:3c,Edge 30 Pro:5c,Edge 30 Fusion:4c,Edge 30 Neo:3c,Edge 40 Pro:5c,Edge 50 Fusion:3c,Edge 50 Ultra:5c,Edge 50 Neo:3c,Edge 60 Fusion:3c,Edge 60 Stylus:3c,Razr 40:4c,Razr 40 Ultra:5c,Razr 50 Ultra:5c,Razr 60:4c,Razr 60 Ultra:5c',
  'Nothing': 'Phone 1:4c,Phone 2:5c,Phone 3:5c,CMF Phone 2 Pro:3c,Phone 3a Lite:3c',
  'Google': 'Pixel 4:4b,Pixel 4 XL:4b,Pixel 6:4b,Pixel 6 Pro:5c,Pixel 6a:4a,Pixel 5:3a,Pixel Fold:5c,Pixel 9 Pro Fold:5c,Pixel 10 Pro Fold:5c',
  'Nokia': 'G60:3c',
  'Asus': 'ROG Phone 5:5c,ROG Phone 6:5c,ROG Phone 7:5c,ROG Phone 8:5c,ROG Phone 9:5c,ROG Phone 9 Pro:5c,Zenfone 8:5c,Zenfone 9:5c,Zenfone 10:5c,Zenfone 11 Ultra:5c',
  'Nubia': 'RedMagic 6:5c,RedMagic 7:5c,RedMagic 8 Pro:5c,RedMagic 9 Pro:5c,RedMagic 10 Pro:5c',
  'Sony': 'Xperia 1 IV:5c,Xperia 1 V:5c,Xperia 1 VI:5c,Xperia 5 V:5c,Xperia 10 V:3a,Xperia 10 VI:3a',
};

const freshOld = <String, String>{
  'Samsung': 'S7:2a,S8:2a,S8 Plus:2a,S9 Plus:3a,Note 8:3a,A6:1a,A7 2018:2a,A8 2018:2a,A9 2018:2a,A60:2a,M01:1a,M02:1a,M10:1a,M20:2a,M30:2a,J2 Core:1a,J4 Plus:1a,J6 Plus:1a,J8:1a',
  'Xiaomi': 'Redmi Go:1a,Redmi 8:1a,Redmi 8A:1a,Redmi 7:1a,Redmi 7A:1a,Redmi 6:1a,Redmi 6A:1a,Redmi 5:1a,Redmi Note 7:2a,Redmi Note 7 Pro:2a,Redmi Note 6 Pro:1a,Redmi Note 5:1a,Redmi Note 5 Pro:1a,Redmi Note 4:1a,Redmi 9 Power:2a,Redmi 9 Prime:2a,Redmi 10 Power:2a,Mi 8:3a,Mi 9:3a,Mi 9T:3a,Mi 10:5c,Mi A2:1a,Mi A3:2a,Poco F1:3a,Poco F2 Pro:4a,Poco C31:1a,Poco C50:1a,Poco M2:2a,Poco M2 Pro:2a',
  'Infinix': 'Hot 8:1a,Hot 9 Pro:1a,Hot 10T:2a,Hot 10i:1a,Hot 11 Play:1a,Hot 12 Play:1a,Hot 12i:1a,Hot 20i:1a,Hot 20 Play:1a,Note 7:2a,Note 8:2a,Smart 4:1a,Smart 5 Pro:1a,Smart 6 HD:1a,Smart 6 Plus:1a,Zero 8:3b',
  'Tecno': 'Spark 4:1a,Spark 5:1a,Spark 6:1a,Spark 6 Go:1a,Spark 7 Pro:2a,Spark 7P:2a,Spark 8C:1a,Spark 8T:1a,Spark 8P:2a,Spark 9T:1a,Spark Go 2022:1a,Spark Go 2023:1a,Spark Go 2024:1a,Camon 15:2a,Camon 16:2a,Camon 17:2a,Camon 19 Neo:2a,Pova:2a,Pova Neo:2a,Pova Neo 2:2a,Pova 3:2a,Pop 5:1a,Pop 6:1a,Pop 5 LTE:1a',
  'itel': 'A56:1a,A48:1a,A33:1a,A27:1a,A26:1a,A25:1a,P36:1a,P37:1a,S15:1a,S16:1a,S17:1a,S18:1a,Vision 1:1a,Vision 1 Pro:1a',
  'Oppo': 'A1k:1a,A3s:1a,A5 2020:1a,A7:1a,A9:1a,A9 2020:2a,A11k:1a,A15s:1a,A16k:1a,A16s:1a,A32:2a,A33:1a,A35:1a,A52:2a,A72:2a,A73:2a,A92:2a,A93:3a,A94:3a,A95:2a,F9:1a,F11:2a,F17:2a,F19:2a,F21 Pro:3a,Reno 2:3a,Reno 3:3a,Reno 4:3a,Reno 4 Pro:4a,Reno 5 Pro:4a',
  'Realme': '5:1a,5i:1a,5 Pro:2a,6i:2a,7 Pro:3a,7i:2a,8 Pro:3a,10s:2a,C2:1a,C3:1a,C12:1a,C17:1a,C20:1a,C20A:1a,C25Y:1a,C30s:1a,C11 2021:1a,Narzo 20:2a,Narzo 20 Pro:2a,Narzo 30A:1a,Narzo 50A:1a,Narzo 50i:1a',
  'Vivo': 'Y1s:1a,Y3:1a,Y12:1a,Y12i:1a,Y15:1a,Y20i:1a,Y21s:1a,Y30:1a,Y31:2a,Y35:2a,Y51:2a,Y53s:2a,Y55:2a,Y73:2a,Y75:2a,Y02s:1a,Y02t:1a,Y03:1a,Y18i:1a,V5:1a,V9:2a,V11:2a,V11 Pro:2a,V15:2a,V15 Pro:3a,V17:3a,V17 Pro:3a,V19:3a,V20:3a,V20 SE:2a,V20 Pro:3a,T1x:2a',
  'OnePlus': '7:3a,6T:3a,6:3a,5T:3a,Nord N20:3a,Nord N200:2a',
  'Huawei': 'P20:3a,P20 Lite:2a,P20 Pro:3a,P30 Pro:4a,P40:4a,P40 Lite:2a,Mate 20:4a,Mate 20 Pro:4a,Mate 30:4a,Mate 40:4a,Nova 3i:1a,Nova 7i:2a,Nova 11i:2a,Nova Y61:1a,Y6p:1a,Y6s:1a,Y7a:1a,Y7p:1a',
  'Honor': '8X:2a,9X:2a,10:3a,10 Lite:2a,20:3a,20 Lite:2a,20 Pro:4a,50 SE:3a,X5:1a',
  'Motorola': 'Moto G7:1a,Moto G8:1a,Moto G8 Power:2a,Moto G9 Play:1a,Moto G9 Power:2a,Moto G10:1a,Moto G20:1a,Moto G31:2a,Moto G41:2a,Moto G42:2a,Moto G51:2b,Moto G52:2a,Moto G71:3a,Moto G13:1a,Moto G04:1a,Moto G Power:2a,Moto E7:1a,Moto E7 Power:1a,Moto E20:1a,Moto E22:1a,Moto E32:1a,Moto E40:1a,Moto E6:1a,One Fusion:2a,One Vision:2a',
  'Google': 'Pixel 3:3a,Pixel 3a:2a,Pixel 4a:3a,Pixel 4a 5G:3a,Pixel 5a:3a',
  'Nokia': 'C01 Plus:1a,C10:1a,C12:1a,C20:1a,C22:1a,C30:1a,C31:1a,G10:1a,G11:1a,G20:1a,G22:1a,G50:2a,X10:2a,X20:2a,2.4:1a,3.4:1a,5.3:1a,5.4:2a,7.2:2a,8.3:3a,6.1 Plus:2a,7 Plus:2a,8:3a',
  'Asus': 'Zenfone 6:4a,Zenfone Max Pro M1:1a,Zenfone Max M2:1a',
  'Sony': 'Xperia XZ:2a,Xperia XZ2:3a,Xperia XA2:1a',
};

List<Sensi> buildPhones([String extra = '']) {
  final all = <String, Sensi>{};
  catalog.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1]);
    }
  });
  added.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1]);
    }
  });
  fresh.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1]);
    }
  });
  freshOld.forEach((brand, list) {
    for (final item in list.split(',')) {
      final parts = item.split(':');
      final name = fullName(brand, parts[0]);
      all[name] = makeSensi(brand, name, int.parse(parts[1][0]), parts[1][1], old: true);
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
        title: 'Sensi X',
        scaffoldMessengerKey: messengerKey,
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
          buzz();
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
  bool bannerReady = false, busy = false, langOpen = false, justFocused = false;
  int secretTaps = 0;
  final searchNode = FocusNode();

  @override
  void initState() {
    super.initState();
    loadRewarded();
    Interstitials.load();
    Rewards.load();
    loadConfig();
    startMsgWatch();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) ensureNotifications(context);
    });
    searchNode.addListener(() {
      if (searchNode.hasFocus) justFocused = true;
    });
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
    searchNode.dispose();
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

  Future<void> requestPhone() => openChat(context);

  Future<void> shareApp() async {
    if (appUrl.isEmpty) await checkUpdate(context, silent: true);
    final text = '${tr('share_msg')}\n$appUrl'.trim();
    final p = await SharedPreferences.getInstance();
    await p.setInt('shares', (p.getInt('shares') ?? 0) + 1);
    await openLink(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'));
  }

  void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> openCompare() async {
    final p = await SharedPreferences.getInstance();
    final until = p.getInt('cmp_until') ?? 0;
    if (until > DateTime.now().millisecondsSinceEpoch) {
      if (mounted) open(const ComparePage());
      return;
    }
    if (!mounted) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: card,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.compare_arrows, size: 60, color: orange),
            const SizedBox(height: 12),
            Text(tr('compare'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(tr('adv_open'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            FireButton(label: tr('adv_unlock'), onTap: () => Navigator.pop(c, true)),
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('later'))),
          ]),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    Rewards.show(() async {
      await p.setInt('cmp_until', DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch);
      if (mounted) open(const ComparePage());
    });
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
    ).then((_) => Interstitials.afterPhone());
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
    if (!await hasInternet()) {
      toast(tr('need_net'));
      return;
    }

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
              langPanel(),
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
                  onPressed: openAbout,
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

  Widget aboutRow(BuildContext c, IconData icon, String label, VoidCallback onTap) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: panel(),
        child: ListTile(
          leading: Icon(icon, color: orange),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.pop(c);
            onTap();
          },
        ),
      );

  void openAbout() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(height: 22),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: fire,
                boxShadow: [BoxShadow(color: red.withValues(alpha: 0.4), blurRadius: 24)],
              ),
              child: const Icon(Icons.gps_fixed, size: 44, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text('Sensi X', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (++secretTaps < 7) return;
                secretTaps = 0;
                Navigator.pop(c);
                openAdmin(context);
              },
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text('${tr('version')} $versionName', style: const TextStyle(color: Colors.white60)),
              ),
            ),
            const SizedBox(height: 6),
            aboutRow(c, Icons.description_outlined, tr('w_terms'), () => open(const LegalPage(terms: true))),
            aboutRow(c, Icons.privacy_tip_outlined, tr('w_privacy'), () => open(const LegalPage(terms: false))),
            aboutRow(c, Icons.support_agent, tr('contact'), requestPhone),
          ]),
        ),
      ),
    );
  }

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
                      buzz();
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

  Widget topBar() => ValueListenableBuilder<int>(
        valueListenable: configTick,
        builder: (_, __, ___) => Row(
        textDirection: TextDirection.ltr,
        children: [
          const Text('Sensi X', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: orange)),
          const Spacer(),
          if (subTitle().isNotEmpty || isAdminDevice)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Press(
                onTap: () => open(const SubPage()),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: subColor().withValues(alpha: 0.18),
                    border: Border.all(color: subColor().withValues(alpha: 0.6)),
                  ),
                  child: Icon(subActive() ? Icons.verified : Icons.workspace_premium, color: subColor(), size: 20),
                ),
              ),
            ),
          Press(
            onTap: () => setState(() => langOpen = !langOpen),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: orange.withValues(alpha: langOpen ? 1 : 0.5)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(flags[lang.value]!, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(languages[lang.value]!),
                AnimatedRotation(
                  turns: langOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(Icons.arrow_drop_down),
                ),
              ]),
            ),
          ),
        ],
      ));

  // لائحة اللغات: كتهبط بنعومة بحواف مدورة
  Widget langPanel() => AnimatedSize(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        child: !langOpen
            ? const SizedBox(width: double.infinity)
            : Container(
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: orange.withValues(alpha: 0.4)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 18)],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(children: [
                  for (final (i, e) in languages.entries.indexed)
                    Entrance(
                      index: i,
                      child: InkWell(
                        onTap: () {
                          buzz();
                          setLanguage(e.key);
                          setState(() => langOpen = false);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                          color: lang.value == e.key ? orange.withValues(alpha: 0.18) : Colors.transparent,
                          child: Row(children: [
                            Text(flags[e.key]!, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 14),
                            Expanded(child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold))),
                            if (lang.value == e.key) const Icon(Icons.check_circle, color: orange, size: 20),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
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
                      child: const Text('SENSI X',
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
        focusNode: searchNode,
        onTap: () {
          // أول ضغطة كتحدد النص كامل باش تبدا الكتابة من جديد
          if (justFocused) {
            justFocused = false;
            search.selection = TextSelection(baseOffset: 0, extentOffset: search.text.length);
          }
        },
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
            FireButton(label: tr('contact'), onTap: requestPhone),
          ]),
        ),
      for (var i = 0; i < list.length; i++) ...[
        if (i == 5) const Padding(key: ValueKey('ad'), padding: EdgeInsets.only(bottom: 14), child: AdBanner()),
        phoneCard(list[i], i),
      ],
    ];
  }

  Widget phoneCard(Sensi p, int i, {bool animate = true}) {
    final body = Padding(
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
        );
    return animate
        ? Entrance(key: ValueKey(p.name), index: i, child: body)
        : KeyedSubtree(key: ValueKey('fav_${p.name}'), child: body);
  }

  List<Widget> favoriteList() {
    final list = phones.where((p) => favorites.contains(p.name)).toList();
    return [
      if (list.isEmpty)
        Padding(padding: const EdgeInsets.all(30), child: Text(tr('fav_empty'), textAlign: TextAlign.center)),
      for (var i = 0; i < list.length; i++) phoneCard(list[i], i, animate: false),
    ];
  }

  Widget subTile() => ValueListenableBuilder<int>(
        valueListenable: configTick,
        builder: (_, __, ___) {
          final title = subTitle();
          if (title.isEmpty && !isAdminDevice) return const SizedBox.shrink();
          final c = subColor();
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Press(
              onTap: () => open(const SubPage()),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: panel(c.withValues(alpha: 0.6)),
                child: Row(children: [
                  Icon(subActive() ? Icons.verified : Icons.workspace_premium, color: c, size: 30),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Text(title.isEmpty ? tr('sub_noname') : title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  const Icon(Icons.chevron_right),
                ]),
              ),
            ),
          );
        },
      );

  Widget sectionLabel(String key) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 2),
        child: Text(tr(key), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white54)),
      );

  Widget tileBtn(int i, IconData icon, String key, VoidCallback onTap, Color color) => Entrance(
        key: ValueKey('tool$i'),
        index: i,
        child: Press(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: panel(color.withValues(alpha: 0.35)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 9),
              Text(tr(key), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ),
        ),
      );

  Widget tileGrid(List<Widget> tiles) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: tiles,
      );

  List<Widget> toolList() => [
        subTile(),
        sectionLabel('sec_basics'),
        tileGrid([
          tileBtn(0, Icons.phonelink_setup, 'detect', detect, orange),
          tileBtn(9, Icons.compare_arrows, 'compare', openCompare, orange),
          tileBtn(2, Icons.text_fields, 'names', () => Interstitials.then(() => open(const NameMaker())), orange),
          tileBtn(1, Icons.menu_book, 'guide', () => Interstitials.then(() => open(const Guide())), orange),
        ]),
        const SizedBox(height: 18),
        sectionLabel('sec_tools'),
        tileGrid([
          tileBtn(6, Icons.health_and_safety, 'check', () => open(const CheckPage()), gold),
          tileBtn(5, Icons.wifi_tethering, 'ping', () => open(const PingPage()), gold),
          tileBtn(7, Icons.backup, 'backup', () => open(const BackupPage()), gold),
        ]),
        const SizedBox(height: 18),
        sectionLabel('sec_account'),
        tileGrid([
          tileBtn(3, Icons.support_agent, 'contact', requestPhone, Colors.white70),
          tileBtn(4, Icons.share, 'share_app', shareApp, Colors.white70),
          tileBtn(8, Icons.settings, 'settings', () => open(const SettingsPage()), Colors.white70),
        ]),
        const SizedBox(height: 18),
        custom(),
      ];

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
  int adj = 0, yes = 0, no = 0, advUntil = 0;
  String style = 'balanced';
  bool rateReady = false;
  String? voted;

  Sensi get s => widget.s;
  String get adjKey => 'adj_${s.name}';

  @override
  void initState() {
    super.initState();
    buzz(true);
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() {
          adj = p.getInt(adjKey) ?? 0;
          advUntil = p.getInt('adv_until') ?? 0;
        });
      }
    });
    Fb.ensure().then((ok) async {
      if (!ok || !mounted) return;
      final p = await SharedPreferences.getInstance();
      final r = await Fb.rating(s.name);
      Fb.bump(s.name, 'views');
      if (!mounted) return;
      setState(() {
        rateReady = true;
        voted = p.getString('rated_${Fb.key(s.name)}');
        if (r != null) {
          yes = r.$1;
          no = r.$2;
        }
      });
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

  Future<void> vote(bool good) async {
    if (voted != null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('rated_${Fb.key(s.name)}', good ? 'y' : 'n');
    setState(() {
      voted = good ? 'y' : 'n';
      if (good) {
        yes++;
      } else {
        no++;
      }
    });
    Fb.bump(s.name, good ? 'yes' : 'no');
  }

  Widget rateCard() {
    final total = yes + no;
    Widget button(bool good, String label, IconData icon) => Expanded(
          child: Press(
            onTap: () => vote(good),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: panel(voted == (good ? 'y' : 'n') ? gold : Colors.white24),
              child: Column(children: [
                Icon(icon, color: voted == null ? orange : (voted == (good ? 'y' : 'n') ? gold : Colors.white38)),
                const SizedBox(height: 4),
                Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: panel(gold.withValues(alpha: 0.3)),
      child: Column(children: [
        Text(tr('rate_q'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: gold)),
        const SizedBox(height: 12),
        Row(children: [
          button(true, tr('rate_yes'), Icons.thumb_up),
          const SizedBox(width: 12),
          button(false, tr('rate_no'), Icons.thumb_down),
        ]),
        if (total > 0) ...[
          const SizedBox(height: 10),
          Text(tr('rate_stat').replaceAll('%p', '${(yes * 100 / total).round()}').replaceAll('%c', '$total'),
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
        if (voted != null) Text(tr('rate_thanks'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }

  int fix(int v) => (v + adj * 3).clamp(0, 200).toInt();

  bool get unlocked => DateTime.now().millisecondsSinceEpoch < advUntil;

  static const styleOffsets = <String, List<int>>{
    'balanced': [0, 0, 0, 0, 0, 0],
    'close': [6, 6, 3, 0, 0, 5],
    'sniper': [-4, -3, -4, -6, -8, -3],
  };

  int fixAt(int i, int v) {
    final extra = unlocked ? styleOffsets[style]![i] : 0;
    return (v + adj * 3 + extra).clamp(0, 200).toInt();
  }

  void unlock() {
    Rewards.show(() async {
      final p = await SharedPreferences.getInstance();
      advUntil = DateTime.now().millisecondsSinceEpoch + 30 * 60 * 1000;
      await p.setInt('adv_until', advUntil);
      if (mounted) setState(() {});
    });
  }

  Widget styleCard() {
    final open = unlocked;
    Widget chip(String id, String label) => Expanded(
          child: Press(
            onTap: () => setState(() => style = id),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: style == id ? const [red, orange] : const [bg, bg]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: style == id ? Colors.transparent : Colors.white24),
              ),
              child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: panel(open ? orange.withValues(alpha: 0.5) : Colors.white24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.tune, color: orange),
          const SizedBox(width: 10),
          Expanded(child: Text(tr('adv_title'), style: const TextStyle(fontWeight: FontWeight.w900))),
          if (!open) const Icon(Icons.lock_outline, color: gold),
        ]),
        const SizedBox(height: 12),
        if (!open)
          FireButton(label: tr('adv_unlock'), onTap: unlock)
        else ...[
          Row(children: [
            chip('balanced', tr('adv_balanced')),
            chip('close', tr('adv_close')),
            chip('sniper', tr('adv_sniper')),
          ]),
          const SizedBox(height: 8),
          Text(tr('adv_open'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ]),
    );
  }

  List<(String, String)> graphics() => switch (s.ram) {
        'eco' => [(tr('gfx_q'), 'Smooth'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_off'))],
        'mid' => [(tr('gfx_q'), 'Standard'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_off'))],
        _ => [(tr('gfx_q'), 'Ultra'), (tr('gfx_fps'), 'High'), (tr('gfx_shadow'), tr('gfx_opt'))],
      };

  @override
  Widget build(BuildContext context) {
    final bars = <(String, int, Color)>[
      (tr('general'), fixAt(0, s.general), red),
      (tr('reddot'), fixAt(1, s.redDot), orange),
      (tr('x2'), fixAt(2, s.x2), gold),
      (tr('x4'), fixAt(3, s.x4), const Color(0xFFFF5C7A)),
      (tr('sniper'), fixAt(4, s.sniper), const Color(0xFFB45CFF)),
      (tr('look'), fixAt(5, s.look), const Color(0xFF2EC5FF)),
    ];
    String summary() => '${s.name}\n${bars.map((b) => '${b.$1}: ${b.$2}').join('\n')}\n'
        'DPI: ${tr(s.dpi)}\nFire button: ${s.button}%\n'
        '${graphics().map((g) => '${g.$1}: ${g.$2}').join('\n')}'
        '${appUrl.isEmpty ? '' : '\n$appUrl'}';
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
            Entrance(index: 3, child: styleCard()),
            if (rateReady) Entrance(index: 3, child: rateCard()),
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
                  Uri.parse('https://wa.me/?text=${Uri.encodeComponent('${summary()}\nSensi X')}')),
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
              onPressed: () => openChat(context, initial: '${summary()}\n⚠️ '),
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
    c.forward().whenComplete(() async {
      final prefs = await SharedPreferences.getInstance();
      final accepted = prefs.getBool('accepted') ?? false;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => accepted ? const Home() : const Welcome(),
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
                    child: const Text('SENSI X',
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
const appVersion = 13;
const versionName = '4.0.7';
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

Future<void> checkUpdate(BuildContext? context, {bool silent = false}) async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final request = await client.getUrl(Uri.parse(updateUrl));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    client.close();
    final data = jsonDecode(body) as Map<String, dynamic>;
    requestForm = (data['form'] ?? '').toString().trim();
    appUrl = (data['url'] ?? '').toString().trim();
    fbKey = (data['fb_key'] ?? '').toString().trim();
    fbProject = (data['fb_project'] ?? '').toString().trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fb_key', fbKey);
    await prefs.setString('fb_project', fbProject);
    if (silent || context == null || (data['version'] as int) <= appVersion || !context.mounted) return;
    final link = (data['url'] ?? '') as String;
    final message = (data[lang.value] ?? data['en'] ?? tr('update')) as String;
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

const premiumFrames = <String>[
  '▰▰ {n} ▰▰', '༺ {n} ༻', '꧁⎝ {n} ⎠꧂', '𓆩♡𓆪 {n}', '⌬ {n} ⌬', '⫷ {n} ⫸', '❮❮ {n} ❯❯', '✧･ﾟ: *{n}*:･ﾟ✧',
  '▛ {n} ▟', '◈ {n} ◈', '⟅ {n} ⟆', '☄ {n} ☄', '⛓ {n} ⛓', '⟬ {n} ⟭', '𖤍 {n} 𖤍', '✦ {n} ✦ ᴾᴿᴼ',
  '⚚ {n} ⚚', '☬ {n} ☬', '⸸ {n} ⸸', '❝ {n} ❞',
];

List<String> premiumStyles(String name) =>
    [for (var i = 0; i < premiumFrames.length; i++) premiumFrames[i].replaceAll('{n}', styled(name, i % 10))];

// أكثر من 200 زخرفة إضافية (كتتفتح بإعلان)
List<String> moreStyles(String name) => [
      for (var a = 0; a < alphabets.length; a++)
        for (var f = 0; f < 14; f++) frames[(a * 5 + f * 5) % frames.length].replaceAll('{n}', styled(name, a)),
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
  bool onlyFavorites = false, unlocked = false;
  List<String> online = [];
  final favorites = <String>[];

  @override
  void initState() {
    super.initState();
    Rewards.load();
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
      unlocked = (p.getInt('premium_until') ?? 0) > DateTime.now().millisecondsSinceEpoch;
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

  void unlock() {
    Rewards.show(() async {
      final p = await SharedPreferences.getInstance();
      await p.setInt('premium_until', DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch);
      if (mounted) setState(() => unlocked = true);
    });
  }

  void random() {
    const words = ['Ghost', 'Shadow', 'Killer', 'Sniper', 'Dragon', 'Wolf', 'Joker', 'Venom', 'Ninja', 'Hunter',
      'Falcon', 'Reaper', 'Storm', 'Toxic', 'Legend', 'Atlas', 'Zoro', 'Blaze', 'Phantom', 'King'];
    final r = Random();
    final word = words[r.nextInt(words.length)];
    buzz(true);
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
    final everything = <String>{
      if (unlocked) ...premiumStyles(name),
      ...allStyles(name, online),
      if (unlocked) ...moreStyles(name),
    }.toList();
    final list = onlyFavorites ? favorites : (unlocked ? everything : everything.take(10).toList());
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
            if (!unlocked && !onlyFavorites)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: panel(gold.withValues(alpha: 0.5)),
                child: Column(children: [
                  Row(children: [
                    const Icon(Icons.lock, color: gold),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tr('names_lock'), style: const TextStyle(fontWeight: FontWeight.w900, color: gold))),
                  ]),
                  const SizedBox(height: 10),
                  FireButton(label: tr('unlock'), onTap: unlock),
                ]),
              ),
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

  static int phoneViews = 0;

  // كيطلع إعلان فيديو كل 3 تيليفونات كيتشافو (بعد ما كيرجع المستعمل)
  static void afterPhone() {
    phoneViews++;
    final a = ad;
    if (phoneViews % 3 != 0 || a == null) {
      if (a == null) load();
      return;
    }
    ad = null;
    a.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (x) {
        x.dispose();
        load();
      },
      onAdFailedToShowFullScreenContent: (x, _) {
        x.dispose();
        load();
      },
    );
    a.show();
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
  final tipLang = const ['ar', 'en', 'fr'].indexOf(lang.value);
  final text = tips[day.abs() % tips.length][tipLang < 0 ? 1 : tipLang];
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

  write('SENSI X', 60, 72, orange);
  write(title, 180, 48, Colors.white);
  for (var i = 0; i < rows.length; i++) {
    final y = 300.0 + i * 105.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(50, y, w - 100, 90), const Radius.circular(24)),
        Paint()..color = card);
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    write(rows[i].$1, y + 14, 36, Colors.white70, align: TextAlign.start, direction: direction);
    write(rows[i].$2, y + 12, 40, rows[i].$3, align: TextAlign.end, direction: direction);
  }
  write('🎯 Sensi X', h - 100, 36, gold);

  final image = await recorder.endRecording().toImage(w.toInt(), h.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final file = File('${Directory.systemTemp.path}/sensi_pro.png');
  await file.writeAsBytes(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  await SharePlus.instance.share(ShareParams(
      text: appUrl.isEmpty ? null : '${tr('share_msg')}\n$appUrl',
      files: [XFile(file.path, mimeType: 'image/png')]));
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

// ===== إعدادات عن بعد (config.json) + الاشتراك بالأكواد =====
const configUrl = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main/config.json';
Map<String, dynamic> cfg = {};
int subUntil = 0;
bool isAdminDevice = false;
final configTick = ValueNotifier<int>(0);
final codePattern = RegExp(r'\b[A-Z0-9]{2,8}-[A-Z0-9]{6}\b');

Map<String, dynamic> subCfg() {
  final v = cfg['sub'];
  return v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
}

String subTitle() => '${subCfg()['title'] ?? ''}'.trim();
bool subActive() => subUntil > DateTime.now().millisecondsSinceEpoch;

Color subColor() {
  final h = '${subCfg()['color'] ?? ''}'.replaceAll('#', '').trim();
  final n = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
  return n == null ? orange : Color(n);
}

// السعر حسب بلد الهاتف: سطر لكل بلد (MA=50 درهم) وسطر default
String subPrice() {
  final country = (WidgetsBinding.instance.platformDispatcher.locale.countryCode ?? '').toUpperCase();
  var fallback = '';
  for (final line in '${subCfg()['prices'] ?? ''}'.split('\n')) {
    final eq = line.indexOf('=');
    if (eq < 1) continue;
    final k = line.substring(0, eq).trim().toUpperCase();
    final v = line.substring(eq + 1).trim();
    if (k == country) return v;
    if (k == 'DEFAULT') fallback = v;
  }
  return fallback;
}

Future<void> loadConfig() async {
  final text = await fetchText('$configUrl?t=${DateTime.now().millisecondsSinceEpoch}');
  if (text == null) return;
  try {
    final data = jsonDecode(text);
    if (data is Map<String, dynamic>) {
      cfg = data;
      final p = await SharedPreferences.getInstance();
      await p.setString('cfg', text);
      configTick.value++;
    }
  } catch (_) {}
}

String makeCode(String prefix) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  final p = prefix.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  return '${p.isEmpty ? 'SX' : p}-${List.generate(6, (_) => chars[r.nextInt(chars.length)]).join()}';
}

Future<String> activateCode(String raw) async {
  final (res, until) = await Fb.redeem(raw);
  if (res == 'ok') {
    if (until <= DateTime.now().millisecondsSinceEpoch) return tr('sub_expired');
    final p = await SharedPreferences.getInstance();
    await p.setInt('sub_until', until);
    subUntil = until;
    configTick.value++;
    return tr('sub_ok');
  }
  return switch (res) {
    'used' => tr('sub_used'),
    'offline' => tr('chat_off'),
    _ => tr('sub_bad'),
  };
}

class SubPage extends StatefulWidget {
  final bool? preview;
  const SubPage({super.key, this.preview});
  @override
  State<SubPage> createState() => _SubPageState();
}

class _SubPageState extends State<SubPage> {
  final code = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> activate() async {
    if (busy) return;
    setState(() => busy = true);
    final msg = await activateCode(code.text);
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget block(Map b, Color color) => blockWidget(b, color);

  String dateText(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: configTick,
        builder: (_, __, ___) {
          final title = subTitle();
          final color = subColor();
          final price = subPrice();
          final isActive = widget.preview ?? subActive();
          final activeList = (subCfg()['active_blocks'] as List?) ?? const [];
          final showActive = isActive && activeList.isNotEmpty;
          final list = showActive ? activeList : ((subCfg()['blocks'] as List?) ?? const []);
          return Scaffold(
            appBar: AppBar(title: Text(title.isEmpty ? tr('sub_noname') : title), backgroundColor: bg),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              if (isActive)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: panel(Colors.greenAccent.withValues(alpha: 0.6)),
                  child: Column(children: [
                    Text(tr('sub_active'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    if (subUntil > 0) ...[
                      const SizedBox(height: 4),
                      Text('${tr('sub_until')} ${dateText(subUntil)}', style: const TextStyle(color: Colors.white70)),
                    ],
                  ]),
                ),
              if (price.isNotEmpty && !showActive)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: panel(color.withValues(alpha: 0.6)),
                  child: Column(children: [
                    Text(tr('sub_price'), style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(price, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: color)),
                  ]),
                ),
              for (final b in list)
                if (b is Map) block(b, color),
              if (!showActive) ...[
              const SizedBox(height: 10),
              FireButton(
                label: tr('sub_want'),
                onTap: () => openChat(context, initial: '${tr('sub_msg')} $title $price\n'),
              ),
              const SizedBox(height: 24),
              Text(tr('sub_code'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: code,
                textCapitalization: TextCapitalization.characters,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, letterSpacing: 2),
                decoration: InputDecoration(
                  hintText: 'XX-XXXXXX',
                  filled: true,
                  fillColor: card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: activate,
                child: busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(tr('sub_activate')),
              ),
              ],
            ]),
          );
        },
      );
}

// ===== أدوات مشتركة: الألوان، الإنترنت، التنبيه =====
final messengerKey = GlobalKey<ScaffoldMessengerState>();

void toast(String text) => messengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));

Future<bool> hasInternet() async {
  for (final host in const ['google.com', 'cloudflare.com']) {
    try {
      final r = await InternetAddress.lookup(host).timeout(const Duration(seconds: 3));
      if (r.isNotEmpty && r.first.rawAddress.isNotEmpty) return true;
    } catch (_) {}
  }
  return false;
}

List<int>? parseRgb(String h) {
  final x = h.replaceAll('#', '').trim();
  if (x.length != 6) return null;
  final n = int.tryParse(x, radix: 16);
  if (n == null) return null;
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

Color? parseHex(String h) {
  final r = parseRgb(h);
  return r == null ? null : Color.fromARGB(255, r[0], r[1], r[2]);
}

String toHex(int r, int g, int b) => [r, g, b].map((v) => v.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

Color onColor(Color c) => c.computeLuminance() > 0.6 ? Colors.black : Colors.white;

// ===== الترجمة التلقائية: كيكتب المدير بالعربية وكل واحد كيقرا بلغتو =====
Future<String> translateLine(String line, String target) async {
  if (line.trim().isEmpty) return line;
  final url =
      'https://translate.googleapis.com/translate_a/single?client=gtx&sl=ar&tl=$target&dt=t&q=${Uri.encodeComponent(line)}';
  final raw = await fetchText(url);
  if (raw == null) return line;
  try {
    final data = jsonDecode(raw);
    final sb = StringBuffer();
    for (final seg in (data[0] as List)) {
      sb.write(seg[0]);
    }
    final out = sb.toString();
    return out.trim().isEmpty ? line : out;
  } catch (_) {
    return line;
  }
}

Future<String> translateText(String text, String target) async {
  if (target == 'ar' || text.trim().isEmpty) return text;
  final parts = await Future.wait(text.split('\n').map((l) => translateLine(l, target)));
  return parts.join('\n');
}

// كيترجم نص واحد لكل اللغات ف نفس الوقت، وكيرجع غير اللي تبدلات فعلا
Future<Map<String, String>> translateAll(String text) async {
  if (text.trim().isEmpty) return {};
  final codes = languages.keys.where((c) => c != 'ar').toList();
  final results = await Future.wait(codes.map((c) => translateText(text, c)));
  final map = <String, String>{};
  for (var i = 0; i < codes.length; i++) {
    if (results[i].trim().isNotEmpty && results[i] != text) map[codes[i]] = results[i];
  }
  return map;
}

// كيزيد الترجمات لقطعة وحدة (v / d / x) قبل النشر
Future<Map<String, String>> withTranslations(Map<String, String> b) async {
  final out = Map<String, String>.from(b);
  const fields = ['v', 'd', 'x'];
  final maps = await Future.wait(fields.map((k) {
    final val = (b[k] ?? '').trim();
    return val.isEmpty ? Future.value(<String, String>{}) : translateAll(val);
  }));
  for (var i = 0; i < fields.length; i++) {
    final k = fields[i];
    if (maps[i].isEmpty) {
      out.remove('${k}L');
    } else {
      out['${k}L'] = jsonEncode(maps[i]);
    }
  }
  return out;
}

// كيرجع النص بلغة القارئ إلا كانت ترجمة محفوظة، وإلا كيرجع الأصل
String loc(Map b, String key) {
  final v = '${b[key] ?? ''}';
  if (v.isEmpty || lang.value == 'ar') return v;
  final raw = b['${key}L'];
  if (raw == null) return v;
  try {
    final m = jsonDecode('$raw');
    if (m is Map) {
      final t = m[lang.value];
      if (t is String && t.trim().isNotEmpty) return t;
    }
  } catch (_) {}
  return v;
}

const palette = <int>[
  0xFFFF3B30, 0xFFFF7A00, 0xFFFF9F0A, 0xFFFFC400, 0xFFFFD60A, 0xFF34C759, 0xFF30D158, 0xFF00C7BE, 0xFF64D2FF, 0xFF32ADE6,
  0xFF007AFF, 0xFF0A84FF, 0xFF5856D6, 0xFFAF52DE, 0xFFBF5AF2, 0xFFFF2D55, 0xFFA2845E, 0xFF8E8E93, 0xFFFFFFFF, 0xFF000000,
];

// منتقي الألوان: ألوان جاهزة + 3 منزلقات. كيرجع '' للون الافتراضي، وnull إلى تسدات النافذة
Future<String?> pickColor(BuildContext context, String current) {
  final start = parseRgb(current) ?? [255, 122, 0];
  var r = start[0], g = start[1], b = start[2];
  return showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: Text(tr('pick_color')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 54,
              decoration: BoxDecoration(color: Color.fromARGB(255, r, g, b), borderRadius: BorderRadius.circular(14)),
            ),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in palette)
                GestureDetector(
                  onTap: () => set(() {
                    r = (p >> 16) & 255;
                    g = (p >> 8) & 255;
                    b = p & 255;
                  }),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: Color(p), shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            Slider(value: r.toDouble(), min: 0, max: 255, activeColor: Colors.red, onChanged: (v) => set(() => r = v.round())),
            Slider(value: g.toDouble(), min: 0, max: 255, activeColor: Colors.green, onChanged: (v) => set(() => g = v.round())),
            Slider(value: b.toDouble(), min: 0, max: 255, activeColor: Colors.blue, onChanged: (v) => set(() => b = v.round())),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, ''), child: Text(tr('color_default'))),
          FilledButton(onPressed: () => Navigator.pop(c, toHex(r, g, b)), child: Text(tr('ok'))),
        ],
      ),
    ),
  );
}

// ===== القطع الجاهزة =====
double numOf(Map b, String k, double d) => double.tryParse('${b[k] ?? ''}') ?? d;

bool isLatin(String s) {
  final m = RegExp(r'[A-Za-z\u0600-\u06FF]').firstMatch(s);
  return m != null && RegExp(r'[A-Za-z]').hasMatch(m.group(0)!);
}

TextAlign alignOf(Map b, [String d = 's']) => switch ('${b['al'] ?? d}') {
      'c' => TextAlign.center,
      'e' => TextAlign.end,
      _ => TextAlign.start,
    };

Widget txt(String s, TextStyle style, {TextAlign align = TextAlign.start}) =>
    Text(s, textDirection: isLatin(s) ? TextDirection.ltr : null, textAlign: align, style: style);

// كل سطر كيتحدد اتجاهو بوحدو، باش النقطة والأرقام يجيو فبلاصتهم
Widget lines(String s, TextStyle style, {TextAlign align = TextAlign.start}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in s.split('\n'))
          l.trim().isEmpty ? SizedBox(height: (style.fontSize ?? 14) * 0.6) : txt(l, style, align: align),
      ],
    );

Widget blockWidget(Map b, Color accent) {
  final t = '${b['t']}';
  final v = loc(b, 'v'), d = loc(b, 'd'), u = '${b['u'] ?? ''}', x = loc(b, 'x');
  final c = parseHex('${b['c'] ?? ''}');
  void go() {
    final uri = Uri.tryParse(u.trim());
    if (uri != null && uri.hasScheme) openLink(uri);
  }

  if (t == 'heading') {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: lines(v, TextStyle(fontSize: numOf(b, 'fs', 20), fontWeight: FontWeight.w900, color: c ?? gold), align: alignOf(b)),
    );
  }
  if (t == 'link') {
    final base = c ?? accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
            backgroundColor: base, foregroundColor: onColor(base), minimumSize: const Size.fromHeight(48)),
        icon: const Icon(Icons.open_in_new),
        label: Text(v, textDirection: isLatin(v) ? TextDirection.ltr : null),
        onPressed: go,
      ),
    );
  }
  if (t == 'card') {
    final base = c ?? gold;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: u.trim().isEmpty ? null : go,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: base.withValues(alpha: 0.8), width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          lines(v, TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: base)),
          if (d.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            lines(d, const TextStyle(fontSize: 14, height: 1.5, color: Colors.white70)),
          ],
        ]),
      ),
    );
  }
  if (t == 'banner') {
    final base = c ?? orange;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [base, base.withValues(alpha: 0.75)]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: lines(v, TextStyle(fontSize: numOf(b, 'fs', 16), fontWeight: FontWeight.bold, color: onColor(base)),
          align: alignOf(b, 'c')),
    );
  }
  if (t == 'plan') {
    final base = c ?? accent;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: base.withValues(alpha: 0.8), width: 1.6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (x.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(10)),
              child: Text(x, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: onColor(base))),
            ),
          ),
        Row(children: [
          Expanded(child: txt(v, const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          Text(d, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: base)),
        ]),
        if (u.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: base, foregroundColor: onColor(base), minimumSize: const Size.fromHeight(46)),
            onPressed: go,
            child: Text(tr('sub_pay')),
          ),
        ],
      ]),
    );
  }
  if (t == 'offer') {
    return CountdownBox(title: v, text: d, endMs: int.tryParse(u) ?? 0, color: c ?? red);
  }
  if (t == 'image') {
    if (u.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          u.trim(),
          height: numOf(b, 'fs', 160),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
  if (t == 'space') return SizedBox(height: numOf(b, 'fs', 16));
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: lines(v, TextStyle(fontSize: numOf(b, 'fs', 15), height: 1.6, color: c), align: alignOf(b)),
  );
}

class CountdownBox extends StatefulWidget {
  final String title, text;
  final int endMs;
  final Color color;
  const CountdownBox({super.key, required this.title, required this.text, required this.endMs, required this.color});
  @override
  State<CountdownBox> createState() => _CountdownBoxState();
}

class _CountdownBoxState extends State<CountdownBox> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final left = widget.endMs - DateTime.now().millisecondsSinceEpoch;
    if (left <= 0) return const SizedBox.shrink();
    final d = Duration(milliseconds: left);
    final clock = '${d.inDays > 0 ? '${d.inDays}d ' : ''}${two(d.inHours % 24)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    final base = widget.color;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: base, width: 1.6),
        boxShadow: [BoxShadow(color: base.withValues(alpha: 0.25), blurRadius: 16)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (widget.title.trim().isNotEmpty)
          lines(widget.title, TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: base), align: TextAlign.center),
        if (widget.text.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          lines(widget.text, const TextStyle(fontSize: 14, color: Colors.white70), align: TextAlign.center),
        ],
        const SizedBox(height: 10),
        Text(clock,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2, color: base)),
      ]),
    );
  }
}

// ===== نافذة تعديل قطعة (فيها معاينة حية) =====
class BlockForm extends StatefulWidget {
  final Map<String, String> initial;
  final Color accent;
  const BlockForm({super.key, required this.initial, required this.accent});
  @override
  State<BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends State<BlockForm> {
  late final Map<String, String> m = Map<String, String>.from(widget.initial);
  final ctl = <String, TextEditingController>{};
  bool uploading = false;

  Future<void> pickImage() async {
    if (!await hasInternet()) return toast(tr('need_net'));
    final p = await SharedPreferences.getInstance();
    final token = p.getString('admin_token') ?? '';
    if (token.isEmpty) return toast(tr('adm_need_token'));
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1280, imageQuality: 72);
    if (picked == null) return;
    setState(() => uploading = true);
    try {
      final bytes = await picked.readAsBytes();
      final name = 'images/img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await GitHub(token).writeBytes(name, bytes);
      setState(() {
        m['u'] = url;
        ctl['u']?.text = url;
      });
    } catch (e) {
      toast('$e');
    }
    if (mounted) setState(() => uploading = false);
  }

  String get t => m['t'] ?? 'text';

  @override
  void dispose() {
    for (final c in ctl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(String key, String label, {int lines = 1, bool ltr = false}) {
    final controller = ctl.putIfAbsent(key, () => TextEditingController(text: m[key] ?? ''));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        minLines: lines,
        maxLines: lines == 1 ? 1 : 6,
        textDirection: ltr ? TextDirection.ltr : null,
        onChanged: (v) => setState(() => m[key] = v),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget colorRow(String label) {
    final col = parseHex(m['c'] ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        title: Text(label),
        trailing: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: col ?? widget.accent,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white38),
          ),
          child: col == null ? const Icon(Icons.auto_awesome, size: 18, color: Colors.white70) : null,
        ),
        onTap: () async {
          final r = await pickColor(context, m['c'] ?? '');
          if (r == null) return;
          setState(() {
            if (r.isEmpty) {
              m.remove('c');
            } else {
              m['c'] = r;
            }
          });
        },
      ),
    );
  }

  Widget sizeRow(String label, double min, double max, double def) {
    final v = (double.tryParse(m['fs'] ?? '') ?? def).clamp(min, max).toDouble();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label: ${v.round()}'),
      Slider(value: v, min: min, max: max, activeColor: orange, onChanged: (x) => setState(() => m['fs'] = '${x.round()}')),
    ]);
  }

  Widget alignRow(String def) {
    final cur = m['al'] ?? def;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(spacing: 8, children: [
        for (final (k, key) in [('s', 'al_s'), ('c', 'al_c'), ('e', 'al_e')])
          ChoiceChip(label: Text(tr(key)), selected: cur == k, onSelected: (_) => setState(() => m['al'] = k)),
      ]),
    );
  }

  Future<void> pickEnd() async {
    final now = DateTime.now();
    final day = await showDatePicker(
        context: context, initialDate: now.add(const Duration(days: 1)), firstDate: now, lastDate: now.add(const Duration(days: 365)));
    if (day == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 23, minute: 59));
    if (time == null) return;
    setState(() => m['u'] = DateTime(day.year, day.month, day.day, time.hour, time.minute).millisecondsSinceEpoch.toString());
  }

  Widget endRow() {
    final ms = int.tryParse(m['u'] ?? '') ?? 0;
    final label = ms == 0 ? tr('f_pick_end') : DateTime.fromMillisecondsSinceEpoch(ms).toString().substring(0, 16);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.event),
        label: Text('${tr('f_end')}: $label', textDirection: TextDirection.ltr),
        onPressed: pickEnd,
      ),
    );
  }

  List<Widget> fields() {
    switch (t) {
      case 'heading':
        return [field('v', tr('f_title'), lines: 2), colorRow(tr('f_color')), sizeRow(tr('f_size'), 12, 40, 20), alignRow('s')];
      case 'link':
        return [field('v', tr('adm_sub_label')), field('u', 'https://...', ltr: true), colorRow(tr('f_color'))];
      case 'card':
        return [
          field('v', tr('f_title'), lines: 2),
          field('d', tr('f_text'), lines: 3),
          field('u', 'https://...', ltr: true),
          colorRow(tr('f_color')),
        ];
      case 'banner':
        return [field('v', tr('f_text'), lines: 3), colorRow(tr('f_color')), sizeRow(tr('f_size'), 12, 32, 16), alignRow('c')];
      case 'plan':
        return [
          field('v', tr('f_plan_name')),
          field('d', tr('sub_price'), ltr: true),
          field('x', tr('f_badge')),
          field('u', 'https://...', ltr: true),
          colorRow(tr('f_color')),
        ];
      case 'offer':
        return [field('v', tr('f_title')), field('d', tr('f_text'), lines: 2), endRow(), colorRow(tr('f_color'))];
      case 'image':
        return [
          if (uploading) const Padding(padding: EdgeInsets.only(bottom: 10), child: LinearProgressIndicator(color: orange)),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: Text(tr('f_pick_img')),
              onPressed: uploading ? null : pickImage,
            ),
          ),
          field('u', tr('f_img'), ltr: true),
          sizeRow(tr('f_height'), 80, 400, 160),
        ];
      case 'space':
        return [sizeRow(tr('f_height'), 4, 120, 16)];
      default:
        return [field('v', tr('f_text'), lines: 4), colorRow(tr('f_color')), sizeRow(tr('f_size'), 10, 30, 15), alignRow('s')];
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Map<String, String>>(
        canPop: false,
        onPopInvokedWithResult: (didPop, r) {
          if (!didPop) Navigator.pop(context, result());
        },
        child: Scaffold(
          appBar: AppBar(title: Text(tr('blk_$t')), backgroundColor: bg, actions: [
            IconButton(
              icon: const Icon(Icons.check_circle, color: orange),
              onPressed: () => Navigator.pop(context, result()),
            ),
          ]),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: panel(),
              child: blockWidget(m, widget.accent),
            ),
            const SizedBox(height: 16),
            ...fields(),
          ]),
        ),
      );

  // زر الرجوع ديال الهاتف أو سهم الرجوع فالأعلى خاصهم يحفظو هوما زادة،
  // وإلا كيضيع كلشي كتب فيه المدير بلا ما يبان ليه أي خطأ
  Map<String, String> result() =>
      Map<String, String>.fromEntries(m.entries.where((e) => e.value.isNotEmpty || e.key == 't'));
}

// ===== محرر الاشتراك (للمدير فقط): كيكتب config.json ف GitHub =====
const pieceTypes = <(String, IconData)>[
  ('plan', Icons.workspace_premium),
  ('offer', Icons.timer),
  ('banner', Icons.campaign),
  ('card', Icons.crop_square),
  ('heading', Icons.title),
  ('text', Icons.notes),
  ('link', Icons.link),
  ('image', Icons.image),
  ('space', Icons.space_bar),
];

Map<String, String> pieceDefaults(String type) => switch (type) {
      'banner' => {'t': type, 'c': 'FF7A00'},
      'plan' => {'t': type, 'c': 'FF7A00'},
      'card' => {'t': type, 'c': 'FFC400'},
      'offer' => {'t': type, 'c': 'FF3B30'},
      _ => {'t': type},
    };

class SubEditor extends StatefulWidget {
  final String token;
  const SubEditor({super.key, required this.token});
  @override
  State<SubEditor> createState() => _SubEditorState();
}

class _SubEditorState extends State<SubEditor> {
  final title = TextEditingController();
  final days = TextEditingController(text: '30');
  final prefix = TextEditingController(text: 'SX');
  final color = TextEditingController();
  final prices = TextEditingController();
  List<Map<String, String>> visitorList = [], activeList = [], blocks = [];
  Map<String, dynamic> full = {};
  bool busy = true, loaded = false, editActive = false;
  String publishedJson = '';

  GitHub get gh => GitHub(widget.token);

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    stash();
    for (final c in [title, days, prefix, color, prices]) {
      c.dispose();
    }
    super.dispose();
  }

  void say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // كيحفظ المسودة ف التيليفون (وكيتعاود ملي كتخرج من الصفحة)
  void stash() {
    if (!loaded) return;
    final now = jsonEncode(draft());
    SharedPreferences.getInstance().then((p) {
      if (now == publishedJson) {
        p.remove('cfg_draft');
      } else {
        p.setString('cfg_draft', now);
      }
    });
  }

  void apply(Map<String, dynamic> sub) {
    title.text = '${sub['title'] ?? ''}';
    days.text = '${sub['days'] ?? 30}';
    prefix.text = '${sub['prefix'] ?? 'SX'}';
    color.text = '${sub['color'] ?? ''}';
    prices.text = '${sub['prices'] ?? ''}';
    List<Map<String, String>> read(String key) {
      final out = <Map<String, String>>[];
      for (final b in (sub[key] as List? ?? [])) {
        if (b is Map) out.add({for (final e in b.entries) '${e.key}': '${e.value}'});
      }
      return out;
    }

    visitorList = read('blocks');
    activeList = read('active_blocks');
    blocks = editActive ? activeList : visitorList;
  }

  Future<void> load() async {
    if (mounted) setState(() => busy = true);
    try {
      final (text, _) = await gh.read('config.json');
      full = {};
      if (text.trim().isNotEmpty) {
        final d = jsonDecode(text);
        if (d is Map<String, dynamic>) full = d;
      }
      final sub = full['sub'] is Map ? Map<String, dynamic>.from(full['sub'] as Map) : <String, dynamic>{};
      apply(sub);
      publishedJson = jsonEncode(draft());
      loaded = true;
      final p = await SharedPreferences.getInstance();
      final saved = p.getString('cfg_draft');
      if (saved != null && saved != publishedJson && mounted) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            content: Text(tr('adm_draft_ask')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('adm_no'))),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_yes'))),
            ],
          ),
        );
        if (ok == true) {
          final d = jsonDecode(saved);
          if (d is Map<String, dynamic>) apply(d);
        } else {
          await p.remove('cfg_draft');
        }
      }
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Map<String, dynamic> draft() => {
        'title': title.text.trim(),
        'days': int.tryParse(days.text.trim()) ?? 30,
        'prefix': prefix.text.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''),
        'color': color.text.trim(),
        'prices': prices.text.trim(),
        'blocks': visitorList,
        'active_blocks': activeList,
      };

  // كيحفظ النسخة القديمة (آخر 10) قبل ما ينشر الجديدة
  Future<void> pushHistory(String oldText) async {
    final (text, sha) = await gh.read('config_history.json');
    var list = <dynamic>[];
    if (text.trim().isNotEmpty) {
      final d = jsonDecode(text);
      if (d is List) list = d;
    }
    list.insert(0, {'t': DateTime.now().millisecondsSinceEpoch, 'd': oldText});
    if (list.length > 10) list = list.sublist(0, 10);
    await gh.write('config_history.json', jsonEncode(list), sha);
  }

  Future<void> publish() async {
    if (!loaded || busy) return;
    final n = int.tryParse(days.text.trim());
    if (n == null || n < 1) return say(tr('adm_sub_days'));
    setState(() => busy = true);
    try {
      visitorList = await Future.wait(visitorList.map(withTranslations));
      activeList = await Future.wait(activeList.map(withTranslations));
      blocks = editActive ? activeList : visitorList;
      final (oldText, sha) = await gh.read('config.json');
      if (oldText.trim().isNotEmpty) await pushHistory(oldText);
      final next = Map<String, dynamic>.from(full)..['sub'] = draft();
      await gh.write('config.json', const JsonEncoder.withIndent('  ').convert(next), sha);
      full = next;
      cfg = next;
      publishedJson = jsonEncode(draft());
      final p = await SharedPreferences.getInstance();
      await p.setString('cfg', jsonEncode(next));
      await p.remove('cfg_draft');
      configTick.value++;
      say(tr('adm_saved'));
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> showHistory() async {
    if (busy) return;
    setState(() => busy = true);
    var list = <dynamic>[];
    try {
      final (text, _) = await gh.read('config_history.json');
      if (text.trim().isNotEmpty) {
        final d = jsonDecode(text);
        if (d is List) list = d;
      }
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
    if (!mounted) return;
    if (list.isEmpty) return say(tr('adm_no_history'));
    final pick = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: card,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (var i = 0; i < list.length; i++)
            ListTile(
              leading: const Icon(Icons.history, color: orange),
              title: Text(
                DateTime.fromMillisecondsSinceEpoch(int.tryParse('${(list[i] as Map)['t']}') ?? 0).toString().substring(0, 16),
                textDirection: TextDirection.ltr,
              ),
              onTap: () => Navigator.pop(c, i),
            ),
        ]),
      ),
    );
    if (pick == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(tr('adm_restore_q')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('adm_no'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_yes'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => busy = true);
    try {
      final text = '${(list[pick] as Map)['d']}';
      final d = jsonDecode(text);
      if (d is! Map<String, dynamic>) throw 'Bad version';
      final (cur, sha) = await gh.read('config.json');
      if (cur.trim().isNotEmpty) await pushHistory(cur);
      await gh.write('config.json', text, sha);
      final p = await SharedPreferences.getInstance();
      await p.setString('cfg', text);
      await p.remove('cfg_draft');
      cfg = d;
      configTick.value++;
      await load();
      say(tr('adm_restored'));
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> preview() async {
    final backup = cfg;
    cfg = {...full, 'sub': draft()};
    configTick.value++;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => SubPage(preview: editActive)));
    cfg = backup;
    configTick.value++;
  }

  Future<void> addBlock() async {
    final type = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(12), children: [
          for (final (kind, icon) in pieceTypes)
            ListTile(
              leading: Icon(icon, color: orange, size: 30),
              title: Text(tr("blk_$kind"), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tr("blk_d_$kind")),
              onTap: () => Navigator.pop(c, kind),
            ),
        ]),
      ),
    );
    if (type == null || !mounted) return;
    final made = await Navigator.push<Map<String, String>>(
        context, MaterialPageRoute(builder: (_) => BlockForm(initial: pieceDefaults(type), accent: subColor())));
    if (made != null && mounted) setState(() => blocks.add(made));
  }

  Future<void> editBlock(int i) async {
    final made = await Navigator.push<Map<String, String>>(
        context, MaterialPageRoute(builder: (_) => BlockForm(initial: blocks[i], accent: subColor())));
    if (made != null && mounted) setState(() => blocks[i] = made);
  }

  Widget fld(TextEditingController c, String label, {int lines = 1, bool ltr = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          minLines: lines,
          maxLines: lines == 1 ? 1 : 8,
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      );

  Widget colorTile() => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          title: Text(tr('adm_sub_color')),
          trailing: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: parseHex(color.text) ?? orange, shape: BoxShape.circle, border: Border.all(color: Colors.white38)),
          ),
          onTap: () async {
            final r = await pickColor(context, color.text);
            if (r != null) setState(() => color.text = r);
          },
        ),
      );

  Widget ib(IconData icon, VoidCallback? onTap) =>
      IconButton(icon: Icon(icon, size: 20), onPressed: onTap, visualDensity: VisualDensity.compact);

  Widget blockRow(int i) {
    final b = blocks[i];
    final t = b['t'] ?? 'text';
    final preview = (b['v'] ?? '').isNotEmpty ? b['v']! : (b['u'] ?? '');
    return Container(
      key: ObjectKey(b),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: panel(parseHex(b['c'] ?? '')?.withValues(alpha: 0.7)),
      child: Row(children: [
        ReorderableDragStartListener(
          index: i,
          child: const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.drag_handle, color: Colors.white54)),
        ),
        Expanded(
          child: InkWell(
            onTap: () => editBlock(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('blk_$t'), style: const TextStyle(fontWeight: FontWeight.bold, color: orange, fontSize: 12)),
                Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ),
        ),
        ib(Icons.copy, () => setState(() => blocks.insert(i + 1, Map<String, String>.from(b)))),
        ib(Icons.delete_outline, () => setState(() => blocks.removeAt(i))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('adm_sub')), backgroundColor: bg, actions: [
          IconButton(
              icon: const Icon(Icons.visibility, color: orange), tooltip: tr('sub_preview'), onPressed: loaded ? preview : null),
          IconButton(icon: const Icon(Icons.history, color: orange), tooltip: tr('adm_history'), onPressed: showHistory),
          IconButton(
            icon: const Icon(Icons.bookmark_add, color: orange),
            tooltip: tr('adm_draft_btn'),
            onPressed: loaded
                ? () {
                    stash();
                    say(tr('adm_draft_saved'));
                  }
                : null,
          ),
          IconButton(
              icon: const Icon(Icons.cloud_upload, color: orange), tooltip: tr('adm_publish'), onPressed: loaded ? publish : null),
        ]),
        body: !loaded
            ? Center(
                child: busy
                    ? const CircularProgressIndicator(color: orange)
                    : FilledButton(onPressed: load, child: Text(tr('adm_read'))))
            : ListView(padding: const EdgeInsets.all(16), children: [
                if (busy) const Padding(padding: EdgeInsets.only(bottom: 12), child: LinearProgressIndicator(color: orange)),
                fld(title, tr('adm_sub_title')),
                fld(days, tr('adm_sub_days'), ltr: true),
                fld(prefix, tr('adm_sub_prefix'), ltr: true),
                colorTile(),
                fld(prices, tr('adm_sub_prices'), lines: 3, ltr: true),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(
                    label: Text(tr('adm_page_visitor')),
                    selected: !editActive,
                    onSelected: (_) => setState(() {
                      editActive = false;
                      blocks = visitorList;
                    }),
                  ),
                  ChoiceChip(
                    label: Text(tr('adm_page_active')),
                    selected: editActive,
                    onSelected: (_) => setState(() {
                      editActive = true;
                      blocks = activeList;
                    }),
                  ),
                ]),
                if (editActive)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(tr('adm_page_hint'), style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ),
                const SizedBox(height: 10),
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: blocks.length,
                  onReorder: (from, to) => setState(() {
                    if (to > from) to -= 1;
                    blocks.insert(to, blocks.removeAt(from));
                  }),
                  itemBuilder: (_, i) => blockRow(i),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  icon: const Icon(Icons.add),
                  label: Text(tr('adm_add_piece')),
                  onPressed: addBlock,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(tr('adm_publish')),
                  onPressed: publish,
                ),
              ]),
      );
}

// ===== شاشة التحكم (داخل التطبيق فقط) =====
// بلا مفتاح GitHub حتى واحد ما يقدر يبدل والو
const repoApi = 'https://api.github.com/repos/qqw740538-bit/sensi-pro/contents/';
const imagesBase = 'https://raw.githubusercontent.com/qqw740538-bit/sensi-pro/main';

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
        401 => 'Token: 401',
        403 || 404 => 'Token: Contents (Read and write)? $status',
        409 || 422 => 'File changed, retry ($status)',
        _ => 'Error $status',
      };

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

  Future<String> writeBytes(String file, List<int> bytes) async {
    final (status, data) = await call('PUT', file, {
      'message': 'Upload $file from app',
      'content': base64Encode(bytes),
    });
    if (status != 200 && status != 201) throw problem(status);
    return '$imagesBase/$file';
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
      title: Text(saved.isEmpty ? tr('adm_code_new') : tr('adm_code_enter')),
      content: TextField(autofocus: true, obscureText: true, onChanged: (v) => typed = v),
      actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_enter')))],
    ),
  );
  if (ok != true) return;
  if (typed.length < 4 || (saved.isNotEmpty && typed != saved)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(saved.isEmpty ? tr('adm_code_short') : tr('adm_code_wrong'))));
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
  Map<String, dynamic> versionData = {};
  bool busy = false;
  String myUid = '';

  TextEditingController f(String key) => fields.putIfAbsent(key, TextEditingController.new);
  String v(String key) => f(key).text.trim().replaceAll('|', ' ');
  GitHub get github => GitHub(f('token').text.trim());

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => f('token').text = p.getString('admin_token') ?? '');
    });
    Fb.ensure().then((ok) {
      if (ok && mounted) setState(() => myUid = Fb.uidValue ?? '');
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

  Future<void> run(Future<void> Function() job, [String? done]) async {
    if (busy) return;
    if (f('token').text.trim().isEmpty) return say(tr('adm_need_token'));
    setState(() => busy = true);
    try {
      await job();
      say(done ?? tr('adm_saved'));
    } catch (e) {
      say('$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> saveToken() => run(() async {
        await github.read('version.json');
        final p = await SharedPreferences.getInstance();
        await p.setString('admin_token', f('token').text.trim());
        isAdminDevice = true;
        configTick.value++;
      }, tr('adm_saved'));

  Future<void> savePhones(String line) async {
    final next = await github.addLine('phones.txt', line);
    final p = await SharedPreferences.getInstance();
    await p.setString('extra', next);
    phones = buildPhones(next);
  }

  Future<void> addPhone() async {
    if (v('brand').isEmpty || v('model').isEmpty) return say('${tr('adm_brand')} / ${tr('adm_model')}');
    final level = v('level').isEmpty ? '3' : v('level');
    final hz = v('hz').isEmpty ? 'b' : v('hz').toLowerCase();
    if (!['1', '2', '3', '4', '5'].contains(level)) return say(tr('adm_level'));
    if (!['a', 'b', 'c'].contains(hz)) return say(tr('adm_hz'));
    await run(() => savePhones('${v('brand')}|${v('model')}|$level|$hz|${v('general')}|${v('dpi')}|${v('button')}'));
  }

  void preview() {
    if (v('brand').isEmpty || v('model').isEmpty) return say('${tr('adm_brand')} / ${tr('adm_model')}');
    final level = int.tryParse(v('level')) ?? 3;
    final hz = v('hz').isEmpty ? 'b' : v('hz').toLowerCase();
    final s = makeSensi(v('brand'), fullName(v('brand'), v('model')), level, hz,
        general: int.tryParse(v('general')), dpi: v('dpi').isEmpty ? null : v('dpi'), button: int.tryParse(v('button')));
    final lines = [
      'General: ${s.general}',
      'Red Dot: ${s.redDot}',
      '2x: ${s.x2}',
      '4x: ${s.x4}',
      'Sniper: ${s.sniper}',
      'Free Look: ${s.look}',
      'DPI: ${s.dpi}',
      'Button: ${s.button}',
    ];
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.name, textDirection: TextDirection.ltr),
        content: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final l in lines)
              Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(l, style: const TextStyle(fontSize: 16))),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
  }

  Future<void> removePhone() async {
    if (v('brand').isEmpty || v('model').isEmpty) return say('${tr('adm_brand')} / ${tr('adm_model')}');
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
        versionData = jsonDecode(text) as Map<String, dynamic>;
        for (final key in ['version', 'form', 'url', 'ar', 'en', 'fr', 'fb_key', 'fb_project']) {
          f('v_$key').text = '${versionData[key] ?? ''}';
        }
        if (mounted) setState(() {});
      }, tr('adm_read'));

  Future<void> saveVersion() async {
    final number = int.tryParse(v('v_version'));
    if (number == null) return say(tr('adm_read'));
    if (number > appVersion) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(tr('adm_warn_title')),
          content: Text(tr('adm_warn_body')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('adm_no'))),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_yes'))),
          ],
        ),
      );
      if (sure != true) return;
    }
    await run(() async {
      final (_, sha) = await github.read('version.json');
      final data = Map<String, dynamic>.from(versionData);
      data['version'] = number;
      for (final key in ['form', 'url', 'ar', 'en', 'fr', 'fb_key', 'fb_project']) {
        data[key] = f('v_$key').text.trim();
      }
      await github.write('version.json', const JsonEncoder.withIndent('  ').convert(data), sha);
      versionData = data;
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
        if (save != true) throw tr('adm_no');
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
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      );

  Widget section(IconData icon, String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: panel(orange.withValues(alpha: 0.3)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(icon, color: orange),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: gold))),
          ]),
          const SizedBox(height: 14),
          ...children,
        ]),
      );

  Widget action(String label, VoidCallback onTap, {bool primary = true}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: primary
            ? FilledButton(onPressed: onTap, child: Text(label))
            : OutlinedButton(onPressed: onTap, child: Text(label)),
      );

  Widget bigButton(IconData icon, String label, Widget page) => Expanded(
        child: Press(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: panel(orange.withValues(alpha: 0.5)),
            child: Column(children: [
              Icon(icon, color: orange, size: 32),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('adm_title')), backgroundColor: bg),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: fire, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.admin_panel_settings, color: Colors.white, size: 30),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(tr('adm_title'),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900))),
            ]),
          ),
          if (busy) const Padding(padding: EdgeInsets.only(bottom: 12), child: LinearProgressIndicator(color: orange)),
          Row(children: [
            bigButton(Icons.forum, tr('adm_inbox'), const AdminInbox()),
            const SizedBox(width: 12),
            bigButton(Icons.insights, tr('adm_stats'), const StatsPage()),
          ]),
          const SizedBox(height: 16),
          section(Icons.key, tr('adm_token'), [
            input('token', 'github_pat_...', secret: true),
            action(tr('adm_token_save'), saveToken),
          ]),
          section(Icons.phone_android, tr('adm_phones'), [
            action(tr('adm_pick'), pick, primary: false),
            const SizedBox(height: 12),
            input('brand', tr('adm_brand')),
            input('model', tr('adm_model')),
            input('level', tr('adm_level')),
            input('hz', tr('adm_hz')),
            input('general', tr('adm_general')),
            input('dpi', tr('adm_dpi')),
            input('button', tr('adm_btn')),
            action(tr('adm_preview'), preview, primary: false),
            action(tr('adm_add'), addPhone),
            action(tr('adm_remove'), removePhone, primary: false),
            action('${tr('adm_edit_file')} (phones.txt)', () => editFile('phones.txt'), primary: false),
          ]),
          section(Icons.system_update, tr('adm_update'), [
            action(tr('adm_read'), loadVersion, primary: false),
            const SizedBox(height: 12),
            input('v_version', tr('adm_ver').replaceAll('%n', '$appVersion')),
            input('v_form', tr('adm_form')),
            input('v_url', tr('adm_url')),
            input('v_ar', tr('adm_msg_ar')),
            input('v_en', tr('adm_msg_en')),
            input('v_fr', tr('adm_msg_fr')),
            input('v_fb_key', tr('adm_fb_key')),
            input('v_fb_project', tr('adm_fb_project')),
            action(tr('adm_save'), saveVersion),
          ]),
          section(Icons.workspace_premium, tr('adm_sub'), [
            action(tr('adm_sub_open'), () {
              final t = f('token').text.trim();
              if (t.isEmpty) return say(tr('adm_need_token'));
              Navigator.push(context, MaterialPageRoute(builder: (_) => SubEditor(token: t)));
            }),
          ]),
          section(Icons.cloud, tr('adm_firebase'), [
            Text('${tr('adm_uid')}:', style: const TextStyle(color: Colors.white70)),
            SelectableText(myUid.isEmpty ? '...' : myUid, textDirection: TextDirection.ltr),
            action(tr('adm_rules'), () {
              Clipboard.setData(ClipboardData(text: firestoreRules(myUid)));
              say(tr('adm_copied'));
            }, primary: false),
          ]),
          section(Icons.folder, tr('adm_files'), [
            const Text('names.txt  •  models.txt', textDirection: TextDirection.ltr),
            action('names.txt', () => editFile('names.txt'), primary: false),
            action('models.txt', () => editFile('models.txt'), primary: false),
          ]),
        ]),
      );
}

class AdminInbox extends StatefulWidget {
  const AdminInbox({super.key});
  @override
  State<AdminInbox> createState() => _AdminInboxState();
}

class _AdminInboxState extends State<AdminInbox> {
  List<(String, String, String, String, int)>? chats;
  bool failed = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 8), (_) => load());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    await Fb.ensure();
    final r = await Fb.chats();
    if (!mounted) return;
    setState(() {
      failed = r == null;
      if (r != null) chats = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = chats;
    return Scaffold(
      appBar: AppBar(title: Text(tr('adm_inbox')), backgroundColor: bg),
      body: list == null
          ? (failed ? const NoConnection() : const Center(child: CircularProgressIndicator(color: orange)))
          : list.isEmpty
              ? Center(child: Text(tr('adm_no_data')))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Press(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ChatPage(
                                  uid: c.$1, admin: true, title: c.$2.isEmpty ? c.$1.substring(0, 6) : c.$2)),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: panel(c.$4 == 'user' ? orange : null),
                          child: Row(children: [
                            Icon(Icons.person, color: c.$4 == 'user' ? orange : Colors.white54),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(c.$2.isEmpty ? c.$1.substring(0, 6) : c.$2,
                                    textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(c.$3, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white60)),
                              ]),
                            ),
                            if (c.$4 == 'user') const Icon(Icons.circle, size: 12, color: orange),
                          ]),
                        ),
                      ),
                    ),
                ]),
    );
  }
}

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<(String, int, int, int)>? rows;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    Fb.ensure().then((_) => Fb.stats()).then((r) {
      if (mounted) {
        setState(() {
          failed = r == null;
          rows = r;
        });
      }
    });
  }

  Widget tile(IconData icon, String label, String value, Color color) => Container(
        width: (MediaQuery.of(context).size.width - 32 - 10) / 2,
        padding: const EdgeInsets.all(14),
        decoration: panel(color.withValues(alpha: 0.5)),
        child: Row(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final list = rows;
    return Scaffold(
      appBar: AppBar(title: Text(tr('adm_stats')), backgroundColor: bg),
      body: list == null
          ? (failed ? const NoConnection() : const Center(child: CircularProgressIndicator(color: orange)))
          : list.isEmpty
              ? Center(child: Text(tr('adm_no_data')))
              : buildBody(list),
    );
  }

  Widget buildBody(List<(String, int, int, int)> list) {
    var views = 0, yes = 0, no = 0;
    for (final r in list) {
      views += r.$2;
      yes += r.$3;
      no += r.$4;
    }
    final votes = yes + no;
    final rate = votes == 0 ? '-' : '${(yes * 100 / votes).round()}%';
    final top = list.isEmpty ? 1 : max(1, list.first.$2);
    const medals = ['🥇', '🥈', '🥉'];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 10, runSpacing: 10, children: [
        tile(Icons.visibility, tr('st_views'), '$views', orange),
        tile(Icons.phone_android, tr('st_phones'), '${list.length}', gold),
        tile(Icons.thumb_up, tr('st_yes'), '$yes', Colors.greenAccent),
        tile(Icons.thumb_down, tr('st_no'), '$no', Colors.redAccent),
      ]),
      const SizedBox(height: 10),
      tile(Icons.favorite, tr('st_rate'), rate, Colors.pinkAccent),
      Builder(builder: (_) {
        final bad = [for (final r in list) if (r.$4 >= 2 && r.$4 > r.$3) r];
        bad.sort((a, b) => b.$4.compareTo(a.$4));
        if (bad.isEmpty) return const SizedBox(height: 18);
        return Container(
          margin: const EdgeInsets.only(top: 14, bottom: 18),
          padding: const EdgeInsets.all(14),
          decoration: panel(Colors.redAccent.withValues(alpha: 0.6)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.rule, color: Colors.redAccent),
              const SizedBox(width: 8),
              Text(tr('st_review'), style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.redAccent)),
            ]),
            const SizedBox(height: 8),
            for (final r in bad.take(8))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(child: Text(r.$1, textDirection: TextDirection.ltr)),
                  Text('👍 ${r.$3}   👎 ${r.$4}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                ]),
              ),
          ]),
        );
      }),
      for (final (i, r) in list.indexed)
        Entrance(
          index: i,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: panel(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                SizedBox(
                  width: 34,
                  child: Text(i < 3 ? medals[i] : '${i + 1}',
                      style: TextStyle(fontSize: i < 3 ? 20 : 14, color: orange, fontWeight: FontWeight.w900)),
                ),
                Expanded(
                    child: Text(r.$1,
                        textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold))),
                const Icon(Icons.visibility, size: 15, color: Colors.white54),
                const SizedBox(width: 4),
                Text('${r.$2}', style: const TextStyle(color: gold, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: r.$2 / top, minHeight: 6, backgroundColor: Colors.white10, color: orange),
              ),
              const SizedBox(height: 10),
              if (r.$3 + r.$4 == 0)
                Text(tr('st_none'), style: const TextStyle(fontSize: 12, color: Colors.white38))
              else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 8,
                    child: Row(children: [
                      if (r.$3 > 0) Expanded(flex: r.$3, child: Container(color: Colors.greenAccent)),
                      if (r.$4 > 0) Expanded(flex: r.$4, child: Container(color: Colors.redAccent)),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('👍 ${r.$3}', style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                  Text('${(r.$3 * 100 / (r.$3 + r.$4)).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                  Text('👎 ${r.$4}', style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ]),
              ],
            ]),
          ),
        ),
    ]);
  }
}

// ===== Firebase بدون مكتبات (REST) =====
String fbKey = '', fbProject = '';

class Fb {
  static String? uidValue, token;
  static int expires = 0;

  static bool get ready => fbKey.isNotEmpty && fbProject.isNotEmpty;
  static String get base => 'https://firestore.googleapis.com/v1/projects/$fbProject/databases/(default)/documents';

  static Map<String, dynamic> s(String v) => {'stringValue': v};
  static Map<String, dynamic> i(int v) => {'integerValue': '$v'};
  static String text(Map f, String k) => '${f[k]?['stringValue'] ?? ''}';
  static int number(Map f, String k) => int.tryParse('${f[k]?['integerValue'] ?? 0}') ?? 0;
  static String key(String name) => name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_');

  static Future<Map<String, dynamic>?> call(String method, String url,
      {Map<String, dynamic>? body, String? form, bool auth = true}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.openUrl(method, Uri.parse(url));
      if (auth && token != null) request.headers.set('Authorization', 'Bearer $token');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      if (form != null) {
        request.headers.contentType = ContentType('application', 'x-www-form-urlencoded');
        request.add(utf8.encode(form));
      }
      final response = await request.close();
      final answer = await response.transform(utf8.decoder).join();
      if (response.statusCode >= 300) return null;
      final data = jsonDecode(answer);
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  // كيجيب الإعدادات من version.json إلى ما كانوش
  static Future<bool> ensure() async {
    if (!ready) await checkUpdate(null, silent: true);
    return login();
  }

  static Future<bool> login() async {
    if (!ready) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (token != null && now < expires) return true;
    final prefs = await SharedPreferences.getInstance();
    final refresh = prefs.getString('fb_refresh');
    Map<String, dynamic>? r;
    if (refresh != null) {
      r = await call('POST', 'https://securetoken.googleapis.com/v1/token?key=$fbKey',
          form: 'grant_type=refresh_token&refresh_token=${Uri.encodeQueryComponent(refresh)}', auth: false);
      if (r != null) {
        token = r['id_token'] as String?;
        uidValue = r['user_id'] as String?;
        await prefs.setString('fb_refresh', (r['refresh_token'] ?? refresh) as String);
      }
    }
    if (r == null || token == null) {
      r = await call('POST', 'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$fbKey',
          body: {'returnSecureToken': true}, auth: false);
      if (r == null) return false;
      token = r['idToken'] as String?;
      uidValue = r['localId'] as String?;
      await prefs.setString('fb_refresh', (r['refreshToken'] ?? '') as String);
    }
    expires = now + 50 * 60 * 1000;
    return token != null && uidValue != null;
  }

  static Future<bool> send(String uid, String message, String from, {String name = ''}) async {
    if (!await login()) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    final added = await call('POST', '$base/chats/$uid/messages',
        body: {'fields': {'text': s(message), 'from': s(from), 't': i(now)}});
    if (added == null) return false;
    final mask = ['last', 't', 'from', if (name.isNotEmpty) 'name'];
    await call('PATCH', '$base/chats/$uid?${mask.map((m) => 'updateMask.fieldPaths=$m').join('&')}',
        body: {
          'fields': {'last': s(message), 't': i(now), 'from': s(from), if (name.isNotEmpty) 'name': s(name)}
        });
    return true;
  }

  // (النص، من، الوقت)
  static Future<List<(String, String, int)>?> messages(String uid) async {
    if (!await login()) return null;
    final r = await call('GET', '$base/chats/$uid/messages?pageSize=300');
    if (r == null) return null;
    final docs = (r['documents'] as List?) ?? [];
    final list = <(String, String, int)>[];
    for (final d in docs) {
      final f = (d as Map)['fields'] as Map? ?? {};
      list.add((text(f, 'text'), text(f, 'from'), number(f, 't')));
    }
    list.sort((a, b) => a.$3.compareTo(b.$3));
    return list;
  }

  // (المعرف، الاسم، آخر رسالة، آخر مرسل، الوقت)
  static Future<List<(String, String, String, String, int)>?> chats() async {
    if (!await login()) return null;
    final r = await call('GET', '$base/chats?pageSize=200');
    if (r == null) return null;
    final docs = (r['documents'] as List?) ?? [];
    final list = <(String, String, String, String, int)>[];
    for (final d in docs) {
      final m = d as Map;
      final f = m['fields'] as Map? ?? {};
      list.add(('${m['name']}'.split('/').last, text(f, 'name'), text(f, 'last'), text(f, 'from'), number(f, 't')));
    }
    list.sort((a, b) => b.$5.compareTo(a.$5));
    return list;
  }

  // كيرجع (النتيجة، نهاية الاشتراك): ok / used / bad / offline
  static Future<(String, int)> redeem(String raw) async {
    final code = raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\-]'), '');
    if (code.length < 5) return ('bad', 0);
    if (!await ensure()) return ('offline', 0);
    final r = await call('GET', '$base/codes/$code');
    if (r == null) return ('bad', 0);
    final f = r['fields'] as Map? ?? {};
    final used = text(f, 'used');
    final days = number(f, 'days');
    if (used.isNotEmpty) {
      return used == uidValue ? ('ok', number(f, 'until')) : ('used', 0);
    }
    if (days < 1) return ('bad', 0);
    final until = DateTime.now().millisecondsSinceEpoch + days * 86400000;
    final stamp = Uri.encodeQueryComponent('${r['updateTime'] ?? ''}');
    final done = await call('PATCH',
        '$base/codes/$code?updateMask.fieldPaths=used&updateMask.fieldPaths=until&currentDocument.updateTime=$stamp',
        body: {
          'fields': {'used': s(uidValue ?? ''), 'until': i(until)}
        });
    return done == null ? ('bad', 0) : ('ok', until);
  }

  static Future<bool> createCode(String code, int days) async {
    if (!await login()) return false;
    final r = await call('POST', '$base/codes?documentId=$code', body: {
      'fields': {
        'days': i(days),
        'used': s(''),
        'until': i(0),
        't': i(DateTime.now().millisecondsSinceEpoch),
      }
    });
    return r != null;
  }

  // (ناسبتني، ما ناسبتنيش)
  static Future<(int, int)?> rating(String name) async {
    if (!await login()) return null;
    final r = await call('GET', '$base/phones/${key(name)}');
    if (r == null) return (0, 0);
    final f = r['fields'] as Map? ?? {};
    return (number(f, 'yes'), number(f, 'no'));
  }

  static Future<void> bump(String name, String field) async {
    if (!await login()) return;
    final path = 'projects/$fbProject/databases/(default)/documents/phones/${key(name)}';
    await call('POST', '$base:commit', body: {
      'writes': [
        {
          'update': {'name': path, 'fields': {'name': s(name)}},
          'updateMask': {'fieldPaths': ['name']},
          'updateTransforms': [
            {'fieldPath': field, 'increment': i(1)}
          ],
        }
      ]
    });
  }

  // (الاسم، مشاهدات، ناسبتني، ما ناسبتنيش)
  static Future<List<(String, int, int, int)>?> stats() async {
    if (!await login()) return null;
    final r = await call('GET', '$base/phones?pageSize=300');
    if (r == null) return null;
    final docs = (r['documents'] as List?) ?? [];
    final list = <(String, int, int, int)>[];
    for (final d in docs) {
      final f = (d as Map)['fields'] as Map? ?? {};
      list.add((text(f, 'name'), number(f, 'views'), number(f, 'yes'), number(f, 'no')));
    }
    list.sort((a, b) => b.$2.compareTo(a.$2));
    return list;
  }
}

String firestoreRules(String adminUid) => '''rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isAdmin() { return request.auth != null && request.auth.uid == '$adminUid'; }
    match /chats/{uid} {
      allow read, write: if request.auth != null && (request.auth.uid == uid || isAdmin());
      match /messages/{id} {
        allow read, create: if request.auth != null && (request.auth.uid == uid || isAdmin());
      }
    }
    match /phones/{id} {
      allow read, write: if request.auth != null;
    }
    match /codes/{code} {
      allow get: if request.auth != null;
      allow list, create, delete: if isAdmin();
      allow update: if request.auth != null
        && resource.data.used == ''
        && request.resource.data.used == request.auth.uid
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['used', 'until'])
        && request.resource.data.until <= request.time.toMillis() + resource.data.days * 86400000 + 86400000;
    }
  }
}
''';

Future<void> openChat(BuildContext context, {String initial = ''}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final ok = await Fb.ensure();
  if (!ok || Fb.uidValue == null) {
    messenger.showSnackBar(SnackBar(content: Text(tr('chat_off'))));
    return;
  }
  navigator.push(MaterialPageRoute(
      builder: (_) => ChatPage(uid: Fb.uidValue!, admin: false, initial: initial)));
}

// ===== صفحة المحادثة (للمستعمل وللمدير) =====
class ChatPage extends StatefulWidget {
  final String uid, title, initial;
  final bool admin;
  const ChatPage({super.key, required this.uid, required this.admin, this.title = '', this.initial = ''});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  List<(String, String, int)> items = [];
  bool loaded = false, failed = false, sending = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    input.text = widget.initial;
    chatOpen = true;
    refresh();
    timer = Timer.periodic(const Duration(seconds: 4), (_) => refresh());
  }

  @override
  void dispose() {
    chatOpen = false;
    timer?.cancel();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void jump() {
    if (scroll.hasClients) {
      scroll.animateTo(scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Future<void> refresh() async {
    final r = await Fb.messages(widget.uid);
    if (!mounted) return;
    setState(() {
      failed = r == null;
      if (r != null) {
        final grew = r.length != items.length;
        items = r;
        loaded = true;
        if (grew) WidgetsBinding.instance.addPostFrameCallback((_) => jump());
      }
    });
  }

  Future<void> send() async {
    final message = input.text.trim();
    if (message.isEmpty || sending) return;
    setState(() => sending = true);
    final model = widget.admin ? '' : await prop('ro.product.model');
    final ok = await Fb.send(widget.uid, message, widget.admin ? 'admin' : 'user', name: model);
    if (!mounted) return;
    setState(() => sending = false);
    if (ok) {
      input.clear();
      await refresh();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('chat_off'))));
    }
  }

  Widget bubble((String, String, int) m) {
    final mine = widget.admin ? m.$2 == 'admin' : m.$2 == 'user';
    final String? found = (!widget.admin && m.$2 == 'admin') ? codePattern.firstMatch(m.$1)?.group(0) : null;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: mine ? const LinearGradient(colors: [red, orange]) : null,
          color: mine ? null : card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(m.$1),
          if (found != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 8, runSpacing: 4, children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
                  label: Text(tr('sub_copy')),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: found));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
                  },
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.verified, size: 16),
                  label: Text(tr('sub_activate')),
                  onPressed: () async {
                    final msg = await activateCode(found);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  },
                ),
              ]),
            ),
        ]),
      ),
    );
  }

  Future<void> giveCode() async {
    final days = TextEditingController(text: '${int.tryParse('${subCfg()['days'] ?? 30}') ?? 30}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('adm_gen_code')),
        content: TextField(
            controller: days,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: tr('adm_sub_days'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('later'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_gen_code'))),
        ],
      ),
    );
    final d = int.tryParse(days.text.trim()) ?? 0;
    if (ok != true || !mounted) return;
    void say(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
    if (d < 1 || d > 3650) return say(tr('adm_sub_days'));
    final code = makeCode('${subCfg()['prefix'] ?? 'SX'}');
    if (!await Fb.createCode(code, d)) return say(tr('adm_code_fail'));
    final title = subTitle();
    final sent = await Fb.send(widget.uid, '${title.isEmpty ? '' : '$title\n'}🔑 $code\n⏳ ${d}d', 'admin');
    if (!mounted) return;
    say(sent ? '$code ✅' : tr('chat_off'));
    await refresh();
  }

  Future<void> addPhoneDialog() async {
    final p = await SharedPreferences.getInstance();
    final token = p.getString('admin_token') ?? '';
    if (!mounted) return;
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('adm_need_token'))));
      return;
    }
    final lastUser = items.reversed.where((m) => m.$2 == 'user').map((m) => m.$1).firstOrNull ?? '';
    final brand = TextEditingController();
    final model = TextEditingController(text: lastUser.length > 40 ? '' : lastUser);
    final level = TextEditingController(text: '3');
    final hz = TextEditingController(text: 'b');
    Widget field(TextEditingController c, String label) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: c,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: label, isDense: true),
          ),
        );
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('adm_add')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            field(brand, tr('adm_brand')),
            field(model, tr('adm_model')),
            field(level, '${tr('adm_level')} (1-5)'),
            field(hz, '${tr('adm_hz')} (a / b / c)'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('later'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('adm_add'))),
        ],
      ),
    );
    final b = brand.text.trim().replaceAll('|', ' '), mo = model.text.trim().replaceAll('|', ' ');
    final lv = level.text.trim(), h = hz.text.trim().toLowerCase();
    brand.dispose();
    model.dispose();
    level.dispose();
    hz.dispose();
    if (ok != true || !mounted) return;
    if (b.isEmpty || mo.isEmpty || !['1', '2', '3', '4', '5'].contains(lv) || !['a', 'b', 'c'].contains(h)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('adm_brand')} / ${tr('adm_model')} / ${tr('adm_level')} / ${tr('adm_hz')}')));
      return;
    }
    try {
      final next = await GitHub(token).addLine('phones.txt', '$b|$mo|$lv|$h|||');
      await p.setString('extra', next);
      phones = buildPhones(next);
      final s = makeSensi(b, fullName(b, mo), int.parse(lv), h);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${s.name}: ${s.general} / ${s.redDot} / ${s.x2} / ${s.x4} / ${s.sniper} / ${s.look}',
                textDirection: TextDirection.ltr)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title.isEmpty ? tr('contact') : widget.title), backgroundColor: bg, actions: [
          if (widget.admin) IconButton(icon: const Icon(Icons.card_giftcard, color: orange), onPressed: giveCode),
          if (widget.admin) IconButton(icon: const Icon(Icons.add_to_home_screen, color: orange), onPressed: addPhoneDialog),
        ]),
        body: Column(children: [
          Expanded(
            child: !loaded
                ? (failed ? const NoConnection() : const Center(child: CircularProgressIndicator(color: orange)))
                : items.isEmpty
                    ? Center(
                        child: Padding(
                            padding: const EdgeInsets.all(30),
                            child: Text(tr('chat_empty'), textAlign: TextAlign.center)))
                    : ListView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        itemBuilder: (_, i) => bubble(items[i]),
                      ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: widget.admin ? tr('adm_reply') : tr('chat_hint'),
                      filled: true,
                      fillColor: card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: send,
                  icon: sending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                ),
              ]),
            ),
          ),
        ]),
      );
}

// ===== الإعدادات العامة =====
bool soundOn = true, hapticOn = true;

const nativeChannel = MethodChannel('sensix/battery');

void buzz([bool strong = false]) {
  if (hapticOn) {
    nativeChannel.invokeMethod('vibe', {'ms': strong ? 70 : 28}).catchError((_) {
      strong ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
      return null;
    });
  }
  if (soundOn) {
    nativeChannel.invokeMethod('tone', {'kind': strong ? 1 : 0}).catchError((_) {
      SystemSound.play(SystemSoundType.click);
      return null;
    });
  }
}

// ===== إشعار ملي كتوصل رسالة جديدة (كيخدم والتطبيق مفتوح) =====
bool chatOpen = false;
Timer? watchTimer;

void startMsgWatch() {
  watchTimer?.cancel();
  watchTimer = Timer.periodic(const Duration(seconds: 25), (_) => checkMessages());
  Future.delayed(const Duration(seconds: 6), checkMessages);
}

Future<void> checkMessages() async {
  try {
    if (!Fb.ready || !await Fb.login()) return;
    final p = await SharedPreferences.getInstance();
    final admin = (p.getString('admin_code') ?? '').isNotEmpty && (p.getString('admin_token') ?? '').isNotEmpty;
    var newest = 0;
    var last = '';
    if (admin) {
      final list = await Fb.chats();
      if (list == null) return;
      for (final c in list) {
        if (c.$4 == 'user' && c.$1 != Fb.uidValue && c.$5 > newest) {
          newest = c.$5;
          last = c.$3;
        }
      }
    } else {
      final list = await Fb.messages(Fb.uidValue!);
      if (list == null) return;
      for (final msg in list) {
        if (msg.$2 == 'admin' && msg.$3 > newest) {
          newest = msg.$3;
          last = msg.$1;
        }
      }
    }
    final key = admin ? 'seen_admin' : 'seen_user';
    final seen = p.getInt(key);
    if (seen == null) {
      await p.setInt(key, newest);
      return;
    }
    if (newest <= seen) return;
    await p.setInt(key, newest);
    if (chatOpen) return;
    final android = notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await notifications.show(
      2,
      tr('notif_new'),
      last,
      const NotificationDetails(
          android: AndroidNotificationDetails('chat', 'Messages',
              importance: Importance.high, priority: Priority.high)),
    );
    buzz(true);
  } catch (_) {}
}

final notifications = FlutterLocalNotificationsPlugin();

bool notifAsked = false;

Future<void> ensureNotifications(BuildContext context) async {
  if (notifAsked) return;
  notifAsked = true;
  try {
    final android = notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
        const AndroidNotificationChannel('chat', 'Messages', importance: Importance.high));
    await android?.createNotificationChannel(const AndroidNotificationChannel('tips', 'Daily tip'));
    await android?.requestNotificationsPermission();
    final enabled = await android?.areNotificationsEnabled() ?? true;
    if (enabled || !context.mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('notif_title')),
        content: Text(tr('notif_body')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('later'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('notif_open'))),
        ],
      ),
    );
    if (go == true) await nativeChannel.invokeMethod('notifSettings');
  } catch (_) {}
}

Future<void> initNotifications() async {
  try {
    await notifications.initialize(
        const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  } catch (_) {}
}

Future<bool> setDailyTip(bool on) async {
  try {
    if (!on) {
      await notifications.cancel(1);
      return true;
    }
    final android = notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final allowed = await android?.requestNotificationsPermission();
    if (allowed == false) return false;
    await notifications.periodicallyShow(
      1,
      tr('tip'),
      tr('tip_notif'),
      RepeatInterval.daily,
      const NotificationDetails(
          android: AndroidNotificationDetails('tips', 'Daily tip',
              importance: Importance.defaultImportance, priority: Priority.defaultPriority)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  } catch (_) {
    return false;
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool tipOn = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => tipOn = p.getBool('tipnotif') ?? false);
    });
  }

  Future<void> save(String key, bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);
  }

  Widget row(IconData icon, String label, bool value, ValueChanged<bool> change) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: panel(),
        child: SwitchListTile(
          secondary: Icon(icon, color: orange),
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          value: value,
          activeThumbColor: orange,
          onChanged: change,
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('settings')), backgroundColor: bg),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          ListTile(
            leading: const Icon(Icons.description_outlined, color: orange),
            title: Text(tr('w_terms')),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LegalPage(terms: true))),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, color: orange),
            title: Text(tr('w_privacy')),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LegalPage(terms: false))),
          ),
          row(Icons.volume_up, tr('sound'), soundOn, (v) {
            setState(() => soundOn = v);
            save('sound', v);
          }),
          row(Icons.vibration, tr('haptics'), hapticOn, (v) {
            setState(() => hapticOn = v);
            save('haptic', v);
          }),
          row(Icons.notifications_active, tr('notif'), tipOn, (v) async {
            final ok = await setDailyTip(v);
            final value = v && ok;
            setState(() => tipOn = value);
            save('tipnotif', value);
          }),
        ]),
      );
}

// ===== نسخة احتياطية =====
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});
  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final input = TextEditingController();

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  bool allowed(String k) =>
      const ['fav', 'fav_names', 'mine', 'lang', 'sound', 'haptic'].contains(k) ||
      k.startsWith('adj_') ||
      k.startsWith('rated_');

  Future<void> make() async {
    final p = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final k in p.getKeys()) {
      if (allowed(k)) data[k] = p.get(k);
    }
    final code = 'SX1:${base64Url.encode(utf8.encode(jsonEncode(data)))}';
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('copied'))));
  }

  Future<void> restore() async {
    try {
      final raw = input.text.trim().replaceFirst('SX1:', '');
      final data = jsonDecode(utf8.decode(base64Url.decode(raw))) as Map<String, dynamic>;
      final p = await SharedPreferences.getInstance();
      for (final e in data.entries) {
        if (!allowed(e.key)) continue;
        final v = e.value;
        if (v is List) {
          await p.setStringList(e.key, v.map((x) => '$x').toList());
        } else if (v is int) {
          await p.setInt(e.key, v);
        } else if (v is bool) {
          await p.setBool(e.key, v);
        } else if (v is String) {
          await p.setString(e.key, v);
        }
      }
      soundOn = p.getBool('sound') ?? true;
      hapticOn = p.getBool('haptic') ?? true;
      final code = p.getString('lang');
      if (code != null && languages.containsKey(code)) await setLanguage(code);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('backup_done'))));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('chk_na'))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('backup')), backgroundColor: bg),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(tr('backup_info'), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          FireButton(label: tr('backup_make'), onTap: make),
          const SizedBox(height: 24),
          TextField(
            controller: input,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: tr('backup_hint'),
              filled: true,
              fillColor: card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: restore,
              child: Text(tr('backup_restore'))),
        ]),
      );
}

// ===== فحص الإنترنت =====
class PingPage extends StatefulWidget {
  const PingPage({super.key});
  @override
  State<PingPage> createState() => _PingPageState();
}

class _PingPageState extends State<PingPage> {
  bool running = false, failed = false;
  int? average;

  Future<void> run() async {
    setState(() {
      running = true;
      failed = false;
      average = null;
    });
    final times = <int>[];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      for (var n = 0; n < 6; n++) {
        final watch = Stopwatch()..start();
        final request = await client.getUrl(Uri.parse('https://www.google.com/generate_204'));
        final response = await request.close();
        await response.drain();
        watch.stop();
        if (n > 0) times.add(watch.elapsedMilliseconds);
      }
    } catch (_) {}
    client.close();
    if (!mounted) return;
    setState(() {
      running = false;
      failed = times.isEmpty;
      average = times.isEmpty ? null : times.reduce((a, b) => a + b) ~/ times.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ms = average;
    final color = ms == null ? Colors.white54 : (ms < 90 ? Colors.greenAccent : (ms < 180 ? gold : red));
    final label = ms == null ? '' : (ms < 90 ? tr('ping_great') : (ms < 180 ? tr('ping_ok') : tr('ping_bad')));
    return Scaffold(
      appBar: AppBar(title: Text(tr('ping')), backgroundColor: bg),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Spacer(),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 200,
            height: 200,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 8),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 30)],
            ),
            child: running
                ? CircularProgressIndicator(color: color)
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(ms == null ? '--' : '$ms',
                        style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: color)),
                    const Text('ms', style: TextStyle(color: Colors.white54)),
                  ]),
          ),
          const SizedBox(height: 24),
          Text(failed ? tr('ping_fail') : label,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 8),
          Text(tr('ping_note'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const Spacer(),
          FireButton(label: tr('ping_run'), onTap: () {
            if (!running) run();
          }),
        ]),
      ),
    );
  }
}

// ===== فحص الهاتف =====
class CheckPage extends StatefulWidget {
  const CheckPage({super.key});
  @override
  State<CheckPage> createState() => _CheckPageState();
}

class _CheckPageState extends State<CheckPage> {
  final rows = <(IconData, String, String)>[];
  final advice = <String>[];
  bool done = false;

  @override
  void initState() {
    super.initState();
    run();
  }

  Future<String> read(String path) async {
    try {
      return (await File(path).readAsString()).trim();
    } catch (_) {
      return '';
    }
  }

  Future<void> run() async {
    final na = tr('chk_na');
    double? freeGb, totalGb, storageGb, temp;
    int? battery;
    try {
      final info = await File('/proc/meminfo').readAsString();
      final t = RegExp(r'MemTotal:\s+(\d+)').firstMatch(info);
      final a = RegExp(r'MemAvailable:\s+(\d+)').firstMatch(info);
      if (t != null) totalGb = int.parse(t[1]!) / 1048576;
      if (a != null) freeGb = int.parse(a[1]!) / 1048576;
    } catch (_) {}
    try {
      final r = await Process.run('df', ['/data']);
      final lines = r.stdout.toString().trim().split('\n');
      if (lines.length > 1) {
        final f = lines.last.trim().split(RegExp(r'\s+'));
        final kb = int.tryParse(f[3]);
        if (kb != null) storageGb = kb / 1048576;
      }
    } catch (_) {}
    try {
      final b = await const MethodChannel('sensix/battery').invokeMethod<Map>('get');
      if (b != null) {
        final lv = b['level'] as int?;
        final tp = b['temp'] as int?;
        if (lv != null && lv >= 0) battery = lv;
        if (tp != null && tp > 0) temp = tp / 10;
      }
    } catch (_) {}
    battery ??= int.tryParse(await read('/sys/class/power_supply/battery/capacity'));
    if (temp == null) {
      final rawTemp = int.tryParse(await read('/sys/class/power_supply/battery/temp'));
      if (rawTemp != null) temp = rawTemp / 10;
    }
    final android = await prop('ro.build.version.release');
    String gb(double? v) => v == null ? na : '${v.toStringAsFixed(1)} GB';
    rows
      ..add((Icons.memory, tr('chk_ram'), '${gb(freeGb)} / ${gb(totalGb)}'))
      ..add((Icons.sd_storage, tr('chk_storage'), gb(storageGb)))
      ..add((Icons.battery_std, tr('chk_battery'), battery == null ? na : '$battery%'))
      ..add((Icons.thermostat, tr('chk_temp'), temp == null ? na : '${temp.toStringAsFixed(1)}°C'))
      ..add((Icons.android, 'Android', android.isEmpty ? na : android));
    if (freeGb != null && freeGb < 1.0) advice.add(tr('adv_ram'));
    if (temp != null && temp >= 40) advice.add(tr('adv_hot'));
    if (storageGb != null && storageGb < 3) advice.add(tr('adv_storage'));
    if (advice.isEmpty) advice.add(tr('adv_ok'));
    if (mounted) setState(() => done = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('check')), backgroundColor: bg),
        body: !done
            ? const Center(child: CircularProgressIndicator(color: orange))
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final (i, r) in rows.indexed)
                  Entrance(
                    index: i,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: panel(),
                      child: Row(children: [
                        Icon(r.$1, color: orange),
                        const SizedBox(width: 14),
                        Expanded(child: Text(r.$2)),
                        Text(r.$3, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w900, color: gold)),
                      ]),
                    ),
                  ),
                const SizedBox(height: 8),
                for (final a in advice)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: panel(gold.withValues(alpha: 0.4)),
                    child: Row(children: [
                      const Icon(Icons.lightbulb, color: gold),
                      const SizedBox(width: 12),
                      Expanded(child: Text(a)),
                    ]),
                  ),
              ]),
      );
}

// ===== إعلان المكافأة =====
class Rewards {
  static RewardedAd? ad;

  static void load() {
    RewardedAd.load(
      adUnitId: rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (a) => ad = a,
        onAdFailedToLoad: (_) => ad = null,
      ),
    );
  }

  static Future<void> show(VoidCallback onReward) async {
    if (!await hasInternet()) {
      toast(tr('need_net'));
      return;
    }
    final a = ad;
    ad = null;
    if (a == null) {
      load();
      onReward();
      return;
    }
    var earned = false;
    a.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (x) {
        x.dispose();
        load();
        if (earned) onReward();
      },
      onAdFailedToShowFullScreenContent: (x, _) {
        x.dispose();
        load();
        onReward();
      },
    );
    a.show(onUserEarnedReward: (_, __) => earned = true);
  }
}


// ===== شاشة الترحيب والموافقة على الشروط (كتبان غير مرة وحدة) =====
class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final controller = PageController();
  int page = 0;

  static const icons = [Icons.phone_android, Icons.copy_all, Icons.forum];

  Future<void> accept() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('accepted', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const Home(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  void next() {
    buzz();
    if (page < 2) {
      controller.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
    }
  }

  Widget intro(int i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            key: ValueKey('wi$i$page'),
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (_, v, c) => Transform.scale(scale: v, child: c),
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(gradient: fire, shape: BoxShape.circle, boxShadow: [
                BoxShadow(color: orange.withValues(alpha: 0.5), blurRadius: 40),
              ]),
              child: Icon(icons[i], size: 62, color: Colors.white),
            ),
          ),
          const SizedBox(height: 36),
          Text(tr('w${i + 1}_t'),
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: orange)),
          const SizedBox(height: 14),
          Text(tr('w${i + 1}_d'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
        ]),
      );

  Widget legalLink(String label, bool terms, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Press(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LegalPage(terms: terms))),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: panel(legalAccent.withValues(alpha: 0.6)),
            child: Row(children: [
              Icon(icon, color: legalAccent),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
              const Icon(Icons.chevron_right, color: legalAccent),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Embers(
          child: SafeArea(
            child: Column(children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => controller.animateToPage(2,
                      duration: const Duration(milliseconds: 500), curve: Curves.easeInOutCubic),
                  child: Opacity(opacity: page < 2 ? 1 : 0, child: Text(tr('w_skip'))),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: controller,
                  onPageChanged: (v) => setState(() => page = v),
                  children: [
                    intro(0),
                    intro(1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.verified_user, size: 70, color: orange),
                        const SizedBox(height: 20),
                        Text(tr('w3_t'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: orange)),
                        const SizedBox(height: 10),
                        Text(tr('w3_d'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.6)),
                        const SizedBox(height: 28),
                        legalLink(tr('w_terms'), true, Icons.description_outlined),
                        legalLink(tr('w_privacy'), false, Icons.privacy_tip_outlined),
                        const SizedBox(height: 6),
                        Text(tr('w_note'),
                            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ]),
                    ),
                  ],
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.all(4),
                    width: page == i ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: page == i ? orange : Colors.white24, borderRadius: BorderRadius.circular(8)),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.all(24),
                child: FireButton(label: page < 2 ? tr('w_next') : tr('w_start'), onTap: page < 2 ? next : accept),
              ),
            ]),
          ),
        ),
      );
}

// صفحة الشروط والخصوصية: بلون أزرق مختلف على باقي التطبيق
const legalBg = Color(0xFF0A1A2E);
const legalAccent = Color(0xFF2EC5FF);

class LegalPage extends StatelessWidget {
  final bool terms;
  const LegalPage({super.key, required this.terms});

  @override
  Widget build(BuildContext context) {
    final text = tr(terms ? 'legal_terms' : 'legal_privacy');
    final lines = text.split('\n');
    return Scaffold(
      backgroundColor: legalBg,
      appBar: AppBar(
        backgroundColor: legalBg,
        foregroundColor: legalAccent,
        title: Text(tr(terms ? 'w_terms' : 'w_privacy')),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF10263F),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: legalAccent.withValues(alpha: 0.4)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(lines[i],
                    style: TextStyle(
                        height: 1.7,
                        fontSize: i == 0 ? 22 : 15,
                        fontWeight: i == 0 ? FontWeight.w900 : FontWeight.normal,
                        color: i == 0 ? legalAccent : Colors.white.withValues(alpha: 0.9))),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ===== أيقونة واي فاي كتخوى وكيبان العالم (ملي ما كايناش الكونيكسيون) =====
class NoConnection extends StatefulWidget {
  const NoConnection({super.key});
  @override
  State<NoConnection> createState() => _NoConnectionState();
}

class _NoConnectionState extends State<NoConnection> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 150,
            height: 150,
            child: AnimatedBuilder(
              animation: c,
              builder: (_, __) => CustomPaint(painter: WifiGlobePainter(c.value)),
            ),
          ),
          const SizedBox(height: 20),
          Text(tr('nc_title'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: orange)),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(tr('nc_hint'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
          ),
        ]),
      );
}

class WifiGlobePainter extends CustomPainter {
  final double t;
  WifiGlobePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // 0 - 0.45: الواي فاي كيتخوى | 0.45 - 0.9: العالم كيبان | آخر: كيتمحا
    final fadeOut = (t / 0.45).clamp(0.0, 1.0);
    final globeIn = Curves.easeOutBack.transform(((t - 0.45) / 0.35).clamp(0.0, 1.0));
    final end = t > 0.9 ? 1 - (t - 0.9) / 0.1 : 1.0;

    final wifiBase = Offset(size.width / 2, size.height * 0.72);
    if (t < 0.5) {
      for (var i = 0; i < 3; i++) {
        final life = (1 - (fadeOut * 3 - (2 - i)).clamp(0.0, 1.0));
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 9
          ..color = orange.withValues(alpha: life);
        final r = size.height * (0.22 + i * 0.17);
        canvas.drawArc(Rect.fromCircle(center: wifiBase, radius: r), -pi * 0.8, pi * 0.6, false, paint);
      }
      canvas.drawCircle(wifiBase, 7, Paint()..color = orange.withValues(alpha: 1 - fadeOut * 0.6));
    }
    if (globeIn > 0) {
      final scale = globeIn;
      final r = size.width * 0.34 * scale;
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = legalAccent.withValues(alpha: end);
      canvas.drawCircle(center, r, line);
      canvas.drawOval(Rect.fromCenter(center: center, width: r * 2 * (0.35 + 0.35 * cos(t * 2 * pi * 2).abs()), height: r * 2), line);
      canvas.drawLine(Offset(center.dx - r, center.dy), Offset(center.dx + r, center.dy), line);
      canvas.drawArc(Rect.fromCenter(center: center, width: r * 2, height: r * 1.0), 0, pi, false, line);
      canvas.drawArc(Rect.fromCenter(center: center, width: r * 2, height: r * 1.0), pi, pi, false, line);
    }
  }

  @override
  bool shouldRepaint(WifiGlobePainter old) => old.t != t;
}

// ===== مقارنة تيليفونين =====
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});
  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  Sensi? a, b;

  Future<void> pick(bool first) async {
    final p = await Navigator.push<Sensi>(context, MaterialPageRoute(builder: (_) => const PickPhone()));
    if (p == null || !mounted) return;
    setState(() => first ? a = p : b = p);
  }

  Widget slot(Sensi? s, bool first) => Expanded(
        child: Press(
          onTap: () => pick(first),
          child: Container(
            height: 120,
            padding: const EdgeInsets.all(12),
            decoration: panel(s == null ? Colors.white24 : orange.withValues(alpha: 0.5)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(s == null ? Icons.add_circle_outline : Icons.phone_android, color: orange, size: 34),
              const SizedBox(height: 8),
              Text(s?.name ?? tr('compare_pick'),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      );

  Widget line(String label, Object x, Object y) {
    final nx = x is int ? x : null, ny = y is int ? y : null;
    final diff = (nx != null && ny != null && nx != ny) ? nx - ny : 0;
    Color colorFor(int? v, int? other) => v != null && other != null && v > other ? gold : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: panel(),
      child: Row(children: [
        Expanded(
            child: Text('$x',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: colorFor(nx, ny)))),
        Expanded(
          flex: 2,
          child: Column(children: [
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
            if (diff != 0)
              Text('${diff > 0 ? '+' : ''}$diff',
                  textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
        ),
        Expanded(
            child: Text('$y',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: colorFor(ny, nx)))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final x = a, y = b;
    return Scaffold(
      appBar: AppBar(title: Text(tr('compare')), backgroundColor: bg),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [slot(x, true), const SizedBox(width: 12), slot(y, false)]),
        const SizedBox(height: 18),
        if (x == null || y == null)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(tr('compare_hint'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
          )
        else ...[
          line(tr('general'), x.general, y.general),
          line(tr('reddot'), x.redDot, y.redDot),
          line(tr('x2'), x.x2, y.x2),
          line(tr('x4'), x.x4, y.x4),
          line(tr('sniper'), x.sniper, y.sniper),
          line(tr('look'), x.look, y.look),
          line('DPI', tr(x.dpi), tr(y.dpi)),
          line('Fire button', x.button, y.button),
        ],
      ]),
    );
  }
}
