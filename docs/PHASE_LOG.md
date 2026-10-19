# TALABATK V3 — السجل التنفيذي الكامل (PHASE LOG)

> **هذا السجل يوثّق بالتفصيل الدقيق كل ما تم بناؤه في مشروع talabatk-v3x من الابتداء حتى تاريخه،
> بالقرارات والأدلة. استكمالاً منطقياً لـ `docs/ACTIVE_STATUS.md` (مصدر الحقيقة الموحد).**
> آخر تحديث: 18 أكتوبر 2026.

---

## 0) السياق العام

- **المشروع:** talabatk-v3x (مشروع Firebase جديد نظيف) — projectNumber `655685682029`، خطة Spark.
- **المسار:** `D:\Projects\delevary app\dl_app\V3\talabatk\` (مونوريبو git على `main`).
- **التطبيقات:** Customer (Android/iOS/Web)، Driver (Android)، Merchant (Android/Web)، Admin (Web فقط).
- **الدفع:** COD فقط (بنية تسمح ببوابات لاحقة). واجهات عربية RTL.
- **البيئة:** Flutter على `D:\flutter sdk\flutter\bin\flutter.bat` (المسار فيه مسافة — سبب مشاكل
  native-assets). Firebase CLI 15.14.0 موثّق عبر refresh token في
  `%USERPROFILE%\.config\configstore\firebase-tools.json`. Node v24.14.1.

---

## 1) المرحلة 0 — الحفظ والتنظيم

- حفظ الشيفرة الكاملة في مونوريبو git (commits: `f6563e3`, `5007995`, `0c68560`, `69bf0c1`).
- أداة مساعدة: `tool\ws.ps1` لتشغيل أوامر متعددة الحزم.
- أُنشئت `docs/ACTIVE_STATUS.md` كمصدر مرجع رسمي واحد.

## 2) المرحلة 1 — Firebase + القواعد

- إنشاء مشروع `talabatk-v3x` (Spark) وربط التطبيقات ×4 عبر flutterfire configure.
- نشر `firestore.rules` + `firestore.indexes.json` + `storage.rules` — أُغلقت ثغرتا مسار
  الـ claim الدخيل للسائق، وأصبح أنفيذ الطلب (cancel) من العميل فقط.
- **قيّد:** بلا Blaze لا يمكن نشر Cloud Functions — عوضناه بجسور مؤقتة (بند 5).

## 3) المرحلة 2 — تطبيق العميل (تثبيت نهائي)

- إصلاح duplicate `// ignore: must_be_immutable` في `test\unit\router\route_guard_test.mocks.dart`.
- **native assets:** مسار Flutter فيه مسافة يُفسد hooks — الحل عبر `dependency_overrides` في
  pubspec العميل: `path_provider_android: 2.2.17` و `path_provider_foundation: 2.4.0`.
- **COD فقط:** حقل `paymentMethod` ('cod' افتراضي) في `OrderEntity/OrderModel`
  (toJson/fromJson/كتابة sub_orders) + سطر "طريقة الدفع: نقداً عند الاستلام (كاش)" في ملخص الطلب
  بلون `AppColors.orangeAccent`؛ حدّثنا `order_model_test.dart` → **169/169 اختبار ناجح**.
- **زرع البيانات:** `scripts/seed_firestore.js` — Firestore REST `:commit` دفعات 400 وثيقة،
  مصادقة بـ refresh token. زُرع 490 وثيقة:
  - 10 فئات: `cat_pizza/burger/koshary/grill/sweets/drinks/shawarma/seafood/breakfast/coffee`
  - 30 مطعماً `res_001..res_030` + 450 عنصر قائمة في `restaurants/{id}/menu_items`.
  - دروس مسجّلة: أسماء المستندات نسبية (بدون موجات `projects/.../documents`)؛ لا تمرّ
    `updateMask: {fieldPaths: []}` فارغاً (يتسبب بوثيقة بلا حقول).
- **إصدارات:** APK release 30.5MB؛ **Web: https://talabatk-v3x.web.app**.
- **Commits:** `d4f0f72` (COD+seed+إصلاحات)، `73ad7bc` (APK+web).

