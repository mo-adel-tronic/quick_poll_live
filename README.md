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
- [الخطوة 03: بناء طبقة النطاق (Domain) النقية للتصويت والأسئلة](#الخطوة-03-بناء-طبقة-النطاق-domain-النقية-للتصويت-والأسئلة)
- [الخطوة 04: تنفيذ طبقة البيانات الحية (Firestore Realtime & Transactions) والاختبارات](#الخطوة-04-تنفيذ-طبقة-البيانات-الحية-firestore-realtime--transactions-والاختبارات)
- [الخطوة 05: بناء PollBloc المعتمد على الأحداث مع emit.forEach و bloc_concurrency](#الخطوة-05-بناء-pollbloc-المعتمد-على-الأحداث-مع-emitforeach-و-bloc_concurrency)
- [الخطوة 06: بناء الواجهات المتجاوبة (Split-View) والرسوم المتحركة وربط التطبيق](#الخطوة-06-بناء-الواجهات-المتجاوبة-split-view-والرسوم-المتحركة-وربط-التطبيق)
- [الخطوة 07: معمل العمل الجماعي (Branch Protection & حل Merge Conflict)](#الخطوة-07-معمل-العمل-الجماعي-branch-protection--حل-merge-conflict)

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

---

## الخطوة 03: بناء طبقة النطاق (`Domain`) النقية للتصويت والأسئلة

- **الدور المسؤول والفرع المقترح:** `Domain Architect` — فرع مقترح: `feat/step-03-poll-domain` — رسالة الـ Commit: `feat(step-03): build pure dart poll and qa domain layer`
- **الهدف:** تصميم الكيانات (`Entities`) وعقد المستودع (`PollRepository`) وحالات الاستخدام (`UseCases`) لميزة التصويت المباشر والأسئلة ككود Dart نقي 100% قبل كتابة أي سطر متعلق بـ `Firestore` أو الواجهات.
- **الملفات ودور كل ملف:**
  - `lib/features/poll/domain/entities/poll_option.dart`: كيان الخيار الواحد (`id`, `label`, `votes`).
  - `lib/features/poll/domain/entities/poll_question.dart`: كيان سؤال الطالب (`id`, `text`, `authorId`, `upvotes`, `upvoterIds`, `createdAt`) مع دالة `isUpvotedBy(uid)`.
  - `lib/features/poll/domain/entities/poll_room.dart`: كيان الغرفة الكامل (`code`, `hostId`, `question`, `isOpen`, `options`, `userVotedOptionId`) مع حسابات نقية مثل `totalVotes` و `fractionFor(optionId)` و `percentageFor(optionId)` و `isHost(uid)`.
  - `lib/features/poll/domain/repositories/poll_repository.dart`: العقد المجرد لجميع عمليات الغرفة والتدفقات الحية (`createRoom`, `roomExists`, `watchRoom`, `watchQuestions`, `submitVote`, `submitQuestion`, `toggleUpvote`, `setRoomOpen`).
  - `lib/features/poll/domain/usecases/*.dart`: ثماني حالات استخدام مركّزة (`CreatePollRoom`, `CheckRoomExists`, `WatchPollRoom`, `WatchPollQuestions`, `SubmitVote`, `SubmitQuestion`, `ToggleQuestionUpvote`, `ToggleRoomStatus`).
  - `README.md`: إضافة توثيق الخطوة `03`.
- **السبب المعماري:**
  - حساب `totalVotes` و `percentageFor` داخل `PollRoom` يبقي منطق الأعمال في مكان واحد قابل لإعادة الاستخدام والاختبار بدلاً من تكراره داخل الويدجت أو الـ `BLoC`.
  - كتابة `PollRepository` قبل `Data` تسمح لمطور الـ `BLoC` ومطور الـ `Data` بالعمل بالتوازي على نفس العقد بدون انتظار بعضهما.
- **نقطة مهمة للطالب:**
  - افحص جميع استيرادات مجلد `lib/features/poll/domain/`؛ لن تجد أي استيراد لـ `flutter` أو `material_ui` أو `cloud_firestore`. إذا احتجت `Timestamp` من Firestore فهذا مكانه `data/models/` فقط ثم يُحوَّل إلى `DateTime` القياسي داخل `domain/`.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```

---

## الخطوة 04: تنفيذ طبقة البيانات الحية (`Firestore Realtime & Transactions`) والاختبارات

- **الدور المسؤول والفرع المقترح:** `Firebase / Data Engineer` — فرع مقترح: `feat/step-04-firestore-data` — رسالة الـ Commit: `feat(step-04): implement firestore realtime datasources repository and tests`
- **الهدف:** ربط طبقة النطاق بـ `Cloud Firestore` الحقيقي عبر نماذج تحويل آمنة، وتدفقات `snapshots()` فورية، ومعاملات `Transaction` مقاومة للتعارض التزامني (`Race Conditions`)، مع تسجيل الاعتماديات في `GetIt` واختبار `PollRepositoryImpl` بـ `mocktail`.
- **الملفات ودور كل ملف:**
  - `lib/features/poll/data/models/poll_option_model.dart` و `poll_question_model.dart` و `poll_room_model.dart`: تحويل مستندات Firestore إلى كيانات `Domain` مع حماية `createdAt` ضد `null` أثناء `serverTimestamp()` المحلي (`Latency Compensation`).
  - `lib/features/poll/data/datasources/poll_remote_data_source.dart`: تنفيذ إنشاء الغرفة بكود من 6 أحرف، ودمج تدفقات الغرفة الثلاثة (`rooms/{code}` + `options` + `votes/{uid}`)، وتدفق الأسئلة المرتب حسب `upvotes`، والتصويت والـ Upvote داخل `Firestore Transaction` مع `FieldValue.increment(1)`.
  - `lib/features/poll/data/repositories/poll_repository_impl.dart`: تحويل `FirebaseException` و `ServerException` إلى `NetworkFailure` أو `ServerFailure` سواء في العمليات الفردية أو داخل التدفقات الحية.
  - `lib/core/di/injection_container.dart`: تسجيل حالات استخدام `Poll` و `PollRepository` و `PollRemoteDataSource` و `FirebaseFirestore.instance` مع علامات فصل واضحة بين الميزات.
  - `test/features/poll/data/poll_repository_impl_test.dart`: اختبارات شاملة للعمليات الفردية والتدفقات الحية وتحويل الأخطاء واختبار `createdAt == null`.
  - `README.md`: إضافة توثيق الخطوة `04`.
- **السبب المعماري:**
  - **مقاومة الـ Race Conditions:** قراءة العدد ثم كتابة `votes + 1` يفقد أصواتاً عندما يصوّت 40 طالباً في نفس الثانية؛ بينما `Firestore Transaction` + `FieldValue.increment(1)` + مستند `votes/{uid}` يضمن ذرية الزيادة وصوتاً واحداً فقط لكل `uid`.
  - **تجنب أخطاء الفهارس المركّبة (`Composite Indexes`):** الترتيب في Firestore بحقل واحد (`upvotes` تنازلياً) يستخدم الفهرس التلقائي، بينما نكسر التعادل بـ `createdAt` في Dart حتى لا يتعطل العرض الحي بسبب فهرس ناقص في Console.
  - **عزل `FirebaseFirestore` في `data/`:** يبقي الاختبارات سريعة وحتمية بدون اتصال بالإنترنت.
- **نقطة مهمة للطالب:**
  - عند كتابة `FieldValue.serverTimestamp()`، يطلق Firestore لقطة محلية فورية يكون فيها الحقل `null` قبل وصول رد الخادم؛ لذلك يجب دائماً كتابة `(data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()` وإلا سيتوقف التطبيق بـ `TypeError` لحظياً فور إرسال سؤال جديد.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```

---

## الخطوة 05: بناء `PollBloc` المعتمد على الأحداث مع `emit.forEach` و `bloc_concurrency`

- **الدور المسؤول والفرع المقترح:** `State Management Engineer` — فرع مقترح: `feat/step-05-poll-bloc` — رسالة الـ Commit: `feat(step-05): implement event-driven poll bloc with emit.forEach and bloc_concurrency`
- **الهدف:** بناء طبقة إدارة الحالة للغرفة الحية عبر `PollBloc` لإدارة تدفقَي التصويت والأسئلة بأمان ومنع النقرات المزدوجة على عمليات الكتابة، وبناء `RoomEntryCubit` لعمليتي الانضمام والإنشاء، مع تغطية شاملة عبر `bloc_test`.
- **الملفات ودور كل ملف:**
  - `lib/features/poll/presentation/bloc/poll_event.dart`: الأحداث المغلقة (`sealed class PollEvent`) للغرفة: بدء الاستماع، التصويت، إرسال سؤال، الـ Upvote، فتح/إغلاق التصويت، وإعادة المحاولة.
  - `lib/features/poll/presentation/bloc/poll_state.dart`: حالة `PollState` غير القابلة للتعديل (`Equatable`) متضمنة `roomCode` لإعادة المحاولة وكائن `PollActionFeedback` برقم تسلسلي لمنع تكرار `SnackBar`.
  - `lib/features/poll/presentation/bloc/poll_bloc.dart`: يدمج `emit.forEach` لكلا التدفقين مع `onError` دفاعي، ويطبق `restartable()` على `PollRoomStarted` و `droppable()` على `PollVoteSubmitted` و `PollQuestionUpvoteToggled` و `PollQuestionSubmitted` و `PollStatusToggled`.
  - `lib/features/poll/presentation/bloc/room_entry_state.dart` و `room_entry_cubit.dart`: `Cubit` خفيف لعمليات التحقق من كود الغرفة وإنشاء غرفة جديدة قبل الانتقال للشاشة الحية.
  - `lib/core/di/injection_container.dart`: تسجيل `PollBloc` و `RoomEntryCubit` عبر `registerFactory`.
  - `test/features/poll/presentation/poll_bloc_test.dart`: اختبارات `bloc_test` تتحقق من التدفقات الحية، الـ `onError` الدفاعي، إعادة المحاولة، واختبارات عملية لـ `droppable()` ضد النقرات المتكررة.
  - `README.md`: إضافة توثيق الخطوة `05`.
- **السبب المعماري:**
  - **لماذا `Bloc` هنا وليس `Cubit`؟** لأننا نحتاج `Event Transformers` من `bloc_concurrency`: `restartable()` لإلغاء الاشتراكات القديمة تلقائياً عند إعادة المحاولة، و `droppable()` لتجاهل النقرات السريعة المتكررة أثناء تنفيذ المعاملة على Firestore.
  - **لماذا `emit.forEach` بدل `StreamSubscription` يدوي؟** لأنه يربط عمر الاشتراك تلقائياً بدورة حياة الـ `Bloc`، مما يمنع تسريب الذاكرة (`Memory Leaks`) وأخطاء `emit after close`.
  - **رسائل `One-Shot Feedback`:** إعطاء كل إشعار `id` متزايد يسمح لـ `BlocListener` بمقارنة `prev.actionFeedback != curr.actionFeedback` حتى لا يعيد عرض نفس الـ `SnackBar` كلما وصلت لقطة جديدة من Firestore.
- **نقطة مهمة للطالب:**
  - لا تستخدم أبداً `registerLazySingleton` لـ `PollBloc` في `GetIt`؛ يجب تسجيله عبر `registerFactory` حتى تحصل كل جلسة دخول لغرفة على نسخة جديدة وتُغلق اشتراكاتها في Firestore تلقائياً عند الخروج من الشاشة.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```

---

## الخطوة 06: بناء الواجهات المتجاوبة (`Split-View`) والرسوم المتحركة وربط التطبيق

- **الدور المسؤول والفرع المقترح:** `UI / UX Engineer` — فرع مقترح: `feat/step-06-responsive-ui` — رسالة الـ Commit: `feat(step-06): build responsive split-view poll ui animations and app wiring`
- **الهدف:** بناء شاشات الدخول والغرفة الحية بـ `material_ui` فقط، مع جميع حالات الواجهة الأربع (Loading Shimmer، Error + Retry، Empty State، Loaded)، وأشرطة النسب المتحركة، والتجاوب بين الجوال (`< 600px`) والـ Split View على الشاشات الأوسع (`>= 600px`)، وربط تهيئة Firebase في `main.dart` واختبارات الواجهة في `test/widget_test.dart`.
- **الملفات ودور كل ملف:**
  - `lib/features/poll/presentation/widgets/poll_shimmer_view.dart`: هيكل تحميل متحرك (`Skeleton`) بدون أي حزم إضافية.
  - `lib/features/poll/presentation/widgets/poll_error_view.dart`: حالة الخطأ مع زر إعادة محاولة واضح (`Retry`).
  - `lib/features/poll/presentation/widgets/poll_option_tile.dart`: خيار التصويت بشريط نسبة متحرك (`AnimatedFractionallySizedBox`) وأرقام نسبة متحركة (`TweenAnimationBuilder`) ورد فعل لمسي (`HapticFeedback.lightImpact()`).
  - `lib/features/poll/presentation/widgets/poll_section_view.dart`: عرض سؤال التصويت، زر نسخ الكود، شارة الحالة الحية (`AnimatedSwitcher`)، عدّاد الأصوات، ومفتاح فتح/إغلاق التصويت الظاهر لمُنشئ الغرفة فقط (`hostId == currentUid`).
  - `lib/features/poll/presentation/widgets/qa_section_view.dart`: قائمة الأسئلة الحية المرتبة حسب الـ Upvotes، زر الـ Upvote مع `HapticFeedback`، حالة الفراغ (`Empty State`)، وشريط إرسال سؤال جديد مع التحقق.
  - `lib/features/poll/presentation/pages/room_entry_page.dart`: شاشة الانضمام بكود من 6 أحرف أو إنشاء غرفة جديدة (2 إلى 4 خيارات) بعد إتمام المصادقة المجهولة عبر `AuthCubit`.
  - `lib/features/poll/presentation/pages/poll_room_page.dart`: الغرفة الحية باستخدام `ResponsiveLayout` (تبديل `SegmentedButton` + `AnimatedSwitcher` على الجوال، وعرض منقسم جنباً إلى جنب `Split View` بعمودين مستقلَي التمرير على التابلت وسطح المكتب).
  - `lib/main.dart`: تهيئة `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` ثم `di.init()` وتشغيل `QuickPollApp`.
  - `test/widget_test.dart`: اختبارات واجهة تتحقق من المصادقة الصامتة وتخطيط الجوال مقابل الـ Split View بتسجيل `MockAuthRepository` و `MockPollRepository` في `sl` بدون استدعاء `Firebase.initializeApp()`.
  - `README.md`: إضافة توثيق الخطوة `06`.
- **السبب المعماري:**
  - تقسيم الشاشة إلى ويدجت صغيرة معزولة يجعل كود العرض مقروءاً ويحصر إعادة البناء في الجزء المتغير فقط.
  - إعطاء كل عمود في الـ Split View حاوية `Expanded` محدودة الارتفاع مع تمرير مستقل يمنع أخطاء `RenderFlex overflow` عند فتح لوحة المفاتيح أو وجود عشرات الأسئلة.
  - الاعتماد الكامل على `package:material_ui/material_ui.dart` يضمن التوافق الكامل مع Flutter 3.50+.
- **نقطة مهمة للطالب:**
  - في اختبارات الواجهات التي تحتوي على رسوم متحركة لا نهائية مثل `Shimmer` (`controller.repeat()`), لا تستخدم `tester.pumpAndSettle()` لأنها ستعلق حتى انتهاء المهلة؛ استخدم `tester.pump(const Duration(...))` بدلاً منها.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  ```

---

## الخطوة 07: معمل العمل الجماعي (`Branch Protection & حل Merge Conflict`)

- **الدور المسؤول والفرع المقترح:** `Tech Lead / DevOps` + جميع أعضاء الفريق — فرع مقترح: `docs/step-07-conflict-lab` — رسالة الـ Commit: `docs(step-07): add branch protection merge conflict lab and similar project ideas`
- **الهدف:** تدريب الفريق عملياً على حماية فرع `main` عبر **Branch Protection Rules** المرتبطة بـ **CI Level 2 (`flutter test --coverage`)**، وافتعال **Merge Conflict** واقعي في الملف المشترك `lib/core/di/injection_container.dart` ثم حله بطريقة احترافية، وتقديم 3 أفكار مشاريع مشابهة بنفس المعمارية.
- **الملفات ودور كل ملف:**
  - `README.md`: إضافة دليل معمل الـ Merge Conflict خطوة بخطوة و3 أفكار مشاريع `Firestore Realtime` للتدريب والتقييم.
- **السبب المعماري:**
  - حتى في أفضل تطبيق لـ `Feature-First Clean Architecture`، تبقى نقطة التقاء واحدة مشتركة بين أعضاء الفريق هي `lib/core/di/injection_container.dart` (وأحياناً `pubspec.yaml`). التدرب على حل التعارض فيها داخل المعسكر يمنع أخطاء حذف كود الزملاء في المشاريع الحقيقية.

### أولاً: تفعيل حماية الفرع الرئيسي (`Branch Protection` على `main`)

1. افتح مستودع المشروع على GitHub → **Settings** → **Branches** → **Add branch protection rule**.
2. في خانة `Branch name pattern` اكتب: `main`.
3. فعّل الخيارات التالية:
   - **Require a pull request before merging** → **Require approvals** (`1` مراجع على الأقل من الفريق).
   - **Require status checks to pass before merging** → اختر الفحص `Analyze & Run Tests` القادم من `.github/workflows/ci.yml` (**CI Level 2**: `dart format` + `flutter analyze` + `flutter test --coverage`).
   - **Do not allow bypassing the above settings** (حتى لا يدفع أحد مباشرة إلى `main`).
4. احفظ القاعدة (`Create`). الآن أي `PR` يفشل فيه اختبار واحد لن يسمح GitHub بدمجه.

### ثانياً: معمل افتعال وحل `Merge Conflict` في `injection_container.dart`

يعمل طالبان (أو مطوران) بالتوازي من نفس النقطة على `main`:

1. **المطور الأول (`feat/auth-di`):**
   ```bash
   git checkout main && git pull origin main
   git checkout -b feat/auth-di
   ```
   يعدّل في قسم `// Features` داخل `lib/core/di/injection_container.dart` (مثلاً إضافة تعليق توضيحي أو تسجيل خدمة مصادقة إضافية مباشرة تحت `// --- Feature: Auth ---`)، ثم يفحص ويدفع ويفتح `PR #1`:
   ```bash
   dart format . && flutter analyze && flutter test
   git add lib/core/di/injection_container.dart
   git commit -m "feat(di): update auth registration block"
   git push -u origin feat/auth-di
   ```
2. **المطور الثاني (`feat/poll-di`):** يبدأ من نفس `main` **قبل** دمج `PR #1`:
   ```bash
   git checkout main
   git checkout -b feat/poll-di
   ```
   يعدّل نفس الأسطر المجاورة في `lib/core/di/injection_container.dart`، ثم يفحص ويدفع ويفتح `PR #2`.
3. **دمج `PR #1` وظهور التعارض في `PR #2`:**
   - يراجع المطور الثاني `PR #1` ويوافق عليه → ينجح **CI Level 2** → يُدمج `PR #1` في `main`.
   - فور الدمج، سيُظهر GitHub داخل `PR #2` رسالة: `This branch has conflicts that must be resolved` على الملف `lib/core/di/injection_container.dart`.
4. **حل التعارض محلياً بطريقة نظيفة (داخل فرع `feat/poll-di`):**
   ```bash
   git checkout feat/poll-di
   git fetch origin
   git merge origin/main
   ```
   - افتح `lib/core/di/injection_container.dart`؛ ستجد علامات التعارض:
     ```text
     <<<<<<< HEAD
     // تعديل فرع feat/poll-di
     =======
     // تعديل main القادم من feat/auth-di
     >>>>>>> origin/main
     ```
   - احتفظ بكتلتي `Feature: Auth` و `Feature: Poll` معاً بدون حذف عمل زميلك، واحذف العلامات الثلاث (`<<<<<<<` و `=======` و `>>>>>>>`).
   - نفّذ بوابة الجودة كاملة قبل إتمام الـ Merge Commit:
     ```bash
     dart format --output=none --set-exit-if-changed .
     flutter analyze
     flutter test
     git add lib/core/di/injection_container.dart
     git commit -m "chore(di): resolve merge conflict with main"
     git push origin feat/poll-di
     ```
5. **المراجعة والدمج النهائي:** يعيد GitHub تشغيل **CI Level 2** تلقائياً؛ بعد نجاح `flutter test --coverage` وموافقة المراجع (`Peer Code Review`)، يُدمج `PR #2` بأمان.

### ثالثاً: 3 أفكار مشاريع مشابهة لتطبيق نفس المعمارية (`Firestore Realtime`)

| المشروع المقترح | فكرة الاستخدام | هيكل Firestore المقترح | استخدام `bloc_concurrency` |
| :--- | :--- | :--- | :--- |
| **1. اختبار قاعة مباشر (`Live Classroom Quiz` — مثل Kahoot)** | ينشئ المحاضر اختباراً بأسئلة مؤقتة، ويجيب الطلاب فورياً وتظهر لوحة المتصدرين (`Leaderboard`) حية. | `quizzes/{code}` + `questions/{qId}` + `answers/{uid}_{qId}` + `scores/{uid}` مع `Transaction` و `FieldValue.increment(points)`. | `droppable()` لمنع إرسال إجابتين لنفس السؤال، و `restartable()` عند الانتقال للسؤال التالي. |
| **2. متتبّع طابور حي (`Clinic / Bank Live Queue Tracker`)** | يسحب العميل تذكرة إلكترونية ويتابع رقم الدور الحالي والوقت المتوقع فورياً بينما يحرّك الموظف الدور بزر واحد. | `queues/{branchCode}` (`currentTicket`, `lastIssued`, `isOpen`) + `tickets/{uid}` داخل `Transaction` لمنع تكرار نفس الرقم لشخصين. | `droppable()` على زر "العميل التالي" وزر "حجز تذكرة" لمنع تخطي أرقام الطابور. |
| **3. لوحة حضور وتسجيل دخول للفعاليات (`Live Event Check-in Board`)** | يسجّل الحضور دخولهم بكود الجلسة وتظهر إحصائيات الحضور والمقاعد المتبقية لحظياً للمنظمين مع لوحة ملاحظات. | `events/{eventCode}` (`capacity`, `checkedInCount`, `isCheckInOpen`) + `attendees/{uid}` داخل `Transaction` يمنع تجاوز السعة. | `droppable()` على زر تسجيل الحضور و `restartable()` عند التبديل بين جلسات المؤتمر. |

- **نقطة مهمة للطالب:**
  - لا تحل `Merge Conflict` أبداً بالضغط العشوائي على `Accept Current` أو `Accept Incoming` في ملف مشترك مثل `injection_container.dart`؛ دائماً اجمع التعديلين معاً ثم شغّل `flutter analyze` و `flutter test` للتأكد من عدم كسر تسجيل أي اعتمادية.
- **أمر التحقق:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
  git log --oneline
  ```
