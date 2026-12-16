# TALABATK — الحالة الفعلية الموحدة (المصدر الوحيد للحقيقة)

> **هذه الوثيقة هي المرجع الوحيد المعتمد لمعرفة ما هو منفذ فعلاً وما ليس منفذاً.**
> كل مستندات التوثيق الأخرى والتقارير تمثل لحظات زمنية ولا تُعد إثباتاً للحالة الحالية.
> آخر تحديث موثق سابق: أكتوبر 2026. أضيفت مراجعة المستودع أدناه في 15 ديسمبر 2026.

## مراجعة المستودع — 15 ديسمبر 2026

- النسخة المرجعية الحالية موجودة في `active-project/`؛ النسخ السابقة محفوظة دون حذف في `archive/`.
- الفحص محلي فقط؛ لم يتم الاتصال بخدمات Firebase الحية أو النشر إليها.
- حالة Git عند بدء تنفيذ التوحيد كانت نظيفة؛ التغييرات الحالية تخص توحيد التوجيه وأهداف البناء فقط. لا تُنفذ reset أو checkout هدّام.
- كود Functions يتضمن إسناداً يعتمد Haversine ومهلة عرض، وإرسال FCM وسجل أحداث. وجود الكود لا يثبت نشره أو نجاحه على الأجهزة.
- القواعد الحالية ما زالت تتضمن جسور صلاحيات مؤقتة للسائق والتاجر؛ يجب اختبارها وإزالتها أو استبدالها قبل الإطلاق.
- شاشة سجل السائق تعرض مبلغاً تجريبياً ثابتاً، ولا يوجد دفتر محفظة مالي فعلي للمتجر أو السائق. لم يظهر مستورد CSV في الكود.
- ملفات Firebase وإعدادات Emulator موجودة محلياً؛ لم تُنشأ أو تُعدّل موارد سحابية في هذه المراجعة.
- قرار المالك: التطوير مجاني بالكامل حتى اكتمال المنتج؛ لا Blaze ولا موارد حية الآن. القيمة الافتراضية في `.firebaserc` هي `demo-talabatak`.
- تطبيق Flutter الموحد مضبوط افتراضياً لاستخدام Auth/Firestore/Storage Emulator، مع تعطيل FCM/Analytics/Crashlytics في وضع Emulator.
- هدف البناء النشط الوحيد هو `apps/talabatak_customer/` ويضم واجهات العميل والتاجر والسائق والإدارة. مجلدات التطبيقات الثلاثة المنفصلة محفوظة كمرجع قديم، ومستبعدة من workspace وCI والإصدارات؛ لا تُحذف ضمن هذا القرار.
- التوجيه ينتظر نتيجة RoleResolver ولا يعامل خطأ الصلاحيات/الاتصال كدور عميل؛ مسارات الأدوار الفرعية وصفحات العميل محمية من الحسابات ذات الأدوار الأخرى.
- تحقق تشغيل 15 ديسمبر 2026: Flutter Web debug استجاب على localhost، صفحة onboarding ظهرت في المتصفح دون أخطاء JavaScript، وEmulator UI وAuth وFirestore وStorage بدأت محلياً.
- تحقق الصلاحيات محلياً: مستخدم وهمي أنشأ مستنده في Firestore بنجاح، ومحاولة قراءة مستند مستخدم آخر رُفضت بـ HTTP 403. قواعد Storage رُفضت للمسارات الخاصة وسمحت بالقراءة العامة للـ assets غير الموجودة (404).
- تحقق هذه المرحلة: `flutter analyze` بلا مشاكل؛ `flutter test` **206 ناجحة**؛ و`flutter build web --release` نجح. لم يُنشر إلى Firebase الحي.
- أضيف `scripts/run_local.sh` لتجهيز الحزم وتشغيل المحاكيات والتطبيق معاً على `127.0.0.1:5173`.
- إعدادات Firebase لبعض المنصات تشير إلى project IDs مختلفة؛ يجب توحيدها واختبارها قبل اعتبار Android/Web/Desktop متكافئة.
- Flutter متاح في بيئة التطوير الحالية، لكن ليس في PATH؛ يستخدم المشغل SDK من `$HOME/flutter/bin/flutter` إن توفر.
- `functions/package.json` يحدد Node 24؛ بيئة التطوير الحالية على Node 22، لذلك لم تُشغل Functions Emulator. نجح lint وsyntax check على Node 22، لكن ذلك لا يثبت توافق runtime على Node 24.
- `.dart_tool/package_config.json` المحلي بُني من جديد عبر `flutter pub get` بعد أن كان يشير إلى مسارات Windows.
- أزيلت بيانات دخول كانت مدونة في هذا الملف من نسخة العمل. إذا سبق نشرها في Git أو مشاركتها، يجب تدويرها؛ حذفها من الملف الحالي لا يزيلها من تاريخ Git.