## 4) المرحلة 3 — تطبيق السائق (تثبيت نهائي)

- **دخول ذاتي للسائق** (بلا functions): ينشئ `drivers/{uid}` بنفسه؛ قاعدة `isDriverActor()`
  = doc-exists كجسر — **يرجع النظام claims-only في المرحلة 6**.
- **توحيد الحالة:** إلغية `pendingDriverAcceptance` نهائياً:
  - التاجر يجعل `readyForPickup` → السائق يرى العمولة الحية (popup)
    status==readyForPickup && driverId==null && rejectedDrivers لا يحوي uid
  - قبول عبر transaction ذرية → `driverAssigned` + `driverId` + parent order `driverIds` arrayUnion
  - رفض → يبقى الطلب `readyForPickup` مكانه.
- **قراءات السائق بقيود مسجّلة** (مطلوبة في rules): `where('driverId', isEqualTo: uid)`، وحركنا
  composite indexes: `sub_orders(driverId,status,createdAt desc)` + `sub_orders(driverId,createdAt desc)`.
- **عبء السائق:** القبول يرفع `drivers/{uid}.activeOrders+=1` + `isAvailable:false`؛ التسليم يعيدها.
  الخروج يضبط isOnline/isAvailable=false.
- **ال-android:**
  - package: **`com.example.talabatkd`** (حُذف `com.talabatak.talabatak_driver`).
  - desugaring (`desugar_jdk_libs:2.1.4`) + `multiDexEnabled=true` (بسبب flutter_local_notifications).
  - `gradle.properties`: `kotlin.incremental=false`, `org.gradle.parallel=false`, `org.gradle.workers.max=1`
    (حل "Could not close incremental caches / Storage is already registered" AssertionError).
  - `GRADLE_USER_HOME` دائم: `D:\gradle_home` (قرص C مشبع) — **يجب ضبطه قبل كل بناء**.
- geolocator بـ timeLimit 30s؛ background listener يرصد pool الحيّة.
- `registerDriver` callable مكتوبة في `functions/index.js` (نُشرة غير منصرة — ليست نقرة).
- **إصدار:** analyze نظيف؛ **APK release 18.1MB**. **Commits:** `2dbaff8`, `92d989e`.

## 5) المرحلة 4 — تطبيق التاجر (تثبيت نهائي)

- **هندسة الكاطالوج** (عقد مستقر مع العميل دون تغيير كوده):
  - onboarding التاجر ينشئ `merchants/{m}` **و** `restaurants/{m}` بنفس المعرّف.
  - المنتجات تُرفع في `restaurants/{m}/menu_items` بحقول: `restaurantId, categoryId, name, description,
    price, discountPrice, imageUrl, isAvailable, sortOrder`.
- **شاشة المنتجات كاملة** `products_screen.dart`: قائمة حية + إنشاء/تعديل/حذف عبر dialog بنتيجة
  record ثلاثية `(_MenuItemAction, MenuItemModel?)` (Dart 3) + switch متاح + dropdown فئات من
  `categories` + اختيار صورة (`image_picker ^1.2.1`) ورفع إلى Storage `merchant_products/{uid}/...`.
- **إدارة الطلبات:** أزيلنا dispatch محلي وكتابة على parent orders (rules تمنع) — كل التحولات عبر
  sub_orders فقط + `updatedAt`.
- **Rules bridges (خطة Spark):**
  - `merchantOwned(merchantId)` = exists && `get(merchants/{id}).ownerUid == uid` — مستخدمة في
    sub_orders/products/restaurants+menu_items للصيادة.
  - storage.rules مسار `merchant_products/{ownerUid}` بطريقة uid-based (قواعد Firestore لا
    تشير إلى doc مباشرة).
  - **يجب استرجاع ذلك إلى merchantDocId claim في المرحلة 6.**
- **إصدارات:** analyze نظيف؛ **APK release 18.8MB**؛ **Web: https://talabatk-v3x-merchant.web.app**
  (أول multi-site: `firebase hosting:sites:create talabatk-v3x-merchant` + `targets:apply hosting merchant`
  — إعادة ربط target للاستبدال: `firebase target:clear hosting <target>`).

