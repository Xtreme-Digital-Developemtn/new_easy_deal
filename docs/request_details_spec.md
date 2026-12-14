# مواصفات صفحة "تفاصيل الطلب" (للتنفيذ من الصفر)

الملف ده بيشرح الصفحة خطوة بخطوة، بحيث أي حد ياخده يقدر يبنيها بنفس السلوك اللي في التطبيق دلوقتي.
الترتيب: البيانات اللي داخلة ← الـ APIs ← القواعد العامة ← كل جزء في الشاشة من فوق لتحت.

---

## 1. الصفحة بتستقبل إيه

| الباراميتر | النوع | إجباري | جاي منين |
|---|---|---|---|
| `requestId` | int | نعم | الكارت اللي اتضغط عليه |
| `assignedBrokerSenderId` | int | لا | جدول الطلبات (شوف تحت) |

**إزاي تحسب `assignedBrokerSenderId` قبل ما تفتح الصفحة:**
- **الطلبات المستلمة:** دوّر في `request.assignedBrokers` على العنصر اللي `brokerId` بتاعه = `brokerId` المستخدم الحالي، وابعت الـ `senderId` بتاعه.
- **الطلبات المسندة:** دوّر على العنصر اللي `senderId` بتاعه = `userId` المستخدم الحالي، وابعت الـ `senderId` بتاعه.
- **الطلبات المرسلة / الإشعارات / أي مكان تاني:** ابعت `null`.

**من الكاش (بيانات المستخدم المسجل):** `userId` و `brokerId`.

---

## 2. الـ APIs

### 2.1 تفاصيل الطلب
`GET requests/{requestId}`

بيرجع `{ status, message, data }`. أهم حقول `data`:

| الحقل | النوع | ملاحظة |
|---|---|---|
| `id` | int | |
| `type` | string | `sell` / `buy` / `rent_out` / `rent_in` ... |
| `specializationScope` | string | |
| `unit` | string | نوع الوحدة |
| `subUnitType`, `compoundType` | string | لو مش موجودين في `data` اقراهم من `attributes` |
| `status` | string | `new` / `in_processing` / `finished` ... |
| `numberOfReplies` | int | |
| `createdAt` | string | |
| `detailedAddress` | string | حساس |
| `user` | `{ id, name, phone, role, image }` | صاحب الطلب. `role` = `client` أو `broker` |
| `locations` | `[{ city: {id, nameAr, nameEn}, areas: [ {…, sub_areas: [...]} ] }]` | |
| `attributes` | object | كل حقول الطلب الديناميكية (شوف بند 6) |
| `mainImage` | string أو object | لو مش موجود اقراه من `attributes.mainImage` |
| `gallery` | list | |
| `unitInMasterPlanImage` | string أو object | لو مش موجود من `attributes` |
| `assignedBrokers` | `[{ brokerId, senderId, name, phone, role }]` | `name/phone/role` = بيانات **المرسل** |

**مهم:** الأرقام ممكن ترجع نص (`"12"`)، فلازم تحوّلها لـ int بأمان. ولو حصل خطأ في الـ parsing والريسبونس 200، اعرض رسالة "تعذر قراءة بيانات الطلب".

### 2.2 تحديث الحالة
`POST requests/update-status/{requestId}`
```json
{ "status": "new | in_processing | finished", "userId": "<user.id بتاع صاحب الطلب>", "unitId": "<id الطلب>" }
```
بعد النجاح: حدّث `status` في الموديل محلياً من `response.data.status` (ولو مش موجود استخدم القيمة اللي اتبعتت).

### 2.3 حفظ في العقارات المباشرة
`POST requests/make-unit/{requestId}/{brokerId}` (من غير body)
- `brokerId` من الكاش. لو مش موجود ماتبعتش الطلب، واعرض خطأ "بيانات الوسيط غير موجودة".
- بعد النجاح: اعمل reload لـ `GET requests/{id}`.