---

## 1) القرارات المؤسسية المعتمدة (نهائية)

| البند | القرار |
|---|---|
| النسخة المستكملة | **V3 — talabatk (المونوريبو)** |
| الاستراتيجية | Git + GitHub محفوظ، وبناء تطبيق Flutter موحد واحد لكل الأدوار |
| الدفع | **COD فقط** في المرحلة الأولى (بنية domain جاهزة لبوابات لاحقاً) |
| Firebase | **مشروع جديد نظيف** بدل talabatk-f69de |
| V1 القديم (`delevary_application_1`) | محفوظ في `archive/legacy-projects/` — لا يبنى عليه |
| `delel 2\delevary_application_1` | محفوظ في الأرشيف كنسخة مستقلة؛ لم يُحذف |
| worktree قديم | محفوظ في `archive/worktrees/` للرجوع عند الحاجة |

> **ملاحظة تاريخية:** الأقسام أدناه تسجل مراحل وتوثيقاً من أكتوبر 2026 وما قبله. إذا تعارضت مع مراجعة 15 ديسمبر أعلاه أو مع `.azure/project-plan.md`، فالمراجعة الحالية هي المرجع. لا تُستخدم أرقام الاختبارات أو ادعاءات النشر القديمة كإثبات للحالة اليوم.

## 2) واقع التطبيقات

| المكوّن | الحالة الفعلية |
|---|---|
| `apps/talabatak_customer/` | تطبيق Flutter النشط الوحيد: تجربة العميل، ووحدات التاجر (`/merchant`) والسائق (`/driver`) والإدارة (`/admin`) بعد تسجيل الدخول |
| `apps/talabatak_driver/`, `apps/talabatak_merchant/`, `apps/talabatak_admin/` | تطبيقات قديمة محفوظة للمقارنة والرجوع، ومستبعدة من workspace وCI والبناء؛ لا تُحذف قبل تدقيق أي اختلافات غير منقولة |

## 3) Backend (functions/index.js + rules)

- ✅ يوجد `runDispatchEngine` مع تقييم مسافة Haversine ومهلة للعرض؛ تشغيله الفعلي على Firebase غير متحقق في هذه المراجعة
- ✅ `stuckOrderRecovery` كل 15 دقيقة + `audit_logs`
- ✅ `setRole` (custom claims)
- ⚠️ يوجد كود إرسال FCM وتنظيف الرموز غير الصالحة؛ وصول الإشعارات للأجهزة ونشر الوظائف غير متحققين هنا
- ❌ لا Dual-Write، لا Geohash
- ⚠️ يتضمن المصدر قيوداً لمسار claim وإلغاء العميل، مع جسور مؤقتة؛ حالة القواعد المنشورة تحتاج تحققاً مستقلاً
- ✅ `storage.rules`: مسار `merchant_products/{merchantId}` (قراءة عامة/كتابة merchant claim أو admin)

## 3ب) ملاحظات المرحلة 4 (Merchant) — سجَّلت بالتفصيل

- كاطالوج المنتجات: **`restaurants/{restaurantId}/menu_items`** (نفس معرّف merchants/{id}) — حقول متوافقة
  مع الكول: `restaurantId, categoryId, name, description, price, discountPrice, imageUrl, isAvailable, sortOrder`.
