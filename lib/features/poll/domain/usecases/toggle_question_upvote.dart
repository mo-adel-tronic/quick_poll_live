import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class ToggleQuestionUpvote extends UseCase<void, ToggleQuestionUpvoteParams> {
  ToggleQuestionUpvote(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, void>> call(ToggleQuestionUpvoteParams params) {
    return repository.toggleUpvote(
      roomCode: params.roomCode,
      questionId: params.questionId,
      uid: params.uid,
    );
  }
}

class ToggleQuestionUpvoteParams extends Equatable {
  const ToggleQuestionUpvoteParams({
    required this.roomCode,
    required this.questionId,
    required this.uid,
  });

  final String roomCode;
  final String questionId;
  final String uid;

  @override
  List<Object?> get props => [roomCode, questionId, uid];
}