## 6) المرحلة 5 — لوحة الإدارة (تثبيت نهائي)

### 6.1) مشكلة الصلاحيات → الحل (جسر Spark للـ Admin SDK)
- لوحة الإدارة تحتاج claim `admin` — بلا functions في Spark، أعدنا الأمر محلياً عبر Admin SDK:
  1) محاولات identitytoolkit REST (v1 و v2 و /admin/v2) أعطت **CONFIGURATION_NOT_FOUND**.
  2) أنشأنا SA عبر IAM REST: `scripts/bootstrap_service_account.js` — ينشئ SA
     `firebase-admin-sdk@talabatk-v3x.iam.gserviceaccount.com` + role `roles/editor` على المشروع
     + يكتب المفتاح في `scripts/.secrets/service_account.json` (**مجلد .secrets داخل .gitignore،
     يمنع الرفع للgit مطلقاً**).
  3) Admin SDK أعطي نفس الخطأ `auth/configuration-not-found` في البداية — **السبب الحقيقي:
     Authentication لم يكن مفعّلاً في الكونسول للمشروع الجديد**. بعد تفعيل مستخدم Email/Password
     من الكونسول (فعل الإدارة بخطوة يدوية) عمل كل شيء 100%.
  4) أنشأنا حساب أدمن بالسكربت: `yossef7744ah@gmail.com` / uid `rXFcUeUovUQxqzcJBXqOPhWqU5t2`
     + **claim `admin:true` مؤكد**. **باسورد مؤقت `Talabatk@2026!` — يجب تغييره بعد أول دخول**.
  - أدوات سكربت: `scripts/set_role_claim.js <email> <claim> [value]` (يعقم أي claim:
    admin / merchantDocId / ...) + `scripts/diag_it_config.js` للتشخيص.

### 6.2) إصلاح firebase_options الإدارة
- كُشف أن `apps/talabatak_admin/lib/firebase_options.dart` كان يشير إلى **المشروع القديم
  talabatk-f69de** (Android/iOS). أُعيد التوليد: `flutterfire configure --project=talabatk-v3x
  --platforms=web` (بعد حذف الملف حتى لا علّق في prompt تفاعلي). الآن كله `talabatk-v3x`.

### 6.3) الهندسة المقترحة للوحة
- **Login + بوابة claim:** `lib/main.dart` + `lib/presentation/screens/login_screen.dart`.
  أي مستخدم بدون `admin=true` يُسجّل خروجه تلقائياً؛ `getIdTokenResult(true)` يجدد التوكن
  (حتى لا ينتظر الطرور ساعة حتى يظهر claim جديد).
- **لوحة 6 تبويبات** `admin_dashboard_screen.dart`:
  | # | التاب | المهام |
  |---|-------|--------|
  | 0 | التجار | قائمة merchants + switch isActive |
  | 1 | السائقين | isOnline/activeOrders/isActive + switch |
  | 2 | العملاء | قائمة role==customer + حظر/فك |
  | 3 | الطلبات | أحدث sub_orders (createdAt desc) + تفاصيل expand + إلغاء أو إعادة إسناد |
  | 4 | سجل الأحداث | audit_logs (read = isAdmin فقط من rules) |
  | 5 | المؤشرات | count agg: نشطة/مكتملة/سائقون أونلاين/عملاء + إيراد delivered (limit 500) |
  - إعادة الإسناد: `status=readyForPickup` + `driverId` delete + `rejectedDrivers` arrayUnion.
- **Pagination عامة:** `lib/presentation/widgets/paginated_stream_list.dart`
  (limit + scroll near-bottom → grow؛ بدون orderBy لا يحتاج composite indexes).
- **بناء:** `flutter analyze` نظيف (No issues) + `build web --release` ناجح.

### 6.4) نشر الإدارة
- `firebase hosting:sites:create talabatk-v3x-admin` + `.firebaserc` target:
  `admin → talabatk-v3x-admin` (استبدلت القيمة القديمة `admin-talabatk`).
