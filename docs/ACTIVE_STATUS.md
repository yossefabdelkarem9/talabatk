# TALABATK — الحالة الفعلية الموحدة (المصدر الوحيد للحقيقة)

> **هذه الوثيقة هي المرجع الوحيد المعتمد لمعرفة ما هو منفذ فعلاً وما ليس منفذاً.**
> كل مستندات التوثيق الأخرى (README القديم، التقارير، المصفوفات) تمثل لحظات زمنية
> متضاربة ولا تُعتبر حكماً. آخر تحديث: أكتوبر 2026.

---

## 1) القرارات المؤسسية المعتمدة (نهائية)

| البند | القرار |
|---|---|
| النسخة المستكملة | **V3 — talabatk (المونوريبو)** |
| الاستراتيجية | Git + GitHub محفوظ، بناء Customer ثم Driver ثم Merchant ثم Admin |
| الدفع | **COD فقط** في المرحلة الأولى (بنية domain جاهزة لبوابات لاحقاً) |
| Firebase | **مشروع جديد نظيف** بدل talabatk-f69de |
| V1 القديم (`delevary_application_1`) | أرشيف مرجعي فقط — لا يبنى عليه |
| `delel 2\delevary_application_1` | مطابق بايت-ببايت لـ V1 — قابل للحذف |
| worktree الميتة | أزيلت (`git worktree prune`) — كانت لقطة قديمة pre-marketplace |

## 2) الواقع الملموس لكل تطبيق (قِبَل مشاريع جديدة)

| التطبيق | ملفات dart | الحالة الفعلية |
|---|---|---|
| Customer | 156 (+28 اختبار) | **الأصل الصلب**: Clean Architecture، سلة multi-merchant، orders/sub_orders، COD، عربي RTL، Crashlytics/Analytics |
| Driver | 10 | هيكل أولي: login + شاشة رئيسية + سجل — لا تحديث موقع فعلي |
| Merchant | 17 | هيكل أولي: login + منتجات + تبويبات — رفع الصور ووظائف الطلبات ناقصة |
| Admin | 3 | main.dart + metrics_tab فقط — Web فقط (بلا android/ios عمداً) |

## 3) Backend (functions/index.js + rules)

- ✅ `runDispatchEngine` أولي (score بسيط: rating/dist/workload) — **لا Haversine ولا مهلة**
- ✅ `stuckOrderRecovery` كل 15 دقيقة + `audit_logs`
- ✅ `setRole` (custom claims)
- ❌ **لا FCM حقيقي** — لا إرسال نتائج فعلي رغم ادعاءات التوثيق
- ❌ لا Dual-Write، لا Geohash
- ✅ ثغرتا `firestore.rules` أُغلقتا (مسار claim ذري للسائق + العميل onCancel فقط) — منشورة
- ✅ `storage.rules`: مسار `merchant_products/{merchantId}` (قراءة عامة/كتابة merchant claim أو admin)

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

## 5) التناقضات المسجَّلة بين الوثائق القديمة (للمرجعية)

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
- المرحلة 4 — بناء Merchant (منتجات + صور Storage + إدارة sub_orders)
- المرحلة 5 — Admin Web (6 تبويبات + pagination)
- المرحلة 6 — Functions حقيقية (FCM + Dispatch خلفي بـ Haversine + مهلة 45 ثانية)
- المرحلة 7 — e2e كامل + توثيق نهائي
- ⚠️ ملاحظات مسجلة: web_app_id مشترك بين customer/merchant/admin (مقبول MVP)؛
  مراحل Driver/Merchant/Admin تحتاج sites منفصلة (hosting:driver/merchant/admin) قبل انتشارها؛
  GitHub push مؤجل (gh غير مُصادق).

## 7) قواعد التوثيق من الآن فصاعداً

1. ملف توثيقي واحد لكل ميزة — لا إصدارات مضاعفة
2. رقم إنجاز يُذكر فقط بعد تشغيل مثبت (test/build/analyze output)
3. أي ادعاء "جاهز للإنتاج" يجب أن يرافقه قائمة بنود إثبات موقعة
