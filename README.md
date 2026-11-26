# المشروع الثاني: QuickPoll & Live Q&A (`quick_poll_live`)

تطبيق تصويت فوري وأسئلة مباشرة للقاعات الدراسية والمحاضرات (على غرار Slido)، مبني فوق قالب `flutter_clean_starter` (محفوظ للرجوع إليه في `docs/STARTER_README.md`) باستخدام **Firebase Anonymous Auth** و **Cloud Firestore** الفوري.

---

## الركائز الهندسية السبع في هذا المشروع

1. **معمارية `Feature-First Clean Architecture` متعددة الميزات:** فصل كامل بين ميزتي `auth` و `poll`، مع إبقاء طبقة `domain` كود Dart نقي 100% بدون أي اعتماد على `material_ui` أو `flutter` أو `Firebase`.
2. **تدفقات حية (`Real-time Streams`) مع `Cloud Firestore`:** تحديث فوري لنسب التصويت وقائمة الأسئلة المرتبة حسب التصويت (`upvotes`) بدون الحاجة لإعادة تحميل الشاشة.
3. **حماية ضد التعارض التزامني (`Race Conditions`):** استخدام `Firestore Transaction` مع `FieldValue.increment(1)` ووثيقة تصويت لكل مستخدم (`rooms/{code}/votes/{uid}`) حتى لا تضيع أصوات الطلاب المتزامنة ولا يكرر نفس المستخدم التصويت.
4. **إدارة الحالة عبر `BLoC` + `bloc_concurrency`:** استخدام `Cubit` للعمليات البسيطة (`AuthCubit` و `RoomEntryCubit`) و `Bloc` مع `emit.forEach` و `restartable()` و `droppable()` للتدفقات الحية ومنع النقرات المزدوجة (`Double Tap`).
5. **حقن الاعتماديات عبر `GetIt`:** فصل تسجيل `Auth` و `Poll` و `Core` و `External` في `lib/core/di/injection_container.dart` مع قابلية استبدال الاعتماديات بـ Mocks داخل الاختبارات بدون استدعاء `Firebase.initializeApp()`.
6. **واجهات متجاوبة (`Responsive Split-View`) وحالات الواجهة الأربع:** دعم Loading (Shimmer)، و Error + Retry، و Empty State، و Loaded بتبديل مدمج على الجوال (`< 600px`) وعرض منقسم جنباً إلى جنب على التابلت وسطح المكتب (`>= 600px`).
7. **التكامل المستمر المستوى الثاني (`CI Level 2`):** ترقية `.github/workflows/ci.yml` من `docs/workflows/level2_test.yml` لفحص التنسيق والتحليل الساكن وتشغيل الاختبارات الآلية مع التغطية (`flutter test --coverage`).

---

## خريطة قراءة الكود (من أين تبدأ؟)

إذا كنت طالباً تقرأ هذا المشروع لأول مرة، اقرأ الملفات بهذا الترتيب لفهم الصورة الكاملة بدون تشتيت:

| الترتيب | المسار | ماذا ستتعلم منه؟ |
| :--- | :--- | :--- |
| 1 | `lib/core/error/` و `lib/core/usecases/usecase.dart` | الفرق بين `Exception` و `Failure` وعقد `UseCase` / `StreamUseCase` مع `Either`. |
| 2 | `lib/features/auth/domain/` ثم `data/` ثم `presentation/` | أصغر ميزة Clean Architecture كاملة: تسجيل دخول مجهول عبر `FirebaseAuth` و `AuthCubit`. |
| 3 | `lib/features/poll/domain/` | الكيانات النقية (`PollRoom`, `PollOption`, `PollQuestion`) وعقد `PollRepository` وحالات الاستخدام. |
| 4 | `lib/features/poll/data/datasources/poll_remote_data_source.dart` | تصميم Firestore المقاوم للـ Race Conditions (`Transaction` + `FieldValue.increment`) ودمج التدفقات الحية. |
| 5 | `lib/features/poll/presentation/bloc/poll_bloc.dart` | لماذا اخترنا `Bloc` بدل `Cubit`، وإدارة التدفقات عبر `emit.forEach`، و `restartable()` و `droppable()`. |
| 6 | `lib/features/poll/presentation/pages/poll_room_page.dart` و `widgets/` | التخطيط المتجاوب (`ResponsiveLayout`)، وأشرطة النسب المتحركة (`AnimatedFractionallySizedBox`)، وحالات الواجهة الأربع. |
| 7 | `lib/core/di/injection_container.dart` و `lib/main.dart` | ربط جميع الطبقات معاً عبر `GetIt` وتهيئة Firebase قبل `runApp`. |
| 8 | `test/` | كيفية اختبار `Repository` و `PollBloc` و `QuickPollApp` باستخدام `mocktail` و `bloc_test` بدون اتصال حقيقي بـ Firebase. |

