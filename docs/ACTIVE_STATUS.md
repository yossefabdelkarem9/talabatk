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
- ⚠️ ثغرتان في `firestore.rules`: (1) تعديل sub_order readyForPickup من أي مستخدم مسجّل (2) العميل يعدل status طلبه

## 4) التناقضات المسجَّلة بين الوثائق القديمة (للمرجعية)

- أرقام الاختبارات المتناقضة: 133 (STABILIZATION) / 168 (CART_V2) / 169 (README)
- ثلاث خوارزميات Dispatch متضاربة (docs\ وv2_architecture\ والكود)
- قاعدة "مطعم واحد للسلة" (تقارير قديمة) مقابل multi-merchant (الكود الفعلي)
- ادعاء "Reverse Geocoding منفذ" (PORTFOLIO) مقابل حقيقيته: إحداثيات خام

## 5) خطة الإكمال المعتمدة

- المرحلة 0 ✅ — git commit + GitHub + تنظيف worktree + هذه الوثيقة
- المرحلة 1 — مشروع Firebase جديد + flutterfire + إصلاح rules + deploy
- المرحلة 2 — تثبيت وتجويد تطبيق العميل (COD، seed، دورة كاملة، APK+Web)
- المرحلة 3 — بناء Driver (موقع، دورة sub_order، بطاقة ذكية url_launcher)
- المرحلة 4 — بناء Merchant (منتجات + صور Storage + إدارة sub_orders)
- المرحلة 5 — Admin Web (6 تبويبات + pagination)
- المرحلة 6 — Functions حقيقية (FCM + Dispatch خلفي بـ Haversine + مهلة 45 ثانية)
- المرحلة 7 — e2e كامل + توثيق نهائي

## 6) قواعد التوثيق من الآن فصاعداً

1. ملف توثيقي واحد لكل ميزة — لا إصدارات مضاعفة
2. رقم إنجاز يُذكر فقط بعد تشغيل مثبت (test/build/analyze output)
3. أي ادعاء "جاهز للإنتاج" يجب أن يرافقه قائمة بنود إثبات موقعة