### 2.4 الردود المرسلة (تاب 1)
`GET unit/list-sent-unit-requests?limit=10&offset=0&sort=desc&sortBy=id&requestId=..&senderId=..&brokerId=..`
- `senderId` = `userId` من الكاش، و `brokerId` = `brokerId` من الكاش. أي واحد فيهم `null` أو `0` ماتبعتوش.
- الرد: `{ data: [...], count | totalCount }`.

### 2.5 الردود (تاب 2)
`GET request/replies?limit=10&offset=0&sort=desc&sortBy=id&requestId=..&brokerId=..&senderId=..`
- نفس قواعد الـ query.
- الرد: `{ data: [ { brokerName, units: [...] } ], count }`. كل رد جواه **أكتر من وحدة**.

### 2.6 التوصيات (تاب 3)
`GET requests/recommend/units/{requestId}/{brokerId}?limit=10&offset=0&sort=desc&sortBy=id`
- `brokerId` من الكاش، ولو مش موجود بيتبعت `1`.
- **ماتنادهاش خالص لو `type == sell`.**

---

## 3. دورة حياة الصفحة

1. الصفحة تفتح ← Loading في الشاشة كلها ← نادي 2.1.
2. **فشل:** شاشة خطأ فيها رسالة السيرفر الحقيقية + زرار "إعادة المحاولة" (بينادي 2.1 تاني).
3. **نجاح:** اعرض الصفحة، وفي نفس الوقت (من غير ما المستخدم يضغط حاجة) حمّل:
   - 2.4 و 2.5 دايماً.
   - 2.6 لو الطلب مش `sell`.
   - لو الطلب `sell` والتاب المختار كان التوصيات، ارجع لتاب "نظرة عامة".
4. **الرجوع (زرار الـ AppBar أو زرار الموبايل أو السوايب):** الصفحة ترجّع `true` لو حصل تحديث حالة أو حفظ في العقارات المباشرة بنجاح، وغير كده `false`. الشاشة اللي قبلها تعمل refresh للّيستة لو استلمت `true`.
5. امنع تكرار الطلب: لو فيه تحميل تفاصيل أو تحديث حالة أو حفظ وحدة شغال، تجاهل أي ضغطة جديدة.

---

## 4. قواعد عامة لعرض أي قيمة

### 4.1 القيمة "فاضية" امتى؟
القيمة تتحسب فاضية والصف **يختفي بالكامل** (العنوان والقيمة والفاصل) لو كانت:
`null`، `""`، مسافات بس، `"-"`، `"--"`، `"null"`، `"NULL"`، `"nan"`، `"undefined"`، `0`، `"0"`، `"0.0"`، أو `bool`.

**استثناءات الصفر (بيتعرض عادي):** `numberOfReplies`، والدور `floor` (الصفر = الدور الأرضي).

### 4.2 تنسيق القيم
| النوع | الشكل |
|---|---|
| رقم | من غير كسور لو صحيح (`120.0` ← `120`). **في اللغة العربية** الأرقام تتحول لأرقام عربية (`١٢٠`) حسب لغة التطبيق، مش لغة الموبايل |
| مساحة | `القيمة + م²` |
| سعر | الرقم بفواصل الآلاف + `جنيه` |
| تاريخ | تاريخ مقروء بلغة التطبيق |
| قيمة Enum | تتترجم من قاموس الخيارات (`ApOptions`). لو الترجمة رجعت فاضية الصف يختفي |
| قائمة | العناصر الفاضية تتشال، والباقي يتترجم ويتعرض |

### 4.3 البحث عن قيمة في `attributes`
لكل مفتاح، دوّر بالترتيب: `key` ← نفس المفتاح بصيغة `snake_case` ← جوه `attributes.additionalDetails`. أول قيمة مش `null` هي اللي تتعرض.

### 4.4 حقول نعم/لا (`...Suggestions`)
- أي مفتاح في `attributes` اسمه بينتهي بـ `Suggestions`.
- **يظهر لو المفتاح موجود** حتى لو قيمته `false` أو `0` أو `null`.
- بادج أخضر **"نعم"** لو القيمة `true` أو `1` أو `"1"` أو `"true"`، وبادج أحمر **"لا"** في أي حالة تانية.

