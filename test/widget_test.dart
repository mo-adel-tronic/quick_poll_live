import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quick_poll_live/core/di/injection_container.dart' as di;
import 'package:quick_poll_live/core/error/failures.dart';
import 'package:quick_poll_live/features/auth/domain/entities/auth_user.dart';
import 'package:quick_poll_live/features/auth/domain/repositories/auth_repository.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_option.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_question.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_room.dart';
import 'package:quick_poll_live/features/poll/domain/repositories/poll_repository.dart';
import 'package:quick_poll_live/features/poll/presentation/pages/poll_room_page.dart';
import 'package:quick_poll_live/main.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockPollRepository extends Mock implements PollRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockPollRepository mockPollRepository;

  final sampleRoom = PollRoom(
    code: 'FLUT26',
    hostId: 'host_1',
    question: 'Which Flutter feature excites you most?',
    isOpen: true,
    options: const [
      PollOption(id: 'opt_1', label: 'BLoC Concurrency', votes: 6),
      PollOption(id: 'opt_2', label: 'Firestore Realtime', votes: 4),
    ],
    createdAt: DateTime(2026, 11, 26, 15),
  );

  final sampleQuestions = [
    PollQuestion(
      id: 'q_1',
      text: 'Can we share this room code with the class?',
      authorId: 'student_2',
      upvotes: 3,
      upvoterIds: const ['student_2'],
      createdAt: DateTime(2026, 11, 26, 15, 1),
    ),
  ];

  setUp(() async {
    await di.sl.reset();
    mockAuthRepository = MockAuthRepository();
    mockPollRepository = MockPollRepository();

    when(() => mockAuthRepository.ensureSignedIn()).thenAnswer(
      (_) async => const Right<Failure, AuthUser>(AuthUser(uid: 'student_1')),
    );
    when(
      () => mockPollRepository.watchRoom(roomCode: 'FLUT26', uid: 'student_1'),
    ).thenAnswer((_) => Stream.value(Right<Failure, PollRoom>(sampleRoom)));
    when(() => mockPollRepository.watchQuestions('FLUT26')).thenAnswer(
      (_) => Stream.value(Right<Failure, List<PollQuestion>>(sampleQuestions)),
    );

    // Pre-register mocked repositories before di.init() so CI tests never call Firebase.initializeApp().
    di.sl.registerLazySingleton<AuthRepository>(() => mockAuthRepository);
    di.sl.registerLazySingleton<PollRepository>(() => mockPollRepository);
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  testWidgets('QuickPollApp authenticates silently and renders RoomEntryPage', (
    tester,
  ) async {
    await tester.pumpWidget(const QuickPollApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('QuickPoll & Live Q&A'), findsOneWidget);
    expect(find.text('الانضمام إلى غرفة'), findsOneWidget);
  });

  testWidgets('PollRoomPage renders compact tab switcher on mobile (< 600px)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: PollRoomPage(roomCode: 'FLUT26', currentUid: 'student_1'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Which Flutter feature excites you most?'),
      findsOneWidget,
    );
    expect(find.text('التصويت (Poll)'), findsOneWidget);
    expect(find.text('الأسئلة (1)'), findsOneWidget);

    await tester.tap(find.text('الأسئلة (1)'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Can we share this room code with the class?'),
      findsOneWidget,
    );
  });

  testWidgets(
    'PollRoomPage renders side-by-side Split View on tablet/desktop (>= 600px)',
    (tester) async {
      tester.view.physicalSize = const Size(1024, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: PollRoomPage(roomCode: 'FLUT26', currentUid: 'student_1'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.text('Which Flutter feature excites you most?'),
        findsOneWidget,
      );
      expect(
        find.text('Can we share this room code with the class?'),
        findsOneWidget,
      );
      expect(find.text('التصويت (Poll)'), findsNothing);
    },
  );
}
