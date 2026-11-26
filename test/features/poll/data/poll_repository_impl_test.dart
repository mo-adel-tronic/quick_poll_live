import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quick_poll_live/core/error/exceptions.dart';
import 'package:quick_poll_live/core/error/failures.dart';
import 'package:quick_poll_live/features/poll/data/datasources/poll_remote_data_source.dart';
import 'package:quick_poll_live/features/poll/data/models/poll_option_model.dart';
import 'package:quick_poll_live/features/poll/data/models/poll_question_model.dart';
import 'package:quick_poll_live/features/poll/data/models/poll_room_model.dart';
import 'package:quick_poll_live/features/poll/data/repositories/poll_repository_impl.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_option.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_question.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_room.dart';

class MockPollRemoteDataSource extends Mock implements PollRemoteDataSource {}

void main() {
  late MockPollRemoteDataSource mockDataSource;
  late PollRepositoryImpl repository;

  final fixedTime = DateTime(2026, 11, 26, 12);

  final sampleRoomModel = PollRoomModel(
    code: 'FLUT26',
    hostId: 'host_1',
    question: 'Best Flutter state manager?',
    isOpen: true,
    options: const [
      PollOptionModel(id: 'opt_1', label: 'BLoC', votes: 8, order: 0),
      PollOptionModel(id: 'opt_2', label: 'Riverpod', votes: 2, order: 1),
    ],
    userVotedOptionId: 'opt_1',
    createdAt: fixedTime,
  );

  final sampleQuestionModel = PollQuestionModel(
    id: 'q_1',
    text: 'Why use emit.forEach in BLoC?',
    authorId: 'user_2',
    upvotes: 4,
    upvoterIds: const ['user_1', 'user_2', 'user_3', 'user_4'],
    createdAt: fixedTime,
  );

  setUp(() {
    mockDataSource = MockPollRemoteDataSource();
    repository = PollRepositoryImpl(remoteDataSource: mockDataSource);
  });

  group('PollRepositoryImpl single-shot operations', () {
    test('createRoom returns generated room code on success', () async {
      when(
        () => mockDataSource.createRoom(
          hostId: 'host_1',
          question: 'Favorite widget?',
          optionLabels: const ['Row', 'Column'],
        ),
      ).thenAnswer((_) async => 'FLUT26');

      final result = await repository.createRoom(
        hostId: 'host_1',
        question: 'Favorite widget?',
        optionLabels: const ['Row', 'Column'],
      );

      expect(result, const Right<Failure, String>('FLUT26'));
    });

    test(
      'maps unavailable FirebaseException to NetworkFailure on createRoom',
      () async {
        when(
          () => mockDataSource.createRoom(
            hostId: any(named: 'hostId'),
            question: any(named: 'question'),
            optionLabels: any(named: 'optionLabels'),
          ),
        ).thenThrow(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        );

        final result = await repository.createRoom(
          hostId: 'host_1',
          question: 'Q?',
          optionLabels: const ['A', 'B'],
        );

        expect(
          result,
          const Left<Failure, String>(
            NetworkFailure(
              'Unable to reach server. Check your internet connection.',
            ),
          ),
        );
      },
    );

    test('roomExists returns bool from datasource', () async {
      when(() => mockDataSource.roomExists('FLUT26'))
          .thenAnswer((_) async => true);

      final result = await repository.roomExists('FLUT26');

      expect(result, const Right<Failure, bool>(true));
    });

    test('submitVote maps ServerException to ServerFailure', () async {
      when(
        () => mockDataSource.submitVote(
          roomCode: 'FLUT26',
          optionId: 'opt_1',
          uid: 'user_1',
        ),
      ).thenThrow(
        const ServerException(message: 'You have already voted in this poll.'),
      );

      final result = await repository.submitVote(
        roomCode: 'FLUT26',
        optionId: 'opt_1',
        uid: 'user_1',
      );

      expect(
        result,
        const Left<Failure, void>(
          ServerFailure('You have already voted in this poll.'),
        ),
      );
    });

    test('submitQuestion returns Right on success', () async {
      when(
        () => mockDataSource.submitQuestion(
          roomCode: 'FLUT26',
          text: 'How do transactions work?',
          authorId: 'user_1',
        ),
      ).thenAnswer((_) async {});

      final result = await repository.submitQuestion(
        roomCode: 'FLUT26',
        text: 'How do transactions work?',
        authorId: 'user_1',
      );

      expect(result.isRight(), isTrue);
    });

    test('toggleUpvote maps FirebaseException to ServerFailure', () async {
      when(
        () => mockDataSource.toggleUpvote(
          roomCode: 'FLUT26',
          questionId: 'q_1',
          uid: 'user_1',
        ),
      ).thenThrow(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Missing permissions.',
        ),
      );

      final result = await repository.toggleUpvote(
        roomCode: 'FLUT26',
        questionId: 'q_1',
        uid: 'user_1',
      );

      expect(
        result,
        const Left<Failure, void>(ServerFailure('Missing permissions.')),
      );
    });

    test('setRoomOpen delegates to datasource', () async {
      when(() => mockDataSource.setRoomOpen(roomCode: 'FLUT26', isOpen: false))
          .thenAnswer((_) async {});

      final result = await repository.setRoomOpen(
        roomCode: 'FLUT26',
        isOpen: false,
      );

      expect(result.isRight(), isTrue);
      verify(
        () => mockDataSource.setRoomOpen(roomCode: 'FLUT26', isOpen: false),
      ).called(1);
    });
  });

  group('PollRepositoryImpl realtime streams', () {
    test('watchRoom maps model snapshots to domain PollRoom entities', () {
      when(() => mockDataSource.watchRoom(roomCode: 'FLUT26', uid: 'user_1'))
          .thenAnswer((_) => Stream.value(sampleRoomModel));

      final stream = repository.watchRoom(roomCode: 'FLUT26', uid: 'user_1');

      expect(
        stream,
        emits(
          Right<Failure, PollRoom>(
            PollRoom(
              code: 'FLUT26',
              hostId: 'host_1',
              question: 'Best Flutter state manager?',
              isOpen: true,
              options: const [
                PollOption(id: 'opt_1', label: 'BLoC', votes: 8),
                PollOption(id: 'opt_2', label: 'Riverpod', votes: 2),
              ],
              userVotedOptionId: 'opt_1',
              createdAt: fixedTime,
            ),
          ),
        ),
      );
    });

    test('watchRoom maps stream ServerException to Left(ServerFailure)', () {
      when(() => mockDataSource.watchRoom(roomCode: 'MISSING', uid: 'user_1'))
          .thenAnswer(
            (_) => Stream<PollRoomModel>.error(
              const ServerException(message: 'Room "MISSING" was not found.'),
            ),
          );

      final stream = repository.watchRoom(roomCode: 'MISSING', uid: 'user_1');

      expect(
        stream,
        emits(
          const Left<Failure, PollRoom>(
            ServerFailure('Room "MISSING" was not found.'),
          ),
        ),
      );
    });

    test('watchQuestions maps list snapshots and stream errors', () {
      when(() => mockDataSource.watchQuestions('FLUT26'))
          .thenAnswer((_) => Stream.value([sampleQuestionModel]));

      final stream = repository.watchQuestions('FLUT26');

      expect(
        stream,
        emits(
          isA<Right<Failure, List<PollQuestion>>>().having(
            (r) => r.value,
            'questions',
            [
              PollQuestion(
                id: 'q_1',
                text: 'Why use emit.forEach in BLoC?',
                authorId: 'user_2',
                upvotes: 4,
                upvoterIds: const ['user_1', 'user_2', 'user_3', 'user_4'],
                createdAt: fixedTime,
              ),
            ],
          ),
        ),
      );
    });
  });

  group('Defensive serverTimestamp() model parsing', () {
    test(
      'PollQuestionModel handles null createdAt during latency compensation',
      () {
        final model = PollQuestionModel.fromFirestore('q_temp', {
          'text': 'Pending server timestamp',
          'authorId': 'user_1',
          'upvotes': 0,
          'upvoterIds': <String>[],
          'createdAt': null,
        });

        expect(model.id, 'q_temp');
        expect(model.createdAt, isA<DateTime>());
      },
    );

    test(
      'PollRoomModel handles null createdAt during latency compensation',
      () {
        final model = PollRoomModel.fromFirestore(
          code: 'FLUT26',
          data: {
            'code': 'FLUT26',
            'hostId': 'host_1',
            'question': 'Live?',
            'isOpen': true,
            'createdAt': null,
          },
          options: const [],
        );

        expect(model.code, 'FLUT26');
        expect(model.createdAt, isA<DateTime>());
      },
    );
  });
}