### 4.5 القسم
أي قسم كل صفوفه اختفت، يختفي هو وعنوانه. المسافة بين الأقسام 24.

---

## 5. الصلاحيات

### 5.1 البيانات الحساسة: `canViewSensitiveAttributes`
**الحقول الخمسة:** `ownerName`، `ownerPhone`، `buildingNumber`، `unitNumber`، `detailedAddress`.

الشرط بالترتيب:
1. مفيش `user` في الطلب، أو مفيش `userId` في الكاش ← **مخفية**.
2. `userId == request.user.id` ← **ظاهرة**.
3. `request.user.role == client` **و** `assignedBrokerSenderId == request.user.id` ← **ظاهرة**.
4. غير كده ← **مخفية**.

| مين فاتح | البيانات الحساسة |
|---|---|
| صاحب الطلب (عميل أو وسيط) | تظهر |
| وسيط العميل بعتله الطلب مباشرة | تظهر |
| وسيط وصله الطلب من وسيط تاني | مخفية |
| وسيط فتح من إشعار أو لينك | مخفية |
| أدمن | مخفية (إلا لو هو صاحب الطلب) |

> الـ API بيرجّع البيانات دي دايماً، والإخفاء كله في التطبيق.

### 5.2 "المرسل": `sender`
ده الشخص اللي اسمه وتليفونه بيظهروا في كروت المعلومات (بند 8). بيتحدد بالترتيب:
1. لو `assignedBrokerSenderId` موجود ← عنصر `assignedBrokers` اللي `senderId` بتاعه = القيمة دي.
2. لو `userId == request.user.id` ← `request.user` نفسه.
3. غير كده ← عنصر `assignedBrokers` اللي `brokerId` بتاعه = `brokerId` من الكاش.
4. مفيش تطابق ← `null`.

---

## 6. تصميم الشاشة من فوق لتحت

```
AppBar  (عنوان "تفاصيل الطلب"، خلفية كحلي)
└─ Scroll
   ├─ 7. الهيدر الكحلي
   ├─ 8. أزرار الأكشن
   ├─ 9. كروت المعلومات
   ├─ 10. التابات
   └─ 11. محتوى التاب المختار
```
كل حاجة تحت الهيدر ليها padding جانبي 16، وبين الأجزاء مسافة 16.

---

## 7. الهيدر

خلفية كحلي (`primaryDark`)، والعناصر دي بالترتيب. **أي عنصر قيمته فاضية يختفي.**

1. **العنوان:** `type` مترجم (مثلاً "بيع").
2. **صف الحالة:**
   - بادج أبيض فيه نقطة ملونة + نص الحالة المترجم. الألوان:
     `new` كحلي، `in_processing` برتقالي، `finished` و`completed` أخضر، `rejected` و`cancelled` أحمر، أي حاجة تانية رمادي.
   - جنبه: "رقم الطلب: {id}" (لو الـ API ما رجعش `id` استخدم `requestId`).
3. **تاجات الصف الأول:** `specializationScope` مترجم، و`unit` مترجم.
4. **تاجات الصف التاني:** اسم مدينة **أول** عنصر في `locations` (عربي أو إنجليزي حسب اللغة، ولو واحد فيهم فاضي خد التاني).

الهيدر لازم يتحدّث فوراً بعد تحديث الحالة أو الحفظ في العقارات المباشرة.

---

## 8. أزرار الأكشن (Chips)

بالترتيب، في `Wrap`:

| الزرار | لما يتضغط | يظهر امتى |
|---|---|---|
| **جديد** | 2.2 بـ `status = new` | دايماً |
| **ارسال لوسطاء** | يفتح شاشة "إسناد لوسيط" ويبعتلها `requestId` | `type != sell` |
| **مكتمل** ✓ | 2.2 بـ `status = finished` | دايماً |
| **بدء المعالجة** ▶ | 2.2 بـ `status = in_processing` | دايماً |
| **حفظ في العقارات المباشرة** | 2.3. أثناء التحميل يظهر Spinner جوه الزرار ويتقفل | `type` هو `sell` أو `rent_out` **و** `user.role == client` |
| **واتساب** | يفتح واتساب على `request.user.phone` | لو فيه رقم |

