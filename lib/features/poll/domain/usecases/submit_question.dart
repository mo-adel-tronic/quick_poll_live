import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class SubmitQuestion extends UseCase<void, SubmitQuestionParams> {
  SubmitQuestion(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, void>> call(SubmitQuestionParams params) {
    return repository.submitQuestion(
      roomCode: params.roomCode,
      text: params.text,
      authorId: params.authorId,
    );
  }
}

class SubmitQuestionParams extends Equatable {
  const SubmitQuestionParams({
    required this.roomCode,
    required this.text,
    required this.authorId,
  });

  final String roomCode;
  final String text;
  final String authorId;

  @override
  List<Object?> get props => [roomCode, text, authorId];
}
