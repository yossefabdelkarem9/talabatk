/**
 * Shared store data for seeding talabatk-v3x.
 *
 * MENU_TEMPLATES is extracted at runtime from seed_firestore.js so both
 * scripts stay in sync; supermarket data is added here (U6).
 *
 * Usage: const { MENU_TEMPLATES, CATEGORIES, BRANDS, BRAND_TO_CAT } =
 *          require('./store_templates');
 */
"use strict";

const fs = require("fs");
const path = require("path");

// ── Extract MENU_TEMPLATES literal from the legacy seed script ──────────
const _src = fs.readFileSync(path.join(__dirname, "seed_firestore.js"), "utf8");
const _m = _src.match(/const MENU_TEMPLATES = (\{[\s\S]*?\n\});/);
if (!_m) throw new Error("MENU_TEMPLATES block not found in seed_firestore.js");
const MENU_TEMPLATES = eval("(" + _m[1] + ")");

// ── Supermarket grocery template (U6) ──────────────────────────────────
MENU_TEMPLATES.cat_supermarket = [
  ["لبن جهينة ١ لتر", "لبن كامل الدسم", 42],
  ["عيش فينو (٥ قرون)", "خبز فينو طازة يومياً", 12],
  ["بيض أبيض (٣٠ حبة)", "طبق بيض بلدي", 130],
  ["زيت عافية ٨٠٠ مل", "زيت دوار الشمس", 68],
  ["سكر الوفاء ١ كجم", "سكر أبيض مكرر", 32],
  ["أرز مصري ١ كجم", "أرز حبة قصيرة", 36],
  ["مكرونة الملكية ٤٠٠ جم", "مكرونة أذناب", 14],
  ["شاي العروسة ٢٥٠ جم", "شاي أسود فاخر", 55],
  ["نسكافيه ريد ماك ٢٠٠ جم", "قهوة سريعة الذوبان", 90],
  ["مياه بركة ١.٥ لتر", "مياه معدنية طبيعية", 10],
  ["عصير جهينة برتقال ١ لتر", "عصير طبيعي ١٠٠٪", 38],
  ["جبنة بيضاء دومتي ٥٠٠ جم", "جبنة بيضاء برتقالية", 60],
  ["طحينة العروبة ٤٥٠ جم", "طحينة بلدية", 48],
  ["عسل نحل زهرة ٥٠٠ جم", "عسل طبيعي معتق", 150],
  ["تمر سواريه ٥٠٠ جم", "تمر سعودي فاخر", 85],
  ["مكسرات مشكلة ٢٠٠ جم", "فول سوداني وكاجو ولوز", 110],
  ["زبدة جنا ١٠٠ جم", "زبدة نباتية", 45],
  ["لبن رايب جهينة ٥٠٠ جم", "زبادي شرب", 25],
  ["شيبسي عائلي كبير", "شيبسي نكهة البطاطس", 16],
  ["ملوخية مجمدة ٤٠٠ جم", "ملوخية بلدي معصرة", 22],
  ["عجينة جلاش جاهزة ٥٠٠ جم", "عجينة جلاش جاهزة للمقاطع", 40],
  ["درة إيجيبت ١ كجم", "درة حبة طويلة", 20],
  ["معجون طماطم الحمادي ٨٠٠ جم", "معجون طماطم مركز", 24],
  ["غسيل برايل ١٠٠٠ مل", "منظفات برايل", 65],
];

// ── Categories (10 legacy + supermarket) ───────────────────────────────
const CATEGORIES = [
  { id: "cat_pizza", name: "بيتزا", icon: "🍕", sortOrder: 1, isActive: true },
  { id: "cat_burger", name: "برغر", icon: "🍔", sortOrder: 2, isActive: true },
  { id: "cat_koshary", name: "كشري", icon: "🍲", sortOrder: 3, isActive: true },
  { id: "cat_grill", name: "مشويات", icon: "🍖", sortOrder: 4, isActive: true },
  { id: "cat_sweets", name: "حلويات", icon: "🍰", sortOrder: 5, isActive: true },
  { id: "cat_drinks", name: "مشروبات", icon: "🥤", sortOrder: 6, isActive: true },
  { id: "cat_shawarma", name: "شاورما", icon: "🌯", sortOrder: 7, isActive: true },
  { id: "cat_seafood", name: "مأكولات بحرية", icon: "🦐", sortOrder: 8, isActive: true },
  { id: "cat_breakfast", name: "فطار", icon: "🥐", sortOrder: 9, isActive: true },
  { id: "cat_coffee", name: "قهوة", icon: "☕", sortOrder: 10, isActive: true },
  { id: "cat_supermarket", name: "سوبر ماركت", icon: "🛒", sortOrder: 11, isActive: true },
];

// ── Restaurant brand rows: [name, description, baseRating, category] ───
const RESTAURANTS = [
  ["بيتزا لينا", "أفضل بيتزا إيطالية", 4.5, "cat_pizza"],
  ["برجرجي", "برغر على الفحم حار", 4.8, "cat_burger"],
  ["كشري أبو طارق", "الكشري الأصلي الشهير", 4.9, "cat_koshary"],
  ["شاورمة الشام", "شاورما دمشقية اللذيذة", 4.7, "cat_shawarma"],
  ["سمك فايلت", "مأكولات بحرية طازة يومياً", 4.6, "cat_seafood"],
  ["حلويات السكر", "حلويات شرقية وغربية", 4.7, "cat_sweets"],
  ["مشويات مصر", "مشويات بجودة عالية", 4.4, "cat_grill"],
  ["كافيه الرؤية", "قهوة متخصصة وكيك", 4.8, "cat_coffee"],
  ["فطارك", "فطور صحي لذيذ", 4.5, "cat_breakfast"],
  ["مشروبات بدون سعرات", "عصائر طازة يومياً", 4.6, "cat_drinks"],
  ["بيتزا رجل الأعمال", "بيتزا فاخرة بطبقات", 4.3, "cat_pizza"],
  ["دبل برجر بلاز", "برجر ضخم ومضاف", 4.5, "cat_burger"],
  ["كشري التحرير", "كشري بقالق إضافي", 4.6, "cat_koshary"],
  ["مرنق السفيرة", "شاورما خليجية خاصة", 4.4, "cat_shawarma"],
  ["جريل رويال", "كباب وكفتة ملكية", 4.7, "cat_grill"],
  ["كوفي نتفرع", "قهوة وهدايا ونكتشا", 4.5, "cat_coffee"],
  ["نجم الحلويات", "بسكوت وتورتات", 4.4, "cat_sweets"],
  ["عصائر الناصر", "عصائر موسمية", 4.4, "cat_drinks"],
];

// ── Supermarket rows: [name, description, baseRating, address area] ────
const SUPERMARKETS = [
  ["سوبر ماركت الخير", "بقالة كل يوم - خصومات يومية", 4.5, "الدقي"],
  ["ماركت الفتح", "كل احتياجات بيتك تحت سقف واحد", 4.6, "المهندسين"],
  ["هايبر المدينة", "هايبرماركت كامل بالأسعار الجملة", 4.4, "مدينة نصر"],
  ["ميني ماركت التوحيد", "قريب منك - توصيل خلال ١٥ دقيقة", 4.3, "وسط البلد"],
];

const AREAS = ["وسط البلد", "الزمالك", "المهندسين", "الدقي", "مدينة نصر", "الشيخ زايد"];

module.exports = { MENU_TEMPLATES, CATEGORIES, RESTAURANTS, SUPERMARKETS, AREAS };