- نشر كامل: `firebase deploy --only hosting:admin` → **https://talabatk-v3x-admin.web.app** (200 OK).

---

## 7) الأوامر المرجعية

| الأمر | النتيجة |
|---|---|
| تفعيل Authentication من الكونسول (يدوي) | إصلاح identitytoolkit admin config |
| `node scripts/bootstrap_service_account.js` | SA + editor + مفتاح محلي (idempotent) |
| `node scripts/set_role_claim.js yossef7744ah@gmail.com admin true` | إسناد claim |
| `firebase deploy --only hosting:admin` | لوحة الإدارة ← |
| `firebase deploy --only hosting:merchant` | تطبيق التاجر web ← |
| `firebase deploy --only hosting:app` | العميل web ← |
| `$env:GRADLE_USER_HOME="D:\gradle_home"; flutter build apk --release` | بناء APK (سائق/تاجر) |
| `node scripts/seed_firestore.js [--dry]` | زرع 490 وثيقة |

**الرُوابط المنشورة:**
- العميل: https://talabatk-v3x.web.app
- التاجر: https://talabatk-v3x-merchant.web.app
- الإدارة: https://talabatk-v3x-admin.web.app
- باسورد الأدمن المؤقت في (6.1) — غيّره فور الدخول.

## 8) المرحلة U — التطبيق الموحد (TALABATK Unified)

> قرار موثّق من المالك: **تطبيق واحد لكل الأدوار** مبني على قاعدة تطبيق العميل
> (`talabatak_customer`)، مع شعار نصي فخم مؤقت، وإيقاف الاستضافة المنفصلة للمكاتب
> القديمة تدريجياً (الإدارة تظل كونسول ويب مستقلاً حياً).

### 8.1) U1 — الأساس (commit `43251c9`)
- `RoleResolver` (`lib/core/services/role_resolver.dart`): claim `admin` →
  `merchants` بشرط `ownerUid==uid` → `drivers/{uid}` → عميل. يُستدعى مرة بالجلسة
  من Splash بعد `initialize()` وبنتيجه `authProvider.userRole`.
- `RouteGuard` موجه بالأدوار: admin→`/admin`، merchant/store→`/merchant`،
  driver→`/driver`، العميل→`/home`؛ حماية تبادل العبرة بين الهباات.
- `UnifiedAuthScreen`: تبويبَي دخول/تسجيل لكل الأدوار (بديل شاشة الدخول).
- `TalabatkLogo` (شعار نصي «طلباتك» + TALABATK) — قائم للتبديل بلاتيف.
- `lightTheme` كامل + `ThemeController` (داكن افتراضي) + `SharedSettingsScreen`
  (بطاقة دور، مظهر، إعادة تعيين كلمة المرور، تعديل الملف، خروج).
- routes جديدة: `/driver` `/merchant` `/admin` `/settings`. **169/169 اختبار ناجح.**

### 8.2) U2 — نقل الأدوار (commit `2230370`)
- **السائق:** `role/driver/driver_orders_screen.dart` — طابور `readyForPickup`
  عبر يابسة على الجسر، استلام Atomic Transaction، أزرار مراحل التسليم، اتصال/
  واتساب/ملاحة، + `driver_history_screen.dart` (سجل ومحفظة 15 ج.م/تسليم).
- **GPS سايق:** `Geolocator` بتيار 10م → `drivers/{uid}` (lat/lng/isOnline/
  isAvailable) بـ set+merge — مصدر التتبع الحي للعميل.
- **التاجر:** `role/merchant/merchant_hub_screen.dart` دخلاء عبر يابسة
  `merchants` بشرط `ownerUid` (مطابق لجسر القواعد)، مفتاح `isOpen` يزامن
  `merchants` و `restaurants` معاً، مؤشرات + طلبات + `merchant_catalog_screen.dart`
  (كتالوج `restaurants/{id}/menu_items` — نفس مبدلة العميل + رفع صور Storage).
