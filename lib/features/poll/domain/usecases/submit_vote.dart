import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class SubmitVote extends UseCase<void, SubmitVoteParams> {
  SubmitVote(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, void>> call(SubmitVoteParams params) {
    return repository.submitVote(
      roomCode: params.roomCode,
      optionId: params.optionId,
      uid: params.uid,
    );
  }
}

class SubmitVoteParams extends Equatable {
  const SubmitVoteParams({
    required this.roomCode,
    required this.optionId,
    required this.uid,
  });

  final String roomCode;
  final String optionId;
  final String uid;

  @override
  List<Object?> get props => [roomCode, optionId, uid];
}
