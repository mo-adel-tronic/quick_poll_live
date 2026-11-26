# قالب البداية المعماري لتطبيقات Flutter (`flutter_clean_starter`)

مرحباً بكم في المستودع الأساسي القابل لإعادة الاستخدام (**GitHub Starter Template**) المخصّص لمسار التدريب الجامعي والمعسكرات البرمجية (**University / Bootcamp Track**).

صُمّم هذا القالب ليكون أكثر من مجرد ملفات جاهزة؛ فهو **محاكاة عملية لبيئة عمل فريق هندسي حقيقي (Team Workflow Simulation)** يجمع بين معمارية **`Clean Architecture`** الصارمة، وإدارة الحالة باستخدام **`BLoC`**، وحقن الاعتماديات عبر **`GetIt`**، والتكامل المستمر التدريجي عبر **`GitHub Actions`**.

---

## دليل العمل الجماعي داخل الفريق (Team Workflow Playbook)

لكي يتدرّب الطلاب على العمل الجماعي الاحترافي كما يحدث في شركات البرمجيات، يُبنى هذا المستودع خطوةً بخطوة مع توزيع افتراضي للمسؤوليات بين أدوار الفريق المختلفة:

### 1. توزيع الأدوار داخل الفريق (Simulated Team Roles)

| الدور داخل الفريق | المسؤولية الأساسية | النطاق التقني |
| :--- | :--- | :--- |
| **Tech Lead / Architect** | وضع القواعد المعمارية، مراجعة الـ `Pull Requests`، وتنظيم قوالب التعاون | `GEMINI.md`, `.github/`, `pubspec.yaml` |
| **Core / Domain Engineer** | تصميم طبقة الأخطاء وعقود حالات الاستخدام النقية | `lib/core/error/`, `lib/core/usecases/` |
| **Infrastructure / Data Engineer** | إعداد طبقة الشبكة وحاوية حقن الاعتماديات | `lib/core/network/`, `lib/core/di/` |
| **UI / Design System Engineer** | توحيد التصميم (`Material 3`) وقواعد التجاوب مع الشاشات | `lib/core/theme/`, `lib/core/utils/`, `lib/main.dart` |
| **DevOps / QA Engineer** | كتابة الاختبارات الآلية وبناء مسارات `CI/CD` التدريجية | `test/`, `.github/workflows/`, `docs/workflows/` |

### 2. دورة حياة المهمة داخل الفريق (From Issue to Merge)

عند استخدام هذا القالب في مشروع جماعي، يتبع كل عضو في الفريق الخطوات التالية لكل مهمة:

1. **اختيار المهمة (`GitHub Issue`):** يتسلّم المطور تذكرة محددة النطاق (مثلاً: `#1 إعداد قواعد المشروع`).
2. **إنشاء فرع مستقل (`Feature Branch`):** ينشئ فرعاً خاصاً بالمهمة من `develop` أو `main` مثل `feat/step-02-core-errors` لتجنّب التعديل المباشر على الفرع الرئيسي.
3. **التنفيذ والتحقق المحلي (`Local Quality Gate`):** يكتب الكود وفق قواعد `GEMINI.md` ثم يتحقق محلياً عبر:
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```
4. **التوثيق المتزامن مع الـ `Commit`:** يُحدّث قسم الخطوة المطابق في ملف `README.md` باللغة العربية، ثم يرفع الـ `Commit` بصيغة `Conventional Commits`:
   `<type>(step-XX): <short description>`
5. **فتح طلب دمج (`Pull Request`):** يفتح `PR` باستخدام القالب `.github/PULL_REQUEST_TEMPLATE.md` مع ربط التذكرة عبر `Closes #X`.
6. **مراجعة الكود والدمج (`Code Review & Merge`):** يراجع زميل الفريق الكود ويتأكد من نجاح فحوصات `GitHub Actions` قبل إتمام الدمج.

> **ملاحظة تعليمية حول سجل `Git` في هذا القالب:**
> في هذا المستودع القالبي تم الاحتفاظ بجميع الـ `Commits` بشكل خطّي متسلسل على فرع `main` لتسهيل تتبّع الخطوات بترتيب زمني واضح عبر `git log --oneline`، بينما تُعرض أسماء الفروع وأرقام الـ `Issues` داخل كل خطوة في `README.md` لمحاكاة أسلوب التعاون الجماعي الذي سيطبّقه الفريق في مشاريعه الفعلية.

