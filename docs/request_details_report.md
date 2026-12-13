# تقرير صفحة تفاصيل الطلب: إيه اللي بيظهر وإمتى

ده وصف للي متطبق فعلاً في الكود (تاب "نظرة عامة" + رأس الصفحة).
الملف الرئيسي: `lib/features/request_details/presentation/views/widgets/request_overview.dart`

---

## 1. قواعد العرض العامة

| نوع الحقل | يظهر لما | بيتعرض إزاي |
|---|---|---|
| حقل عادي (نص / رقم) | القيمة مش `null` ومش فاضية ومش `0` | القيمة مترجمة، ومعاها **م²** للمساحات و **جنيه** للأسعار |
| حقل نعم/لا (اسمه بينتهي بـ `Suggestions`) | المفتاح **موجود** في `attributes`، حتى لو قيمته `false` أو `0` أو `null` | بادج أخضر **نعم** لو القيمة `true` / `1` / `"1"` / `"true"`، وأحمر **لا** في غير كده |
| قائمة (`otherAccessories`، `otherExpenses`) | فيها عنصر واحد على الأقل بعد شيل العناصر الفاضية | عناصر القائمة مترجمة |

- القيم اللي بتتحسب فاضية: `null`، `""`، مسافات بس، `"null"`، `"-"`، `0`، `"0"`.
- **استثناء:** الدور (`floor`) الصفر بيتعرض لأنه معناه الدور الأرضي.
- أي قسم كل حقوله فاضية بيختفي هو وعنوانه.
- الكود: `data/config/display_value.dart`

---

## 2. الأقسام بالترتيب

| # | القسم | الحقول | شرط ظهور القسم |
|---|---|---|---|
| 1 | **المعلومات الأساسية** | `type`، `specializationScope`، `unit`، `subUnitType`، `compoundType` | **ظاهر دايماً** |
| 2 | **تفاصيل الموقع** | المدن، المناطق، المناطق الفرعية من كل عناصر `locations[]` (من غير تكرار) | `locations` مش فاضية |
| 3 | **معلومات العنوان** | `compoundName`، `detailedAddress` 🔒، `addressLink` (زرار "عرض على الخريطة")، `locationSuggestions`، `villageName`، `areaSuggestions` | حقل واحد على الأقل ظاهر (العنوان التفصيلي مش بيتحسب لو مفيش صلاحية) |
| 4 | **تفاصيل العقار** | `mallName`، `ownerName` 🔒، `ownerPhone` 🔒، `buildingNumber` 🔒، `unitNumber` 🔒، `floor`، `floorNumber`، `numberOfFloors`، `unitArea` + Min/Max، `groundArea` + Min/Max، `landArea` + Min/Max، `buildingArea` + Min/Max + `buildingAreaSuggestions`، `rooms`، `bathRooms`، `gardenArea`، `terraceArea`، `unitFacing`، `unitView`، `unitLayoutStatus`، `buildingLayoutStatus`، `groundStatus`، `groundLayoutStatus`، `unitDesign`، `unitDescription`، `requiredInsurance`، `requiredInsuranceValue`، `rentRecurrence`، `rentDateMin`، `rentDateMax`، `averageUnitPriceMin/Max`، `unitPriceDaily` + اقتراحاته، `unitPriceMonthly` + اقتراحاته، `averageUnitPriceMonthlyMin/Max` + اقتراحاته، `averageUnitPriceDailyMin/Max` + اقتراحاته | حقل واحد على الأقل فيه قيمة (الحساسة مش بتتحسب لو مفيش صلاحية) |
| 5 | **معلومات الحالة** | `deliveryStatus`، `deliveryDate`، `finishingStatus`، `fitOutCondition`، `legalStatus`، `furnishingStatus`، `buildingLicense`، `buildingDeadline`، `activity`، `shopActivity`، `financialStatus`، `parkingStatus`، `clubStatus` | حقل واحد على الأقل فيه قيمة |
| 6 | **معلومات إضافية** | `projectConstructor`، `projectManagement`، `otherAccessories` (تاجات) | حقل واحد على الأقل فيه قيمة |
| 7 | **المالية والملاحظات** | `paymentMethod`، `installmentPrice`، `cashPrice`، `unitPrice`، `unitPriceSuggestions`، `totalPriceInCash`، `pricePerMeterInCash`، `totalPriceInInstallment`، `pricePerMeterInInstallment`، `dailyRent`، `monthlyRent`، `askingPrice`، `requestedOver`، `notes`، `caption`، `otherExpenses` | حقل واحد على الأقل فيه قيمة |
| 8 | **معرض الوسائط** | `mainImage` (صورة أو فيديو حسب `media.type`)، `gallery[]`، `unitInMasterPlanImage` | واحد منهم على الأقل موجود |
| 9 | **مقترحات الوسيط** | أي حقل `Suggestions` ملوش مكان في الأقسام اللي فوق | فيه حقل واحد على الأقل |
| 10 | **معلومات الطلب** | رقم الطلب، تاريخ الإنشاء | حقل واحد على الأقل فيه قيمة |

🔒 = حقل حساس (بند 3)