النتيجة:
- **نجاح:** Toast أخضر برسالة السيرفر (ولو مفيش رسالة: "تم تحديث الحالة" أو "تم الحفظ في العقارات المباشرة").
- **فشل:** Toast أحمر برسالة الخطأ.

---

## 9. كروت المعلومات

Grid بعمودين (ولو العرض 560 أو أكتر يبقى 4 أعمدة). كل كارت فيه أيقونة جوه دايرة، والقيمة بخط كبير، والعنوان تحتها بالرمادي.

| الكارت | القيمة | العنوان | ملاحظة |
|---|---|---|---|
| 👤 الاسم | `sender.name`، ولو فاضي **"غير متوفر"** | "اسم العميل" لو `sender.role == client`، "اسم الوسيط" لو `broker`، غير كده "الاسم" | |
| 📅 التاريخ | `createdAt` | "تاريخ الطلب" | يختفي لو فاضي |
| 📞 التليفون | `sender.phone`، ولو فاضي **"غير متوفر"** | "رقم الهاتف" | الضغط عليه بيفتح الاتصال (لو فيه رقم) |
| 👍 الردود | `numberOfReplies` (الصفر بيظهر) | "الردود" | |

---

## 10. التابات

Chips أفقية، قابلة للسكرول. التاب المختار خلفيته كحلي ونصه أبيض.

| index | التاب | يظهر |
|---|---|---|
| 0 | نظرة عامة | دايماً (الافتراضي) |
| 1 | الردود المرسلة | دايماً |
| 2 | الردود | دايماً |
| 3 | توصيات الوحدات | **مش ظاهر في `sell`** |

---

## 11. محتوى التابات

### 11.1 تاب "نظرة عامة"

الأقسام بالترتيب. كل قسم فيه عنوان وكارت جواه صفوف (عنوان : قيمة)، وكل القواعد في بند 4 بتنطبق عليه.

#### ① المعلومات الأساسية (**ظاهر دايماً**)
`type`، `specializationScope`، `unit`، `subUnitType`، `compoundType`. كلهم مترجمين.

#### ② تفاصيل الموقع (يظهر لو `locations` مش فاضية)
- **المدينة:** أسماء المدن من **كل** عناصر `locations` من غير تكرار، والفاصل `، `.
- **المنطقة:** أسماء `areas` من كل الـ locations.
- **المنطقة الفرعية:** أسماء `areas[].sub_areas`.

#### ③ معلومات العنوان
بالترتيب:
- `compoundName`
- `detailedAddress` 🔒 (من `data` ولو فاضي من `attributes`)
- `addressLink`: صف فيه زرار **"عرض على الخريطة"** يفتح اللينك بره التطبيق (لو اللينك من غير `https://` ضيفها). لو ما اتفتحش اعرض SnackBar "تعذر فتح الموقع".
- `locationSuggestions` (نعم/لا)
- `villageName`
- `areaSuggestions` (نعم/لا)

#### ④ تفاصيل العقار
بالترتيب. 🔒 = يظهر بس لو `canViewSensitiveAttributes`. [ن/ل] = حقل نعم/لا.