---

## توزيع الأدوار داخل الفريق (محاكاة بيئة العمل)

| الدور | المسؤولية في هذا المشروع |
| :--- | :--- |
| **Tech Lead / DevOps** | تهيئة المشروع، الحزم، ترقية CI للمستوى الثاني، وإعداد معمل Branch Protection |
| **Auth Feature Engineer** | بناء ميزة المصادقة المجهولة (`lib/features/auth/`) واختبارها |
| **Domain Architect** | تصميم كيانات وعقود ميزة التصويت والأسئلة النقية (`lib/features/poll/domain/`) |
| **Firebase / Data Engineer** | بناء نماذج ومصدر بيانات `Cloud Firestore` والـ Transactions واختبارات الـ Repository |
| **State Management Engineer** | بناء `PollBloc` و `RoomEntryCubit` واختبارات `bloc_test` |
| **UI / UX Engineer** | بناء الشاشات المتجاوبة والرسوم المتحركة والربط النهائي واختبارات الـ Widget |

> **ملاحظة حول سجل `Git`:** تم تنفيذ الخطوات السبع بشكل خطي على فرع `main` لتسهيل قراءة `git log --oneline` أثناء المحاضرة، بينما يوثق كل قسم اسم الفرع المقترح للتطبيق العملي في فرق الطلاب.

---

## سجل خطوات البناء المتزامن مع `Git`

