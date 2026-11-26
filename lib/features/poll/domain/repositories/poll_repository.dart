import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/poll_question.dart';
import '../entities/poll_room.dart';

/// Pure Dart contract decoupling poll business rules from Cloud Firestore.
abstract class PollRepository {
  Future<Either<Failure, String>> createRoom({
    required String hostId,
    required String question,
    required List<String> optionLabels,
  });

  Future<Either<Failure, bool>> roomExists(String roomCode);

  Stream<Either<Failure, PollRoom>> watchRoom({
    required String roomCode,
    required String uid,
  });

  Stream<Either<Failure, List<PollQuestion>>> watchQuestions(String roomCode);

  Future<Either<Failure, void>> submitVote({
    required String roomCode,
    required String optionId,
    required String uid,
  });

  Future<Either<Failure, void>> submitQuestion({
    required String roomCode,
    required String text,
    required String authorId,
  });

  Future<Either<Failure, void>> toggleUpvote({
    required String roomCode,
    required String questionId,
    required String uid,
  });

  Future<Either<Failure, void>> setRoomOpen({
    required String roomCode,
    required bool isOpen,
  });
}