| المفتاح | النوع |
|---|---|
| `mallName` | نص |
| `ownerName` 🔒 | نص |
| `ownerPhone` 🔒 | تليفون |
| `buildingNumber` 🔒 | نص ("رقم العقار") |
| `unitNumber` 🔒 | نص |
| `floor` | Enum (الصفر صالح) |
| `floorNumber`، `numberOfFloors` | رقم |
| `unitArea`، `unitAreaMin`، `unitAreaMax` | مساحة |
| `groundArea`، `groundAreaMin`، `groundAreaMax` | مساحة |
| `landArea`، `landAreaMin`، `landAreaMax` | مساحة |
| `buildingArea`، `buildingAreaMin`، `buildingAreaMax` | مساحة |
| `buildingAreaSuggestions` | [ن/ل] |
| `rooms` | رقم |
| `bathRooms` (ولو مش موجود `bathrooms`) | رقم |
| `gardenArea`، `terraceArea` | مساحة |
| `unitFacing`، `unitView`، `unitLayoutStatus`، `buildingLayoutStatus`، `groundStatus`، `groundLayoutStatus`، `unitDesign`، `unitDescription`، `requiredInsurance` | Enum |
| `requiredInsuranceValue` | سعر |
| `rentRecurrence` | Enum |
| `rentDateMin`، `rentDateMax` | تاريخ |
| `averageUnitPriceMin` (ولو مش موجود `unitPrice`)، `averageUnitPriceMax` | سعر |
| `unitPriceDaily` ثم `unitPriceDailySuggestions` | سعر، [ن/ل] |
| `unitPriceMonthly` ثم `unitPriceMonthlySuggestions` | سعر، [ن/ل] |
| `averageUnitPriceMonthlyMin`، `averageUnitPriceMonthlyMax`، `averageUnitPriceMonthlySuggestions` | سعر، سعر، [ن/ل] |
| `averageUnitPriceDailyMin`، `averageUnitPriceDailyMax`، `averageUnitPriceDailySuggestions` | سعر، سعر، [ن/ل] |

القسم يظهر لو صف واحد على الأقل ظاهر (والحساسة ماتتحسبش لو مفيش صلاحية).

#### ⑤ معلومات الحالة
كلها Enum ما عدا `deliveryDate` (تاريخ):
`deliveryStatus`، `deliveryDate`، `finishingStatus`، `fitOutCondition`، `legalStatus`، `furnishingStatus`، `buildingLicense`، `buildingDeadline` ("مدة البناء")، `activity`، `shopActivity`، `financialStatus`، `parkingStatus` ("جراج")، `clubStatus` ("نادي").

#### ⑥ معلومات إضافية
- `projectConstructor` ("المقاول")، `projectManagement` ("إدارة المشروع").
- `otherAccessories`: صف عنوانه "ملحقات أخرى" وتحته تاجات (كل عنصر مترجم).

#### ⑦ المالية والملاحظات
بالترتيب:
1. `paymentMethod` (Enum)
2. `installmentPrice`، `cashPrice` (سعر)
3. `unitPrice` (سعر). **العنوان:** "قيمة الإيجار المطلوب" لو `type == rent_out`، و"سعر الوحدة" في غير كده.
4. `unitPriceSuggestions` [ن/ل]
5. `totalPriceInCash`، `pricePerMeterInCash`، `totalPriceInInstallment`، `pricePerMeterInInstallment`، `dailyRent`، `monthlyRent`، `askingPrice`، `requestedOver` ("الزيادة المطلوبة") (كلهم سعر)
6. `notes`، `caption` ("الوصف") (نص)
7. `otherExpenses`: العناصر مترجمة وبينهم فاصل.

#### ⑧ معرض الوسائط
3 مجموعات، وكل مجموعة فاضية تختفي:
- **الصورة الرئيسية** (`mainImage`)، **صور المعرض** (`gallery`)، **صورة الماستر بلان** (`unitInMasterPlanImage`).
- لو المجموعة فيها أكتر من عنصر، العنوان بيبقى "صور المعرض (3)".
- العرض: صف أفقي، كل عنصر مربع 90×90.

**قراءة كل عنصر وسائط** (الـ API بيرجّعه بأكتر من شكل):
- نص: `"uploads/a.jpg"` أو رابط كامل.
- Object: `{ url | path | src | file | link, type | mediaType | media_type }`.
- Object جواه media: `{ media: { url, type } }`.
- **النوع:** لو `type` فيه كلمة `video` يبقى فيديو. لو مفيش `type` شوف الامتداد: `mp4, mov, webm, mkv, avi, m4v, 3gp` = فيديو.
- **الرابط:** لو مش بيبدأ بـ `http` ركّبه على `imageBaseUrl`.

**الضغط:**
- **صورة:** يفتح معاينة Fullscreen فيها سحب وتكبير، وتبدأ من الصورة اللي اتضغطت.
- **فيديو:** المربع فيه أيقونة ▶، والضغط يفتح الفيديو بره التطبيق.