- [الخطوة 01: تهيئة حزم QuickPoll وترقية CI للمستوى الثاني](#الخطوة-01-تهيئة-حزم-quickpoll-وترقية-ci-للمستوى-الثاني)
- [الخطوة 02: بناء ميزة المصادقة المجهولة عبر Firebase Anonymous Auth](#الخطوة-02-بناء-ميزة-المصادقة-المجهولة-عبر-firebase-anonymous-auth)

---

## الخطوة 01: تهيئة حزم QuickPoll وترقية CI للمستوى الثاني

- **الدور المسؤول والفرع المقترح:** `Tech Lead / DevOps` — فرع مقترح: `chore/step-01-deps-and-ci-level2` — رسالة الـ Commit: `chore(step-01): initialize quickpoll dependencies and upgrade ci to level 2`
- **الهدف:** تجهيز المشروع باسمه الجديد `quick_poll_live`، أرشفة ملف `README.md` الخاص بالقالب، إضافة حزم Firebase و `bloc_concurrency`، التأكد من وجود إذن الإنترنت على Android، وترقية خط أنابيب التكامل المستمر إلى **Level 2**.
- **الملفات ودور كل ملف:**
  - `docs/STARTER_README.md`: نسخة محفوظة من `README.md` الأصلي لقالب `flutter_clean_starter`.
  - `pubspec.yaml` و `pubspec.lock`: تغيير اسم الحزمة إلى `quick_poll_live` وإضافة `firebase_core` و `firebase_auth` و `cloud_firestore` و `bloc_concurrency`.
  - `lib/firebase_options.dart` و `firebase.json` و `android/app/google-services.json` و `android/app/build.gradle.kts` و `android/settings.gradle.kts`: إعدادات ربط مشروع Firebase المولّدة عبر `flutterfire configure`.
  - `android/app/src/main/AndroidManifest.xml`: إضافة إذن `android.permission.INTERNET` وتحديث اسم التطبيق إلى `QuickPoll Live`.
  - `.github/workflows/ci.yml`: نسخة مطابقة تماماً من `docs/workflows/level2_test.yml` لتشغيل التنسيق والتحليل الساكن و `flutter test --coverage`.
  - `test/widget_test.dart` و `test/core/responsive_test.dart`: تحديث استيرادات الحزمة إلى `package:quick_poll_live/...`.
  - `README.md`: توثيق المشروع وخريطة قراءة الكود والخطوة `01`.
- **السبب المعماري:**
  - نسخ `.github/workflows/ci.yml` مباشرة من `docs/workflows/level2_test.yml` يطبق قاعدة الترقية التدريجية في `GEMINI.md` ويضمن أن كل خطوة لاحقة محمية باختبارات آلية قبل الدمج.
  - تثبيت جميع حزم المرحلة مبكراً يقلل تعارضات `pubspec.lock` عند توزيع الميزات على أكثر من مطور.
- **نقطة مهمة للطالب:**
  - لا تنسَ أبداً إضافة `<uses-permission android:name="android.permission.INTERNET" />` في `AndroidManifest.xml`؛ وضع الـ Debug يعمل أحياناً بدونه، لكن نسخة Release على الهاتف تفشل بصمت في الاتصال بـ Firebase إذا لم يكن الإذن موجوداً. كما يجب أن يمر `lib/firebase_options.dart` ضمن فحص `dart format` حتى لا يفشل الـ CI على GitHub.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```

---

## الخطوة 02: بناء ميزة المصادقة المجهولة عبر Firebase Anonymous Auth

- **الدور المسؤول والفرع المقترح:** `Auth Feature Engineer` — فرع مقترح: `feat/step-02-anonymous-auth` — رسالة الـ Commit: `feat(step-02): build auth feature with firebase anonymous signin`
- **الهدف:** بناء ميزة `auth` كاملة ومعزولة لتسجيل دخول الطالب تلقائياً بهوية مجهولة (`uid`) عبر `FirebaseAuth.signInAnonymously()` دون إجبار المستخدم على إنشاء حساب، حتى نستخدم هذا المعرّف لمنع تكرار التصويت والـ Upvote.
- **الملفات ودور كل ملف:**
  - `lib/features/auth/domain/entities/auth_user.dart`: كيان Dart نقي يحمل `uid` للمستخدم الحالي.
  - `lib/features/auth/domain/repositories/auth_repository.dart`: العقد المجرد `ensureSignedIn()` المعزول عن Firebase.
  - `lib/features/auth/domain/usecases/ensure_signed_in.dart`: حالة الاستخدام التي تربط الواجهة بـ `AuthRepository`.
  - `lib/features/auth/data/datasources/auth_remote_data_source.dart`: يتعامل مع `FirebaseAuth` (يعيد `currentUser` إن وُجد، وإلا ينفذ `signInAnonymously()`).
  - `lib/features/auth/data/repositories/auth_repository_impl.dart`: يلتقط `FirebaseAuthException` و `ServerException` ويحولها إلى `NetworkFailure` أو `ServerFailure`.
  - `lib/features/auth/presentation/cubit/auth_state.dart` و `auth_cubit.dart`: `Cubit` بسيط لإدارة حالات تسجيل الدخول (`Initial` / `Loading` / `Authenticated` / `Error`).
  - `lib/core/di/injection_container.dart`: تسجيل اعتماديات `Auth` وتسجيل `FirebaseAuth.instance` كـ `LazySingleton` قابل للاستبدال في الاختبارات.
  - `test/features/auth/data/auth_repository_impl_test.dart`: اختبارات وحدات بـ `mocktail` للتحقق من النجاح وتحويل أخطاء الشبكة والخادم.
  - `README.md`: إضافة توثيق الخطوة `02`.
- **السبب المعماري:**
  - عزل `firebase_auth` داخل `data/` فقط يحمي طبقتي `domain/` و `presentation/` من أي تغيير في SDK ويجعل اختبار الميزة ممكناً بدون اتصال إنترنت أو تهيئة Firebase.
  - استخدام `AuthCubit` هنا مقصود: تسجيل الدخول عملية واحدة (`Future`) لا تحتاج `Stream` ولا `bloc_concurrency`، بخلاف `PollBloc` في الخطوة `05`.
- **نقطة مهمة للطالب:**
  - تسجيل `FirebaseAuth.instance` داخل `GetIt` عبر `registerLazySingleton` وحراسة كل تسجيل بشرط `!sl.isRegistered<T>()` هو السر الذي يسمح لـ `flutter test` بالنجاح على GitHub Actions بدون استدعاء `Firebase.initializeApp()`.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```
