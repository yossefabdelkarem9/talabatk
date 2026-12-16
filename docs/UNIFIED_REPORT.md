# TALABATK V3 — التقرير المفصل (U6) — doc مصاحب للنسخة المنشورة

> النسخة الحية المنشورة: **https://talabatk-v3x-report.web.app** (نفس المحتوى مصمَّم HTML/RTL).
> هذه النسخة النصية مرجع داخل المستودع، وتفصّل ما أُنجز في مرحلة U6 (18 أكتوبر 2026).
> التسلسل الكامل في `docs/PHASE_LOG.md` §8 و `docs/ACTIVE_STATUS.md`.

---

## 1) أهداف هذه الجولة (طلب المالك)

1. أكمل بقية الشغل بالكامل.
2. تقرير مفصل + نشره على Firebase.
3. تجهيز إيميل لكل مستخدم في المحاكاة.
4. إضافة مطاعم **وسوبر ماركت**.

## 2) منجز U6 بالتفصيل

### 2.1) إصلاح خطأ جوهري: مسار الكتالوج
- **المشكلة:** تطبيق العميل يقرأ القوائم من `merchants/{merchantId}/products`
  (`MenuItemRepositoryImpl` — `lib/data/repositories/menu_item_repository_impl.dart`
  رغم أن التعليق العتيق يقول `restaurants/.../menu_items`: الثوابت
  `_parentCollection='merchants'` و `_subCollection='products'` هي ما ينفَّذ).
  بينما كتالوج التاجر (والنسخة المنفصلة القديمة) يكتب في
  `restaurants/{merchantId}/menu_items` → عميل يرى قوائم فارغة.
- **الإصلاح:** `merchant_catalog_screen.dart` (التطبيق الموحد) يكتب الآن في
  `merchants/{merchantId}/products`. السياسة المعتمدة النهائية:
  - الكنالون: `merchants/{id}` + `merchants/{id}/products`.
  - مرآة قديمة (اختيارية تُزرع للتوافق): `restaurants/{id}` + `menu_items`.
- **ملاحظة توثيقية:** التعليق في `menu_item_repository_impl.dart` يذكر مساراً مخالفاً
  للكود — لم نغيّر الكود، ووثّقنا هنا أن المسار المنفذ هو `merchants/*/products`.

### 2.2) سوبر ماركت + 22 محل في النموذج الصحيح
- فئة جديدة: `cat_supermarket` (سوبر ماركت 🛒، sortOrder 11) في `categories`.
- 18 مطعماً (`mch_r01..mch_r18`) عبر 10 فئات مطاعم (15 عنصراً لكل منها).
- 4 سوبر ماركت (`mch_s01..mch_s04`) بقالة 24 صنفاً لكل منها
  (لبن/عيش/بيض/زيت/سكر/أرز/مكرونة/شاي/مياه/عصائر/جبنة/طحينة/عسل/تمر/مكسرات/…).
- كل محل = `merchants/{id}` (مع `isApproved:true`, `storeType`, `storeName`,
  `logo` (placehold.co), `rating`, `deliveryFee`, `minimumOrder`,
  `estimatedDeliveryMinutes`, `isOpen`, إحداثيات القاهرة الكبرى) + مرآة `restaurants/{id}`.
- عربي حقيقي في الأسماء والأوصاف. الأسعار بالجنيه المصري وأول ما فوق 100 خصم 15%.
- مجموع الكتابة: 22 محل + 22 مرآة + 342 عنصراً + 11 فئة.

### 2.3) حسابات المحاكاة (7 + أدمن حقيقي)
جميعها `emailVerified=true` + اسم + هاتف + كلمة `Test@1234`:

| الدور | البريد | المرتبط |
|---|---|---|
| عميل | `customer@talabatk.app` (+201000000101) | users + عنوان افتراضي (الدقي) |
| عميل | `customer2@talabatk.app` (+201000000104) | users + عنوان افتراضي (المهندسين) |
| تاجر | `merchant@talabatk.app` (+201000000103) | merchants/{uid} «مطعم طلباتك التجريبي» (كشري 6 عناصر) |
| تاجر | `merchant2@talabatk.app` (+201000000106) | «بيتزا طلباتك التجريبية» (6 عناصر بيتزا) |
| تاجر | `merchant.super@talabatk.app` (+201000000107) | «سوبر ماركت طلباتك» (8 منتجات بقالة) |
| سائق | `driver@talabatk.app` (+201000000102) | drivers/{uid} — أونلاين+متاح |
| سائق | `driver2@talabatk.app` (+201000000105) | drivers/{uid} — أوفلاين |
| إدارة | `yossef7744ah@gmail.com` (حقيقي، `Talabatk@2026!`) | claim `admin=true` |