- الشاشة: `lib/presentation/screens/products/products_screen.dart` (رفع صورة → Storage `merchant_products/{uid}`،
  قائمة فئات حيّة، switch متاح، edit/delete عبر dialog بنتيجة record ثلاثي).
- `merchant_auth_repository.completeOnboarding` يُنشئ `merchants/{m}` **و** `restaurants/{m}` بنفس المعرّف؛
  `updateMerchantStatus` (open/close) يزامن الاثنين.
- التاجر **لا يكتب على parent orders** (rules تمنعه) — التحوّلات عبر sub_orders فقط + `updatedAt`.
- rules: `merchantOwned(merchantId)` (exists + get(ownerUid)==uid) كجسر Spark — **يرجع لـ merchantDocId claim في المرحلة 6**.
- storage.rules: مسار `merchant_products/{ownerUid}` uid-based (قاعدة Firestore لا تُشير لـ doc).
- analyze نظيف، **APK release 18.8MB**، **Web منشور: https://talabatk-v3x-merchant.web.app**
  (أنشأنا أول hosting site ثاني: `talabatk-v3x-merchant`; target: merchant).

## 3ج) ملاحظات المرحلة 5 (Admin) — سجَّلت بالتفصيل

- **Login + بوابة claim:** شاشة دخول بريد/باسورد (عربي). بعد sign-out تلقائي لأي يوزر
  `admin!=true` (`_verifyClaim` بـ `getIdTokenResult(true)` — تجديد توكن عند التغيير).
- **6 تبويبات:** التجار / السائقين + عرض حالة العمل، العملاء (حظر/فك) / الطلبات (إلغاء،
  إعادة إسناد لسائق: status=readyForPickup + driverId delete + rejectedDrivers arrayUnion) /
  سجل الأحداث audit_logs (rules: read=isAdmin فقط) / المؤشرات (count agg + إيراد delivered 500 doc).
- Pagination عامة: `lib/presentation/widgets/paginated_stream_list.dart` (نمطين: no-orderBy
  limit أو orderBy+limit; لا composite indexes عند عدم الـ orderBy).
- **أصلحنا الـ firebase_options للإدارة** — كانت شايلة المشروع القديم `talabatk-f69de`
  للأندرويد/iOS → أُعيدت بflutterfire configure --platforms=web لمشروع talabatk-v3x.
- **web_app_id للإدارة**، منشور ✅ مُهيأ جديدة `talabatk-v3x-admin` (200 OK).

## 4) ملاحظات المرحلة 3 (Driver) — سجَّلت بالتفصيل

- **Blaze مطلوب لنشر Functions** (`registerDriver` مكتوبة في `functions/index.js`) — المشروع Spark.
  اعتمدنا bridge مؤقت: `drivers/{uid}` يُنشأ ذاتيًا + `isDriverActor()` في rules (doc-existing بدل claims) —
  **يرجع النظام claims-only في المرحلة 6** عند نشر functions.
- الفرد للسائق: `com.example.talabatkd` (كما سجّله flutterfire مع Firebase) — أُزيل `com.talabatak.talabatak_driver`.
- `GRADLE_USER_HOME` = `D:\gradle_home` (قرص C امتلأ 0KB) — setx دائم + للجلسة.
- `android/gradle.properties` للسائق: desugaring + multiDex + kotlin.incremental=false
  (حل "Could not close incremental caches") + workers=1.
- قرص C: 6.4GB فاض فقط — نظّف قبل أي بناء كبير.
- السائق: لا اختبارات بعد (تسجل كفجوة خاتمة شبكي).

## 5) سكربتات الإدارة المحلية (Spark bridge — تعويض غياب Functions)

بسبب Spark (لا functions) أنشأنا إدارة الأدمن محليًا عبر **Service Account** (بصلاحيات
حساب مالك المشروع عبر firebase-tools refresh token):

- `scripts/bootstrap_service_account.js` — ينشئ SA `firebase-admin-sdk@talabatk-v3x.iam.gserviceaccount.com`
  + roles/editor + مفتاح JSON → `scripts/.secrets/service_account.json` (**publish/gitignore ممنوع**).