- **الإدارة:** نقل شبه حرفي: `admin_panel_screen` + 6 تبويبات +
  `paginated_stream_list` إلى `presentation/screens/role/admin/` و `widgets/common/`.

### 8.3) U3 — التتبع الحي (commit `0096f95`)
- تفويض المشهد الأمني للمواءم: ملاك دفرة claim مسبقاً — عزل انتخاب السائق
  على مفتاح `driverName` خارج قائمة `hasOnly` المسموحة — أُلغي.
- التتبع الحي موثّق مدمجاً سابقاً في العميل: `order_details_screen.dart` يقرأ
  `sub_orders.{parentOrderId}` → `driverId` → يداوم `drivers/{id}` ويَعرض
  flutter_map بعلامتي سائق+عميل، وتُطلع خطوة زمنية عربية (`nameAr`).

### 8.4) U4 — حسابات الاختبار (commit `b21a21b`)
- `scripts/create_test_accounts.js` (firebase-admin عبر SA — idempotent):
  - `customer@talabatk.app` / `driver@talabatk.app` / `merchant@talabatk.app`
    كلمة المرور `Test@1234` — موثّقون `emailVerified=true` من البداية.
  - `users/{uid}` لكل حساب + `drivers/{uid}` (تصح virtus isDriverActor) +
    `merchants/{uid}` و `restaurants/{uid}` متطابقة + 3 عناصر قائمة.
- الأدمن الحقيقي: `yossef7744ah@gmail.com` (claim `admin=true`).

### 8.5) U5 — QA + البناء + النشر
- `flutter analyze` نظيف + **169/169 اختبار ناجح**.
- APK موحّد release: `build\app\outputs\flutter-apk\app-release.apk` (**68MB**
  — كل ABIs؛ استعمل `--split-per-abi` لاحقاً لتقليص الحجم).
- **Web موحّد منشور: https://talabatk-v3x.web.app** (200 OK) — يخدم كل الأدوار.
- مجموعات commitsU: `43251c9` → `2230370` → `0096f95` → `b21a21b`.

---

## 9) المرحلة U6 — إكمال + محاكاة كاملة + تقرير منشور (18 أكتوبر 2026)

### 9.1) اكتشاف وإصلاح جوهري: مسار الكتالوج
- **الاكتشاف:** العميل يقرأ القوائم من `merchants/{id}/products`
  (`MenuItemRepositoryImpl` تنفيذياً) بينما كتالوج التاجر يكتب في
  `restaurants/{id}/menu_items` → قوائم فارغة في التطبيق فعلياً.
- **الإصلاح:** توحيد المسار المعتمد `merchants/{id}/products` في الكتالوج الموحد
  وفي كل السكربتات؛ `restaurants/{id}` + `menu_items` تُزرع كمرآة توافق فقط.
- التوثيق: التعليق العتيق في `menu_item_repository_impl.dart` يخالف الكود —
  المسار المنفذ هو `merchants/*/products` (موثق دون تعديل الكود).

### 9.2) محاكاة: سوبر ماركت + مطاعم
- `scripts/store_templates.js`: استخراج `MENU_TEMPLATES` من `seed_firestore.js`
  (runtime regex + eval — مزامنة تلقائية) + تمبلت بقالة 24 صنفاً + 11 فئة
  (شاملة `cat_supermarket` 🛒 sort 11).
- `scripts/seed_stores.js` (idempotent، firebase-admin): 18 مطعماً
  (`mch_r01..r18`) + 4 سوبر ماركت (`mch_s01..s04`) + مرايا `restaurants` —
  366 عنصراً؛ حقول كاملة `isApproved/storeType/storeName/rating/deliveryFee/...`.
- `scripts/verify_seed.js`: يحاكي أشكال استعلامات التطبيق بالضبط — 14/14 ✅.

### 9.3) حسابات المحاكاة (7 + أدمن)
- `create_test_accounts.js` مُوسّع: عميلان (بعناوين افتراضية)، سائقان
  (أونلاين/أوفلاين)، ثلاثة تجار (كشري/بيتزا/سوبر ماركت) مرتبطين بـ
  `merchants.ownerUid==uid` مع منيو صحيح المسار. كل كلمات المرور `Test@1234`.