- كل حساب تاجر مرتبط بمحله عبر `merchants.ownerUid == uid` (نفس جسر القواعد
  `merchantOwned()` — الكتالوج داخل التطبيق يعمل فوراً دون انتظار Blaze).
- عناصر التجار التجريبيين مكتوبة في المسار الصحيح `products`.

### 2.4) فهارس (composite)
أضيف في `firestore.indexes.json` ونُشرت:
- `merchants: isApproved↑ + isOpen↑ + rating↓` — قسم "الأكثر رواجاً".
- `merchants: isApproved↑ + storeType↑ + rating↓` — احتياط لاستعلامات التصنيف
  التي تضيف ترتيباً بالتقييم لاحقاً.
- نُشر: `firebase deploy --only firestore:indexes` — الفحص بعد اكتمال البناء
  ناجح (top rating 4.9).

### 2.5) إيقاف مواقع hosting القديمة (إحالات)
- `talabatk-v3x-merchant` + سائق: استُبدل محتواهما بصفحة إحالة عربية أنيقة
  (meta refresh 5 ثوانٍ + زر) → `https://talabatk-v3x.web.app`.
- اكتشاف: الهدف السابق `driver → driver-talabatk` كان موقعاً **خارج المشروع
  الحالي** (403). أنشأنا `talabatk-v3x-driver` داخل المشروع وربطنا الهدف به.
- الإدارة (`talabatk-v3x-admin`) تظل منشورة كما هي.

### 2.6) التقرير المنشور
- صفحة HTML عربية RTL مصمَّمة بدليل كامل: https://talabatk-v3x-report.web.app
  (ملخص تنفيذي + روابط + جدول حسابات + بيانات المحاكاة + أخطاء/إصلاحات + مراحل
  + إثباتات جودة + أمان + متبقٍ + أوامر مرجعية). هدف جديد `report` في
  `firebase.json` و`.firebaserc`.

## 3) إثباتات الجودة

| الفحص | النتيجة |
|---|---|
| `flutter analyze` (التطبيق الموحد) | No issues found |
| `flutter test` | **169/169 All tests passed** |
| `node scripts/verify_seed.js` | **14/14 جميع التحققات ناجحاً** (بعد بناء الفهرس) |
| Web مفحوص (روابط 4) | 200 OK ×4 |
| APK split-per-abi | armeabi-v7a 28.8MB / arm64-v8a **30.9MB** / x86_64 32.4MB (+ universal 68MB) |

## 4) مقالات أثناء التنفيذ (قُررت في الكود)
- تصحيح متطلبات verify: عدد المحلات المعتمد = 25 (18+4+3 تجار)؛ المستخدمون = 7
  (الأدمن بلا `users` doc عمداً — claim يكفي).
- سياسة خصم موحدة للعناصر: فوق 100 ج.م يُضاف خصم 15% تلقائياً (قاعدة تجريبية موثقة).

## 5) المتبقي بعد U6 (مختصر)
1. **Blaze** (لا تزال Spark): Functions/FCM/Dispatch + عودة القواعد إلى claims-only.
2. **باسورد الأدمن المؤقت**: غيّر `Talabatk@2026!` من الكونسول فوراً.
3. `gh auth login` ثم الدفع إلى GitHub.
4. مواقع الإحالة (سائق/تاجر) مؤقتة — إلغاؤها النهائي بعد اكتمال ترحيل المستخدمين.
5. حذف أرشيف `restaurants` القراءة القديمة (res_001..030) بعد اكتمال المرحلة
   القادمة إن هاجرنا كل شيء إلى المسار المعتمد.

## 6) الروابط النهائية

| الوصف | الرابط |
|---|---|
| التطبيق الموحد | https://talabatk-v3x.web.app |
| لوحة الإدارة | https://talabatk-v3x-admin.web.app |
| **هذا التقرير (كامل HTML)** | **https://talabatk-v3x-report.web.app** |
| إحالة السائق | https://talabatk-v3x-driver.web.app |
| إحالة التاجر | https://talabatk-v3x-merchant.web.app |