- `scripts/set_role_claim.js <email> <claim> [value]` — يحدد custom claims (admin / merchantDocId / ...)
  عبر Admin SDK (identitytoolkit). اشتُغلت فقط بعد تفعيل Authentication من الكونسول يدويًا
  (كانت ترجع CONFIGURATION_NOT_FOUND قبل تفعيلها — عللة مشبوهة قُررت تجريبيًا).
- حساب الأدمن الأول: لا تُحفظ بيانات الدخول أو المعرّفات الشخصية في التوثيق؛ تُدار التهيئة عبر مخزن أسرار محلي آمن.
- `scripts/diag_it_config.js` — أدوات تشخيص identitytoolkit (غير ضرورية حاليًا).
- `scripts/package.json` + `node_modules` للـ firebase-admin v13 (نص فارغ main — أضف scripts هنا).

## 6) التناقضات المسجَّلة بين الوثائق القديمة (للمرجعية)

- أرقام الاختبارات المتناقضة: 133 (STABILIZATION) / 168 (CART_V2) / 169 (README)
- ثلاث خوارزميات Dispatch متضاربة (docs\ وv2_architecture\ والكود)
- قاعدة "مطعم واحد للسلة" (تقارير قديمة) مقابل multi-merchant (الكود الفعلي)
- ادعاء "Reverse Geocoding منفذ" (PORTFOLIO) مقابل حقيقيته: إحداثيات خام

## 6) خطة الإكمال المعتمدة

- المرحلة 0 ✅ — git commit + GitHub + تنظيف worktree + هذه الوثيقة
- المرحلة 1 ✅ — مشروع **talabatk-v3x** + flutterfire ×4 + rules/indexes منشورة
- المرحلة 2 ✅ — تثبيت العميل: analyze نظيف، **169/169 اختبار**، COD-only (entity+UI+sub_orders)،
  seed Node (`scripts/seed_firestore.js`، 490 وثيقة: 10 فئات + 30 مطعم + 450 عنصر قائمة)،
  إصلاح فشل native-assets (مسار SDK بمسافة → dependency_overrides path_provider)،
  **APK release 30.5MB** + **Web منشور: https://talabatk-v3x.web.app** (hosting target `app`)
- المرحلة 3 ✅ — تثبيت السائق (تفاصيل قسم 3س أدناه)
- المرحلة 4 ✅ — Merchant كامل (كاطالوج `restaurants/{id}/menu_items` + صور Storage + إدارة sub_orders
  دون كتابة على parent orders + `merchantOwned()` bridge في rules) — APK 18.8MB + Web
  https://talabatk-v3x-merchant.web.app (hosting target `merchant`)
- المرحلة 5 ✅ — Admin Web كامل: تسجيل دخول + بوابة claim `admin` + 6 تبويبات (التجار/السائقين/
  العملاء/الطلبات/سجل الأحداث/المؤشرات) مع Pagination — **منشور: https://talabatk-v3x-admin.web.app**
  (hostings: app→talabatk-v3x، merchant→talabatk-v3x-merchant (إحالة للموحد)،
  driver→talabatk-v3x-driver (إحالة للموحد — القديم driver-talabatk كان خارج المشروع 403)،
  admin→talabatk-v3x-admin، report→talabatk-v3x-report).