- الأدمن الحقيقي كما هو (`yossef7744ah@gmail.com` / claim admin).

### 9.4) فهارس
- إضافة `merchants: isApproved+isOpen→rating↓` (الأكثر رواجاً) و
  `isApproved+storeType→rating↓`؛ نشر `firestore:indexes` والتحقق بعد اكتمال
  البناء (top rating 4.9 في استعلام الأكثر رواجاً ✅).

### 9.5) مواقع hosting
- إنشاء موقعين جدد داخل المشروع: `talabatk-v3x-report` (هدف `report`) و
  `talabatk-v3x-driver` (هدف `driver` بعد أنهيار الهدف القديم 403 — كان
  `driver-talabatk` تابعاً لمشروع آخر لا نملك صلاحية عليه).
- إحالة سائق/تاجر: صفحة عربية مع meta refresh → `https://talabatk-v3x.web.app`.
- **التقرير المنشور:** https://talabatk-v3x-report.web.app (HTML مُنسّق RTL،
  ومصاحب نصي `docs/UNIFIED_REPORT.md`).
- نشر شمل: app (بناء建设单位 web جديد) + merchant + driver + report (كلها 200 OK).

### 9.6) قياسات بناء
- APK split-per-abi: 28.8 / **30.9** / 32.4MB (+ universal 68MB).
- `flutter analyze` نظيف + **169/169 اختبار** + فحص روابط 200 ×4.

### 9.7) جولة إضافية U6.1 — سد فجوة القياسات (سائق/تاجر)
- استخراج «منطق خالص» قابل للاختبار من الشاشتين دون تغيير سلوك:
  - `role/driver/driver_order_logic.dart`: فلتر العروض (`isOfferForDriver`)،
    تقييم البلدي لدى الرفض (`pickBestDriver` — توليف rating/مسافة²/حِمل)،
    `driverStatusAr`، `driverStageAction` (سُلّم زر الحالة) + `driverActiveStatuses`.
  - `role/merchant/merchant_hub_logic.dart`: تجميع مؤشرات لوحة التاجر
    (`computeMerchantStats`)، `isActiveOrderStatus`، `merchantStatusAr`،
    `merchantStageAction` (قبول/رفض/تجهيز→استلام).
- الشاشات أُعيد ربطها بالمنطق (نفس النصوص/الأزرار سلوكياً).
- اختبارات: `test/unit/role/driver_order_logic_test.dart` +
  `merchant_hub_logic_test.dart` — 29 اختباراً جديداً → **198/198 كلياً**،
  analyze نظيف.
- النتيجة: فجوة «لا اختبارات سائق/تاجر» مغلقة على مستوى منطق الأعمال
  (الجسر البرمجي widget مع Firebase يبقى إختياراً لاحقاً).

**Commits U6:** إصلاح كتالوج + قوالب/سكربتات + حسابات موسّعة + فهارس + إحالات +
تقرير + وثائق (انظر git log بعد commit هذه المرحلة).

---

## 10) المتبقي (قبل المرحلة 6/7)

1. **ترقية Blaze** لنشر Functions: `registerDriver`، عودة rules إلى claims-only، FCM،
   Dispatch (Haversine + مهلة 45 ث).
2. تغيير باسورد الأدمن المؤقت بعد أول دخول (`Talabatk@2026!` — حرج).
3. فجوة اختبارات السائق/التاجر سُدَّت منطقياً (U6.1: 29 اختباراً → 198/198)؛
   يبقى مستقبلاً رغب widget/دفق مبني على محاكي Firestore.
4. تبويب المستخدمين `role == "customer"` يعمل مع limit فقط؛ عند إضافة orderBy نصنع
   composite index في `firestore.indexes.json` وننشره.

---

**التالي: المرحلة 6/7 — الرجوع إلى claims-only بعد Blaze + FCM + Dispatch + e2e كامل،
مع اعتبار التطبيق الموحد هو القاعدة الوحيدة للعملاء (سائق/تاجر/عميل/إدارة).**