### 3. الهيكل المعماري المعتمد (`Feature-First Clean Architecture`)

```text
lib/
├── core/                  # المكونات المشتركة بين جميع الميزات (ملكية مشتركة بإشراف Tech Lead)
│   ├── di/                # حاوية حقن الاعتماديات (GetIt)
│   ├── error/             # الاستثناءات (Exceptions) والأخطاء المجردة (Failures)
│   ├── network/           # عميل الشبكة المركزي (DioClient)
│   ├── theme/             # ثيم Material 3 للوضعين الفاتح والداكن
│   ├── usecases/          # العقود الأساسية لحالات الاستخدام (UseCase & StreamUseCase)
│   └── utils/             # أداة التجاوب مع أحجام الشاشات (Responsive)
└── features/              # كل مطور يعمل على مجلد ميزة مستقل لتقليل Merge Conflicts
    └── <feature_name>/
        ├── data/          # Models, DataSources, Repository Implementations
        ├── domain/        # Pure Dart: Entities, Repository Contracts, UseCases
        └── presentation/  # BLoC (Events/States), Pages, Widgets
```

---

## سجل خطوات البناء المتزامن مع `Git` (Build Log)

- [الخطوة 01: إعداد قواعد المشروع والحزم الأساسية وقوالب التعاون على GitHub](#الخطوة-01-إعداد-قواعد-المشروع-والحزم-الأساسية-وقوالب-التعاون-على-github)
- [الخطوة 02: بناء طبقة معالجة الأخطاء وقاعدة حالات الاستخدام](#الخطوة-02-بناء-طبقة-معالجة-الأخطاء-وقاعدة-حالات-الاستخدام)
- [الخطوة 03: تهيئة عميل الشبكة وحاوية حقن الاعتماديات](#الخطوة-03-تهيئة-عميل-الشبكة-وحاوية-حقن-الاعتماديات)
- [الخطوة 04: إعداد ثيم Material 3 وأداة التجاوب مع الشاشات ونقطة البداية](#الخطوة-04-إعداد-ثيم-material-3-وأداة-التجاوب-مع-الشاشات-ونقطة-البداية)
- [الخطوة 05: إعداد مسارات التكامل المستمر التدريجية واختبارات التجاوب](#الخطوة-05-إعداد-مسارات-التكامل-المستمر-التدريجية-واختبارات-التجاوب)

---

## الخطوة 01: إعداد قواعد المشروع والحزم الأساسية وقوالب التعاون على GitHub

### بطاقة المهمة الجماعية (Team Task Card)
- **الدور المسؤول:** `Tech Lead / Architect`
- **الفرع المقترح (محاكاة الفريق):** `chore/step-01-rules-and-templates`
- **ربط التذكرة (محاكاة الفريق):** `Issue #1` → `PR #1 (Closes #1)`
- **رسالة الـ Commit المطابقة:** `chore(step-01): add agent rules and github collaboration templates`
- **نقطة التسليم للفريق (Team Handoff):** بعد دمج هذه الخطوة، يملك جميع أعضاء الفريق (والوكلاء الأذكياء) دستوراً هندسياً موحداً في `GEMINI.md`، وحزم المعمارية المثبتة في `pubspec.yaml`، وقالب مراجعة موحّد لـ `Pull Requests` قبل كتابة أول سطر كود في `lib/core/`.

### الهدف
تأسيس «دستور المشروع» وبيئة العمل المشتركة قبل البدء في البرمجة، وذلك عبر:
1. تثبيت الحزم الأساسية للمعمارية وإدارة الحالة والاختبارات في `pubspec.yaml`.
2. كتابة ملف `GEMINI.md` لتثبيت قواعد `Clean Architecture`، وحالات الواجهة الإلزامية، والتوثيق المتزامن، وترقية `CI/CD` التدريجية.
3. إنشاء قالب `Pull Request` احترافي لتوحيد جودة مراجعة الكود (`Code Review`) بين أعضاء الفريق.
4. إنشاء دليل العمل الجماعي في `README.md` وتوثيق الخطوة الأولى بالتزامن مع أول `Commit` عملي.

### الملفات المُنشأة / المُعدّلة
- **`pubspec.yaml`** *(تعديل)*: إضافة الحزم الأساسية (`flutter_bloc`, `equatable`, `dartz`, `get_it`, `dio`) وحزم الاختبار (`bloc_test`, `mocktail`).
- **`GEMINI.md`** *(جديد)*: القواعد الإلزامية لأي مطور أو وكيل ذكي يعمل على مشاريع مبنية من هذا القالب (فصل طبقة `domain`، استخدام `BLoC` + `GetIt`، حالات الواجهة الأربعة، التوثيق المتزامن، بوابة الجودة قبل كل `Commit`، وقاعدة عدم إعادة كتابة `GitHub Actions` من الصفر والاعتماد على النسخ من `docs/workflows/`).
- **`.github/PULL_REQUEST_TEMPLATE.md`** *(جديد)*: قالب موحّد لطلبات الدمج يضم الملخص، وربط التذكرة (`Closes #`)، وقائمة فحص طبقات المعمارية (`Data / Domain / BLoC / UI / Tests`)، وجدول لقطات الشاشة، وفحوصات ما قبل الدمج.
- **`README.md`** *(تعديل)*: تأسيس دليل الفريق وتوثيق الخطوة `01`.

### السبب المعماري
في المشاريع الجماعية، تبدأ أغلب المشاكل عندما يكتب كل مطور الكود بأسلوبه الخاص (استيراد `Dio` داخل `Domain`، نسيان حالة الخطأ أو التحميل، أو فتح `PR` بدون وصف واضح). البدء بملف `GEMINI.md` وقالب `PULL_REQUEST_TEMPLATE.md` يفرض **اتفاقية هندسية مبكرة (Architecture Contract)** تقلّل من النقاشات المتكررة أثناء الـ `Code Review` وتضمن اتساق الكود طوال المسار التدريبي. كما أن تثبيت الحزم المشتركة مرة واحدة في البداية يمنع تعارضات ملف `pubspec.lock` بين المطورين في الخطوات اللاحقة.

### أمر التحقق وقائمة فحص المراجع (Verification & Reviewer Checklist)
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
- **فحص المراجع (`Code Reviewer`):**
  - التأكد من نجاح `flutter pub get` ووجود جميع الحزم السبع في `pubspec.yaml`.
  - مراجعة وضوح القواعد الست داخل `GEMINI.md` وعدم تعارضها.
  - التأكد من ظهور قالب الـ `PR` في المسار الصحيح `.github/PULL_REQUEST_TEMPLATE.md`.

---

## الخطوة 02: بناء طبقة معالجة الأخطاء وقاعدة حالات الاستخدام

### بطاقة المهمة الجماعية (Team Task Card)
- **الدور المسؤول:** `Core / Domain Engineer`
- **الفرع المقترح (محاكاة الفريق):** `feat/step-02-core-errors-usecase`
- **ربط التذكرة (محاكاة الفريق):** `Issue #2` → `PR #2 (Closes #2)`
- **رسالة الـ Commit المطابقة:** `feat(step-02): setup core error handling and base usecase`
- **نقطة التسليم للفريق (Team Handoff):** بعد دمج هذه الخطوة، يعتمد **مهندس البيانات (`Data Engineer`)** على `Exceptions` داخل الـ `DataSources` ويحوّلها داخل الـ `Repositories` إلى `Failures`، بينما يبني **مطورو الميزات (`Feature Developers`)** جميع حالات الاستخدام عبر الوراثة من `UseCase` و `StreamUseCase` بلغة متّفق عليها وموحدة.

### الهدف
تأسيس «لغة التعامل مع الأخطاء والعقود البرمجية» في `lib/core/` لتوحيد شكل الاستجابات والأخطاء بين جميع طبقات `Clean Architecture` وجميع الميزات المستقبلية:
1. تعريف استثناءات طبقة البيانات (`Exceptions`) للتعامل مع أخطاء الخادم والتخزين المحلي والتدفقات الفورية (`Real-time`).
2. تعريف أخطاء طبقة النطاق (`Failures`) المعتمدة على `Equatable` لسهولة مقارنتها داخل حالات `BLoC` والاختبارات.
3. بناء العقود المجردة لحالات الاستخدام (`UseCase` و `StreamUseCase` و `NoParams`) باستخدام البرمجة الوظيفية `Either<Failure, T>` من حزمة `dartz`.

### الملفات المُنشأة / المُعدّلة
- **`lib/core/error/exceptions.dart`** *(جديد)*: يحتوي على `ServerException` (مع `statusCode` اختياري)، و `CacheException`، و `RealtimeException` التي تُطلق داخل طبقة `data/datasources/`.
- **`lib/core/error/failures.dart`** *(جديد)*: يحتوي على الصنف المجرد `Failure extends Equatable` والأصناف المشتقة `ServerFailure` و `CacheFailure` و `NetworkFailure` التي تُعاد لطبقتَي `domain/` و `presentation/`.
- **`lib/core/usecases/usecase.dart`** *(جديد)*: ملف Dart نقي 100% يحتوي على `UseCase<T, Params>` للعمليات غير المتزامنة (`Future`)، و `StreamUseCase<T, Params>` للتدفقات الحية (`Stream`)، و `NoParams` للحالات التي لا تحتاج معاملات.
- **`README.md`** *(تعديل)*: تحديث فهرس الخطوات وإضافة توثيق الخطوة `02`.

### السبب المعماري
- **الفصل بين `Exception` و `Failure`:** في `Clean Architecture` لا يجوز أن تتسرّب استثناءات تقنية (مثل أخطاء `Dio` أو `SQLite` أو `Firebase`) مباشرة إلى واجهة المستخدم أو `BLoC`. لذلك تُطلق الـ `DataSources` استثناءات (`Exceptions`)، وتقوم الـ `Repositories` بالتقاطها وتحويلها إلى `Failures` نظيفة مفهومة للـ `Domain`.
- **استخدام `Either<Failure, T>`:** يُجبر المطور داخل الـ `BLoC` على معالجة حالتي الفشل (`Left`) والنجاح (`Right`) بشكل صريح عبر `.fold(...)`، مما يمنع الأخطاء الصامتة (`Uncaught Exceptions`) ويقلّل الأعطال المفاجئة عند دمج عمل عدة مطورين.
- **تضمين `StreamUseCase` منذ البداية:** يُجهّز القالب مبكراً للمشاريع المتقدمة التي تعتمد على البيانات الفورية (مثل `Firebase Realtime / Firestore` أو `WebSockets`) دون الحاجة لتعديل البنية الأساسية لاحقاً.

### أمر التحقق وقائمة فحص المراجع (Verification & Reviewer Checklist)
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
- **فحص المراجع (`Code Reviewer`):**
  - التأكد من خلو `lib/core/error/` و `lib/core/usecases/usecase.dart` تماماً من أي `import` لـ `package:flutter/` أو `package:dio/`.
  - التأكد من أن `Failure` و `NoParams` يرثان من `Equatable` ويُعرّفان `props` بدقة.
  - التأكد من أن `ServerFailure` يتضمن `statusCode` داخل `props` لضمان دقة المقارنة في اختبارات `bloc_test`.

---

## الخطوة 03: تهيئة عميل الشبكة وحاوية حقن الاعتماديات

### بطاقة المهمة الجماعية (Team Task Card)
- **الدور المسؤول:** `Infrastructure / Data Engineer`
- **الفرع المقترح (محاكاة الفريق):** `feat/step-03-network-di`
- **ربط التذكرة (محاكاة الفريق):** `Issue #3` → `PR #3 (Closes #3)`
- **رسالة الـ Commit المطابقة:** `feat(step-03): configure dio network client and service locator`
- **نقطة التسليم للفريق (Team Handoff):** أصبح بإمكان **مطوري الميزات (`Feature Developers`)** استهلاك `DioClient` الجاهز عبر `sl<DioClient>()` داخل الـ `RemoteDataSources` دون إعادة تهيئة `Dio` في كل ميزة، مع قسم واضح داخل `injection_container.dart` (`// Features`) لتسجيل كل ميزة جديدة بأقل قدر ممكن من `Merge Conflicts`.

### الهدف
توفير بنية تحتية مركزية للاتصال بالشبكة وإدارة دورة حياة الكائنات (`Dependency Injection`):
1. إعداد `DioClient` بخصائص `BaseOptions` مرنة (`baseUrl`، وفترات الانتظار `Timeouts`، وترويسات `JSON`) مع `Logging Interceptor` نظيف يعمل في وضع التطوير فقط.
2. تهيئة حاوية حقن الاعتماديات `GetIt` (`sl`) مع تنظيم واضح لأقسام التسجيل (`Features` / `Core` / `External`) ونموذج إرشادي لتسجيل الميزات المستقبلية.

### الملفات المُنشأة / المُعدّلة
- **`lib/core/network/dio_client.dart`** *(جديد)*: غلاف منظم فوق حزمة `dio` يضبط `connectTimeout` و `receiveTimeout` و `sendTimeout` وترويسات `application/json`، ويوفر دوال مختصرة (`get`, `post`, `put`, `patch`, `delete`)، إضافةً إلى `_LoggingInterceptor` يستخدم `dart:developer` (`log`) بدلاً من `print` ليبقى صامتاً في بيئة الإنتاج (`Release`).
- **`lib/core/di/injection_container.dart`** *(جديد)*: يعرّف `final GetIt sl = GetIt.instance;` ودالة التهيئة `init({String baseUrl = ''})` التي تسجل `DioClient` كـ `LazySingleton` وتترك علامات واضحة (`// Features`, `// Core`, `// External`) لتوسيع الفريق لاحقاً.
- **`README.md`** *(تعديل)*: تحديث فهرس الخطوات وإضافة توثيق الخطوة `03`.

### السبب المعماري
- **مركزية طبقة الشبكة (`Single Point of Configuration`):** عندما يحتاج الفريق لاحقاً لإضافة `Auth Token Interceptor` أو تعديل مدة الـ `Timeout`، يكفي التعديل في `DioClient` مرة واحدة لينعكس تلقائياً على جميع الميزات. كما أن إتاحة تمرير كائن `Dio` اختياري في الباني (`Constructor`) تسهل كتابة اختبارات الوحدات عبر `mocktail`.
- **التمييز بين `registerFactory` و `registerLazySingleton`:** تُسجّل الـ `BLoCs / Cubits` عبر `registerFactory` حتى تحصل كل شاشة على نسخة جديدة وتُغلق بشكل سليم عند الخروج، بينما تُسجّل الـ `UseCases` و `Repositories` و `DataSources` و `DioClient` عبر `registerLazySingleton` لتوفير الذاكرة ومشاركة الموارد الثقيلة.
- **منع تحذيرات `avoid_print`:** الاعتماد على `dart:developer` مع `kDebugMode` يحافظ على سجل طلبات واضح للمطورين أثناء الـ `Debugging` بدون تلويث سجل الإنتاج أو كسر فحص `flutter analyze`.

### أمر التحقق وقائمة فحص المراجع (Verification & Reviewer Checklist)
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
- **فحص المراجع (`Code Reviewer`):**
  - التأكد من عدم استخدام `print()` داخل `dio_client.dart` وتفعيل الـ Logging في وضع `kDebugMode` افتراضياً.
  - التأكد من أن `DioClient` مسجّل داخل `sl` كـ `LazySingleton` مع فحص `!sl.isRegistered<DioClient>()` لتفادي أخطاء إعادة التهيئة في الاختبارات.
  - التأكد من وضوح تعليقات قسم `// Features` لإرشاد باقي أعضاء الفريق عند إضافة ميزاتهم.

---

## الخطوة 04: إعداد ثيم Material 3 وأداة التجاوب مع الشاشات ونقطة البداية

### بطاقة المهمة الجماعية (Team Task Card)
- **الدور المسؤول:** `UI / Design System Engineer`
- **الفرع المقترح (محاكاة الفريق):** `feat/step-04-theme-responsive`
- **ربط التذكرة (محاكاة الفريق):** `Issue #4` → `PR #4 (Closes #4)`
- **رسالة الـ Commit المطابقة:** `feat(step-04): add material 3 theme and responsive utility`
- **نقطة التسليم للفريق (Team Handoff):** بعد دمج هذه الخطوة، يعتمد جميع **مطوري الواجهات (`UI Developers`)** على `AppTheme` للألوان والتنسيقات وعلى `ResponsiveLayout` لضمان توافق كل شاشة مع الجوال والتابلت وسطح المكتب، كما أصبحت نقطة البداية `main.dart` تهيئ `di.init()` تلقائياً قبل تشغيل التطبيق.

### الهدف
توحيد الهوية البصرية ونظام التجاوب مع الشاشات وربط تهيئة التطبيق في `main.dart`:
1. إنشاء ثيم `Material 3` نظيف يدعم الوضعين الفاتح والداكن (`Light` & `Dark`).
2. بناء أداة `Responsive` وودجت `ResponsiveLayout` بنقاط توقف (`Breakpoints`) معيارية (`mobile < 600`، `tablet 600–1023`، `desktop >= 1024`).
3. تحديث `lib/main.dart` لاستدعاء `di.init()` وعرض شاشة جاهزية مبدئية تؤكد عمل القالب وتجاوبه مباشرة، مع تحديث الاختبار المبدئي في `test/widget_test.dart`.

### الملفات المُنشأة / المُعدّلة
- **`lib/core/theme/app_theme.dart`** *(جديد)*: يوفّر `AppTheme.lightTheme` و `AppTheme.darkTheme` المعتمدَين على `ColorScheme.fromSeed` و `useMaterial3: true` مع تنسيقات موحّدة لـ `AppBar` و `Card` وحقول الإدخال والأزرار.
- **`lib/core/utils/responsive.dart`** *(جديد)*: يحتوي على التعداد `DeviceScreenType` ودوال الفحص الموحدة في `Responsive` (`isMobile` / `isTablet` / `isDesktop` ودوال العرض النقية القابلة للاختبار)، إضافةً إلى ودجت `ResponsiveLayout` المبني على `LayoutBuilder` والذي يقبل `mobile` و `tablet` و `desktop` مع تراجع تلقائي ذكي (`desktop -> tablet -> mobile`).
- **`lib/main.dart`** *(تعديل)*: استدعاء `WidgetsFlutterBinding.ensureInitialized()` ثم `await di.init()`، وتشغيل `StarterApp` بثيم `AppTheme` وشاشة `TemplateReadyPage` التجريبية التي تعرض نوع التخطيط النشط حالياً (`Mobile / Tablet / Desktop Layout`).
- **`test/widget_test.dart`** *(تعديل)*: استبدال اختبار العداد الافتراضي باختبار يتحقق من تهيئة `di.init()` وعرض شاشة جاهزية القالب بنجاح.
- **`README.md`** *(تعديل)*: تحديث فهرس الخطوات وإضافة توثيق الخطوة `04`.

### السبب المعماري
- **نظام تصميم مركزي (`Single Source of Truth`):** منع كتابة ألوان عشوائية (`Hardcoded Colors`) داخل شاشات الميزات، مما يضمن اتساق الواجهة بين جميع أعضاء الفريق ودعم الوضع الداكن (`Dark Mode`) دون جهد إضافي.
- **استخدام `LayoutBuilder` داخل `ResponsiveLayout`:** على عكس الاعتماد الكلي على `MediaQuery`، يسمح `LayoutBuilder` لأي مكون فرعي بالتكيّف مع المساحة المتاحة له فعلياً (مثل العرض داخل نافذة جانبية أو شاشة مقسّمة)، مع فصل دوال الحساب النقية (`isMobileWidth`, `isTabletWidth`, `isDesktopWidth`) لتسهيل كتابة اختبارات الوحدات في الخطوة التالية.
- **تهيئة `di.init()` قبل `runApp()`:** تضمن جاهزية `DioClient` وجميع الاعتماديات المسجلة في `sl` قبل بناء أي ودجت أو إنشاء أي `BLoC`.

### أمر التحقق وقائمة فحص المراجع (Verification & Reviewer Checklist)
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
- **فحص المراجع (`Code Reviewer`):**
  - التحقق من أن نقاط التوقف مطابقة تماماً للدستور (`mobile < 600`، `tablet 600–1023`، `desktop >= 1024`).
  - التأكد من تشغيل `WidgetsFlutterBinding.ensureInitialized()` و `await di.init()` قبل `runApp(...)`.
  - التأكد من نجاح `test/widget_test.dart` بعد إزالة شاشة العداد الافتراضية.

---

## الخطوة 05: إعداد مسارات التكامل المستمر التدريجية واختبارات التجاوب

### بطاقة المهمة الجماعية (Team Task Card)
- **الدور المسؤول:** `DevOps / QA Engineer`
- **الفرع المقترح (محاكاة الفريق):** `ci/step-05-progressive-ci`
- **ربط التذكرة (محاكاة الفريق):** `Issue #5` → `PR #5 (Closes #5)`
- **رسالة الـ Commit المطابقة:** `ci(step-05): add progressive github actions workflows`
- **نقطة التسليم للفريق (Team Handoff):** أصبح المستودع محمياً ببوابة جودة آلية على `GitHub Actions` لكل `Pull Request`، مع منهج تدريجي من 4 مستويات داخل `docs/workflows/` يرافق الفريق عبر مشاريع المعسكر الأربعة، إضافةً إلى حزمة اختبارات جاهزة للعمل فور نسخ القالب (`flutter test`).

### الهدف
تفعيل التحقق التلقائي من جودة الكود وتوفير مسار `CI/CD` تدريجي قابل للتطوير عبر 4 مشاريع تدريبية، مع كتابة اختبارات شاملة لأداة التجاوب:
1. تفعيل `.github/workflows/ci.yml` بالمستوى الأول (`Format & Analyze`) على `main` و `develop`.
2. حفظ المستويات الأربعة المرجعية داخل `docs/workflows/` لترقية `ci.yml` بنسخ الملف المطابق دون إعادة كتابته من الصفر.
3. كتابة اختبارات وحدات وواجهات نظيفة في `test/core/responsive_test.dart` لضمان نجاح `flutter test` مباشرة بعد إنشاء أي مشروع من القالب.

### منهج مسارات `GitHub Actions` التدريجية (4 Levels Across 4 Projects)

| المستوى | الملف المرجعي داخل `docs/workflows/` | متى يُستخدم؟ | ما الذي يتحقق منه أو ينفّذه تلقائياً؟ |
| :--- | :--- | :--- | :--- |
| **Level 1** | `level1_lint.yml` *(مُفعّل افتراضياً في `ci.yml`)* | المشروع الأول | `dart format --output=none --set-exit-if-changed .` + `flutter analyze` على `push` و `pull_request` |
| **Level 2** | `level2_test.yml` | المشروع الثاني | فحوصات المستوى الأول + تشغيل الاختبارات الآلية مع التغطية `flutter test --coverage` |
| **Level 3** | `level3_apk_artifact.yml` | المشروع الثالث | التحليل والاختبارات + تجهيز `Java 17` وبناء `Release APK` ورفعه كـ `Artifact` عند الـ `push` |
| **Level 4** | `level4_full_cd.yml` | المشروع الرابع | مسار `CD` كامل عند رفع `Tag` بصيغة `v*.*.*`: بوابة جودة → إصدار `GitHub Release` مع `APK` + نشر نسخة الويب إلى `GitHub Pages` |

> **قاعدة ترقية الـ `CI/CD` للفريق (وفق `GEMINI.md`):**
> عند الانتقال لمشروع أعلى في المسار التدريبي، **لا تُعد كتابة ملفات `GitHub Actions` من الصفر**؛ بل انسخ المستوى المناسب مباشرة إلى `.github/workflows/ci.yml`:
> ```bash
> # مثال عند الانتقال إلى المستوى الثاني في المشروع الثاني:
> cp docs/workflows/level2_test.yml .github/workflows/ci.yml
> ```

### الملفات المُنشأة / المُعدّلة
- **`.github/workflows/ci.yml`** *(جديد)*: المسار النشط حالياً (نسخة مطابقة تماماً للمستوى الأول `level1_lint.yml`).
- **`docs/workflows/level1_lint.yml`** *(جديد)*: مرجع المستوى الأول — فحص التنسيق والتحليل الساكن.
- **`docs/workflows/level2_test.yml`** *(جديد)*: مرجع المستوى الثاني — إضافة `flutter test --coverage`.
- **`docs/workflows/level3_apk_artifact.yml`** *(جديد)*: مرجع المستوى الثالث — بناء `APK` ورفعه كـ `Artifact` لمدة 14 يوماً.
- **`docs/workflows/level4_full_cd.yml`** *(جديد)*: مرجع المستوى الرابع — نشر تلقائي لـ `GitHub Release` و `GitHub Pages` عند إنشاء `Tag` إصدار (`v*.*.*`).
- **`test/core/responsive_test.dart`** *(جديد)*: اختبارات شاملة لحدود نقاط التوقف (`599 / 600 / 1023 / 1024`)، ودوال `Responsive` المعتمدة على `MediaQuery`، وعمل `ResponsiveLayout` وحالات التراجع عند غياب `tablet` أو `desktop`.
- **`README.md`** *(تعديل)*: تحديث فهرس الخطوات وإضافة توثيق الخطوة `05` ودليل بدء المشاريع الجديدة للفرق.

### السبب المعماري
- **التدرّج التعليمي في `CI/CD`:** إدخال بناء الـ `APK` والنشر التلقائي منذ اليوم الأول يُربك المبتدئين؛ بينما التدرّج من فحص التنسيق والتحليل (`Level 1`) → الاختبارات (`Level 2`) → الـ `Artifacts` (`Level 3`) → النشر الكامل (`Level 4`) يعلّم الفريق مهارات `DevOps` بواقعية مع نمو تعقيد المشاريع.
- **حماية الفرع الرئيسي (`Branch Protection`):** عندما يرتبط `.github/workflows/ci.yml` بقواعد حماية الفرعين `main` و `develop`، يمنع `GitHub` تلقائياً دمج أي `Pull Request` غير منسق أو يحتوي على أخطاء تحليل، مما يرفع جودة مراجعة الفريق.
- **اختبار القيم الحدّية (`Boundary Value Testing`):** تغطية الحواف الدقيقة (`599.9` مقابل `600` و `1023.9` مقابل `1024`) تمنع أخطاء تداخل الواجهات (`Off-by-one bugs`) على الأجهزة اللوحية.

### أمر التحقق وقائمة فحص المراجع (Verification & Reviewer Checklist)
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
- **فحص المراجع (`Code Reviewer`):**
  - التأكد من تطابق `.github/workflows/ci.yml` حرفياً مع `docs/workflows/level1_lint.yml`.
  - مراجعة وجود الملفات الأربعة كاملة داخل `docs/workflows/`.
  - التأكد من نجاح جميع الاختبارات في `test/widget_test.dart` و `test/core/responsive_test.dart` دون أخطاء.

---

## كيف يبدأ فريق جديد مشروعه من هذا القالب؟ (Team Quick-Start Checklist)

1. على صفحة المستودع في `GitHub`، يضغط قائد الفريق (`Tech Lead`) على زر **`Use this template`** → **`Create a new repository`**.
2. ينشئ القائد فرع التطوير `develop` ويفعّل **`Branch Protection Rules`** على `main` و `develop` لإلزام نجاح `CI` ومراجعة زميل واحد على الأقل قبل الدمج.
3. ينسخ كل عضو في الفريق المستودع محلياً ويشغّل:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```
4. يوزّع الفريق الميزات كمهام مستقلة (`GitHub Issues`) بحيث يعمل كل مطور داخل مجلده المعزول `lib/features/<feature_name>/` على فرع خاص (`feat/<feature-name>`).
5. عند كل خطوة منطقية، يلتزم المطور ببوابة الجودة المحلية، ويحدّث `README.md`، ويرفع `Commit` بصيغة `<type>(step-XX): <short description>`، ثم يفتح `Pull Request` باستخدام القالب الجاهز ويربطه برقم الـ `Issue` عبر `Closes #`.