#### ⑨ مقترحات الوسيط
كل حقول `...Suggestions` الموجودة في `attributes` **ما عدا** اللي اتعرضت قبل كده:
`locationSuggestions`، `areaSuggestions`، `buildingAreaSuggestions`، `unitPriceDailySuggestions`، `unitPriceMonthlySuggestions`، `averageUnitPriceMonthlySuggestions`، `averageUnitPriceDailySuggestions`، `unitPriceSuggestions`.

**عنوان الصف:** من قاموس الترجمة، ولو المفتاح جديد ومش موجود في القاموس حوّل الـ camelCase لكلمات (`rentPriceSuggestions` ← "Rent Price Suggestions") وجرّب تترجمه.

#### ⑩ معلومات الطلب
"رقم الطلب" = `id`، و"تاريخ الإنشاء" = `createdAt` منسق.

---

### 11.2 تابات الجداول (1، 2، 3)

**نفس الشكل في التلاتة:**

1. **أول تحميل:** Loading في النص.
2. **خطأ في أول تحميل:** رسالة الخطأ بالأحمر + زرار "إعادة المحاولة".
3. **سطر ملخص** فوق الجدول (لو الإجمالي أكبر من صفر): "الإجمالي {total} / المعروض {shown}".
4. **جدول** بيتسكرول أفقي، وأعمدته:
   `#` | كود الوحدة | المساحة م² | المدينة | الوسيط | التشطيب | إجراء
5. **لو فاضي:** أيقونة صندوق + رسالة ("لا توجد ردود مرسلة" / "لا توجد ردود" / "لا توجد توصيات").
6. **Pagination:** زرار "تحميل المزيد" تحت الجدول. كل ضغطة تجيب الـ 10 اللي بعدهم (`offset` = عدد اللي اتحمل). أثناء التحميل يظهر Spinner. لو فشل تظهر رسالة صغيرة بالأحمر والقديم يفضل زي ما هو.
   - **فيه المزيد؟** لو الـ API رجّع `count` أكبر من صفر: `offset < count`. غير كده: آخر صفحة رجعت 10 عناصر كاملين.
7. الداتا بتتحمل مرة واحدة. لو المستخدم راح وجه على التاب والليستة مش فاضية، مفيش reload.

**قيم الأعمدة:**

| العمود | المصدر |
|---|---|
| كود الوحدة | `modelCode`، ولو مش موجود `id` |
| المساحة | `unitArea` |
| المدينة | `city.nameAr` أو `city.nameEn` حسب اللغة، ولو مش موجودة `-` |
| الوسيط | `broker.name`، ولو مش موجود `brokerUserFullName` |
| التشطيب | `finishingType` مترجم في بادج ملون |
| إجراء | زرار **"رؤية"** |

**فرق كل تاب:**

| التاب | الـ API | الصفوف | زرار "رؤية" |
|---|---|---|---|
| 1 الردود المرسلة | 2.4 | كل عنصر = صف | متعطل |
| 2 الردود | 2.5 | **كل وحدة جوه كل رد = صف** (والوسيط = `reply.brokerName`). الرد اللي مفيهوش وحدات بيبقى صف بـ `-`. "المعروض" في الملخص = عدد **الوحدات** | متعطل |
| 3 التوصيات | 2.6 | كل عنصر = صف | **شغال** |

### 11.3 شيت "رؤية" (التوصيات بس)
Bottom Sheet فيه تفاصيل الوحدة. كل حقل فاضي يختفي بنفس قواعد بند 4:

1. **أهم التفاصيل:** `unitOperation`، `type`، `unitArea`، `numberOfRooms`، `numberOfBathrooms`، `finishingType`، `deliveryStatus`، `totalPriceInCash`، `pricePerMeterInCash`، `city`.
2. **الموقع:** `area`، `subArea`، `otherSubAreas`، `detailedAddress`، `compoundType`، `compoundName`، `villageName`، `mallName`، `projectName`، `developerName`، `locationInMasterPlan`.
3. **بيانات الوحدة:** `subUnitType`، `buildingNumber`، `unitNumber`، `floor`، `floorNumber`، `numberOfFloors`، `unitAreaMin/Max`، `groundArea`، `buildingArea`، `gardenArea`، `terraceArea`، `view`، `unitFacing`، `unitDesign`، `unitDescription`، `unitLayoutStatus`، `buildingLayoutStatus`، `groundLayoutStatus`.
4. **الحالة والتشطيب:** `status`، `deliveryDate`، `furnishingStatus`، `fitOutCondition`، `legalStatus`، `financialStatus`، `buildingLicense`، `buildingDeadline`، `activity`، `shopActivity`، `parkingStatus`، `clubStatus`.
5. **الأسعار والدفع:** `totalPriceInInstallment`، `pricePerMeterInInstallment`، `unitPrice`، `unitPriceSuggestions`، `askingPrice`، `requestedOver`، `dailyRent`، `monthlyRent`، `paymentSystem`، `paymentMethod`، `rentRecurrence`، `requiredInsurance`، `insuranceValue`، `otherExpenses`، `otherExpensesValue`.
6. **الإدارة والملاحظات:** `managementTeam`، `projectManagement`، `projectConstructor`، `otherAccessories`، `caption`، `notes`.
7. **بيانات التواصل:** اسم الوسيط + تليفونه، وجنب التليفون زرار اتصال وزرار واتساب.

لو مفيش أي حقل ظاهر: "لا توجد تفاصيل إضافية للوحدة".

---

## 12. Checklist للتأكد إن التنفيذ مطابق

- [ ] الصفحة بتحمّل التفاصيل وبعدها التابات أوتوماتيك.
- [ ] طلب `sell`: مفيش تاب توصيات، ولا زرار "ارسال لوسطاء"، ولا نداء لـ API التوصيات.
- [ ] أي قيمة فاضية أو صفر بتخفي الصف (ما عدا الدور وعدد الردود).
- [ ] حقول `Suggestions` بتظهر نعم/لا حتى لو قيمتها `false`.
- [ ] البيانات الحساسة الخمسة بتظهر بس للحالات اللي في بند 5.1.
- [ ] كارت الاسم والتليفون بيعرض "المرسل" (بند 5.2) مش صاحب الطلب دايماً.
- [ ] عنوان `unitPrice` بيتغير في `rent_out`.
- [ ] زرار "حفظ في العقارات المباشرة" بيظهر بس في `sell` أو `rent_out` لما صاحب الطلب يكون `client`.
- [ ] الهيدر بيتحدّث فوراً بعد تغيير الحالة.
- [ ] الرجوع بيرجّع `true` بعد أي تغيير ناجح.
- [ ] الأرقام عربية في الواجهة العربية.

---

## 13. مكان كل حاجة في الكود الحالي (للرجوع)

| الجزء | الملف |
|---|---|
| الصفحة + الأكشنز + الرجوع | `lib/features/request_details/presentation/views/request_details_view.dart` |
| الـ APIs والصلاحيات و`sender` والـ pagination | `.../presentation/view_model/request_details_cubit.dart` |
| الـ endpoints | `.../data/repos/request_repo_imple.dart` |
| الموديل | `.../data/models/request_details_model.dart` |
| قاعدة القيمة الفاضية | `.../data/config/display_value.dart` |
| تنسيق المساحة والسعر والتاريخ + حقول شيت التوصية | `.../data/config/recommended_fields.dart` |
| قراءة الوسائط | `.../data/config/media_item.dart` |
| الهيدر / الأزرار / الكروت / التابات | `.../widgets/request_header.dart`، `request_actions.dart`، `request_info_grid.dart`، `reviews_tabs.dart` |
| أقسام نظرة عامة | `.../widgets/request_overview.dart` + `*_section.dart` |
| الجداول والشيت | `.../widgets/replies_table.dart`، `recommended_unit_sheet.dart` |
| حساب `assignedBrokerSenderId` | `lib/features/requests/presentation/view_model/requests_cubit.dart` |
| تمرير الباراميترات للصفحة | `lib/core/routing/app_router.dart` |