**ملاحظات على الأقسام:**
- `subUnitType` و `compoundType` بيتقروا من مستوى الطلب، ولو مش موجودين من `attributes`.
- الحمامات: `bathRooms`، ولو مش موجود `bathrooms`.
- الصور: الضغط على الصورة بيفتح معاينة فيها سحب وتكبير. الفيديو بيتفتح في تطبيق برّه، لأن التطبيق مفيهوش مشغّل فيديو.

---

## 3. البيانات الحساسة: `canViewSensitiveAttributes()`

**البيانات الخمسة:** `ownerName`، `ownerPhone`، `buildingNumber`، `unitNumber`، `detailedAddress` (من الطلب أو من `attributes`).

**الشرط بالترتيب:**
1. مفيش طلب أو مفيش مستخدم مسجل دخول: **تختفي**.
2. `user.id == request.user.id` (المستخدم هو صاحب الطلب): **تظهر**.
3. صاحب الطلب `client` و `assignedBrokerSenderId == request.user.id`: **تظهر**.
4. أي حالة تانية: **تختفي**.

**مصدر `assignedBrokerSenderId`:** كارت الطلب في جدول الطلبات بيبعته لشاشة التفاصيل:
- **المستلمة:** `senderId` بتاع سجل الإسناد اللي `brokerId` بتاعه هو الوسيط الحالي.
- **المسندة:** `senderId` بتاع سجل الإسناد اللي بعته المستخدم الحالي.
- **المرسلة والإشعارات:** مفيش قيمة (`null`).

| مين فاتح الطلب | البيانات الحساسة |
|---|---|
| العميل صاحب الطلب | تظهر |
| وسيط صاحب الطلب (هو اللي أنشأه) | تظهر |
| وسيط العميل بعت له الطلب مباشرة | تظهر |
| وسيط وصله الطلب من وسيط تاني (إسناد) | تختفي |
| وسيط فتح الطلب من غير `assignedBrokerSenderId` (إشعار / رابط) | تختفي |
| أدمن | تختفي، إلا لو هو صاحب الطلب |

> الـAPI مش بيشيل البيانات الحساسة من الرد، والإخفاء كله في التطبيق.

---

## 4. كارت الاسم والتليفون في رأس الصفحة: `getSender()`

الكارت مش بيعرض صاحب الطلب دايماً. المرسل بيتختار بالترتيب ده:
1. لو فيه `assignedBrokerSenderId`: عنصر `request.assignedBrokers` اللي `senderId` بتاعه يساوي القيمة دي.
2. لو المستخدم هو صاحب الطلب: اسمه وتليفونه هو.
3. غير كده: عنصر `request.assignedBrokers` اللي `brokerId` بتاعه يساوي `brokerId` المستخدم الحالي.

- لو مفيش عنصر مطابق: الاسم والتليفون بيظهروا **غير متوفر**.
- عنوان كارت الاسم ("اسم العميل" / "اسم الوسيط") بيتحدد من `role` المرسل.
- الضغط على التليفون بيتصل برقم المرسل.

---

## 5. حالات خاصة في العرض

| الحالة | السلوك |
|---|---|
| عنوان `unitPrice` | لو `request.type == rent_out`: **قيمة الإيجار المطلوب**، في غير كده: **سعر الوحدة** |
| الحقول الحساسة في "تفاصيل العقار" | بتختفي لو مفيش صلاحية، والقسم بيفضل ظاهر لو فيه حقول تانية ليها قيمة |
| `unitPriceSuggestions` | حقل نعم/لا، مش سعر، ومش بيتعرض مكان أعلى متوسط سعر |

---

## 6. محتاج تأكيد من الباك إند / الويب

1. شكل عناصر `assignedBrokers`: الكود معتبر إن `name` و `phone` و `role` بيانات **المرسل**، و `brokerId` و `senderId` موجودين.
2. شكل الوسائط (`mainImage`، `gallery[]`): الكود بيقبل رابط نصي، أو `{url, type}`، أو `{media: {url, type}}`. و `gallery` بيتقرا من مستوى الطلب بس.
3. في المستلمة، لو نفس الطلب وصل لنفس الوسيط مرتين (من العميل ومن وسيط تاني)، الكارت بياخد أول سجل إسناد.

---

## 7. الملفات

| الملف | الدور |
|---|---|
| `presentation/views/widgets/request_overview.dart` | ترتيب الأقسام وشروط ظهورها |
| `presentation/views/widgets/*_section.dart` | كل قسم وحقوله |
| `presentation/view_model/request_details_cubit.dart` | `canViewSensitiveAttributes`، `sender` (getSender)، `assignedBrokerSenderId` |
| `presentation/views/widgets/request_info_grid.dart` | كارت الاسم والتليفون في الرأس |
| `data/config/display_value.dart` | قاعدة "القيمة فاضية؟" |
| `data/config/recommended_fields.dart` | تنسيق المساحات والأسعار والتواريخ والترجمة |
| `data/config/media_item.dart` | قراءة الصور والفيديوهات |
| `features/requests/.../requests_cubit.dart` | حساب `assignedBrokerSenderId` من جدول الطلبات |

كل المسارات تحت `lib/features/request_details/` ما عدا آخر سطر.