- **المرحلة U — التطبيق الموحد:** تطبيق واحد لكل الأدوار مبني على أساس تطبيق العميل.
  مجلدات التطبيقات القديمة محفوظة، لكنها ليست أهداف بناء/نشر نشطة. التفاصيل في `docs/PHASE_LOG.md` §8:
  - U1 ✅ أساس: RoleResolver + RouteGuard بالأدوار + UnifiedAuthScreen + شعار نصي
    TalabatkLogo + lightTheme/ThemeController + SharedSettingsScreen — 169/169.
  - U2 ✅ نقل وحدات السائق (طابور+استلام atomic+GPS↦`drivers/{uid}`+تسليم متدرج+سجل/محفظة)،
    التاجر (merchants ownerUid + مفتاح isOpen متزامن + كتالوج مشترك schema)، الإدارة (Rail+6 تبويبات).
  - U3 ✅ تتبع حي: العميل يقرأ `sub_orders`→`drivers/{id}` بعلامة flutter_map + خط زمني عربي؛
    إصلاح مفاتيح الاستلام لمطابقة القواعد (commit `0096f95`).
  - U4 ✅ حسابات تجريبية: `customer@ / driver@ / merchant@talabatk.app` (كلمة `Test@1234`)
    مع docs مرتبطة (users/drivers/merchants/restaurants+3 أصناف) — idempotent script.
  - U5 ✅ QA: analyze نظيف + 169/169؛ **APK موحد 68MB**؛ **Web موحد منشور:
    https://talabatk-v3x.web.app** (يخدم كل الأدوار). commitsU: `43251c9→2230370→0096f95→b21a21b`.
- **المرحلة U6 ✅ (18 أكتوبر 2026) — إكمال + محاكاة + تقرير منشور:**
  - **إصلاح جوهري:** كتالوج التاجر كان يكتب `restaurants/{id}/menu_items` بينما
    العميل يقرأ `merchants/{id}/products` (وراء فقر Code comment قديم) — تم التوحيد.
  - **محاكاة:** فئة `cat_supermarket` 🛒 + 18 مطعماً + 4 سوبر ماركت (366 عنصراً)
    في `merchants` + مرايا `restaurants` — `scripts/seed_stores.js` (idempotent)؛
    تحقق `scripts/verify_seed.js` **14/14 ✅**.
  - **حسابات (7 + أدمن):** عميلان بعناوين افتراضية، سائقان، ثلاثة تجار بكشري/بيتزا/
    سوبر ماركت مرتبطين `ownerUid` — كلمة `Test@1234` للجميع.
  - **فهارس:** `merchants: isApproved+isOpen→rating↓` نُشر — «الأكثر رواجاً» يعمل
    (top rating 4.9).
  - **hosting:** موقع `talabatk-v3x-report` (**التقرير المفصل المنشور**) + موقع
    `talabatk-v3x-driver` (القديم كان 403 خارج المشروع) + إحالات سائق/تاجر → الموحد.
  - APK split-per-abi: 28.8/30.9/32.4MB. التحليل نظيف + 169/169.
  - **U6.1 ✅ — سد فجوة القياسات:** استخراج منطق خالص من شاشتي السائق/التاجر
    (`driver_order_logic.dart` + `merchant_hub_logic.dart`: فلتر العروض، تقييم
    البلدي/الرفض، مؤشرات اللوحة، سلالم الحالات، تسميات عربية) + **29 اختبار
    جديداً** في `test/unit/role/` → **198/198 كلياً** + analyze نظيف؛ الشاشتان
    أعيد ربطهما بالمنطق دون تغيير سلوك.
- المرحلة 6 — Functions حقيقية (FCM + Dispatch خلفي بـ Haversine + مهلة 45 ثانية)
- المرحلة 7 — e2e كامل + توثيق نهائي
- ⚠️ ملاحظات مسجلة: web_app_id مشترك بين customer/merchant/admin (مقبول MVP)؛
  مراحل Driver/Merchant/Admin تحتاج sites منفصلة (hosting:driver/merchant/admin) قبل انتشارها؛
  GitHub push مؤجل (gh غير مُصادق)؛ التطبيقات المنفصلة القديمة الآن مرجع أرشيفي —
  **العمل والبناء يبدأان من التطبيق الموحد فقط**؛ APK الموحد 68MB لأنه بلا split-per-abi.

## 7) قواعد التوثيق من الآن فصاعداً

1. ملف توثيقي واحد لكل ميزة — لا إصدارات مضاعفة
2. رقم إنجاز يُذكر فقط بعد تشغيل مثبت (test/build/analyze output)
3. أي ادعاء "جاهز للإنتاج" يجب أن يرافقه قائمة بنود إثبات موقعة
