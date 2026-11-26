import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class CheckRoomExists extends UseCase<bool, CheckRoomExistsParams> {
  CheckRoomExists(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, bool>> call(CheckRoomExistsParams params) {
    return repository.roomExists(params.roomCode);
  }
}

class CheckRoomExistsParams extends Equatable {
  const CheckRoomExistsParams({required this.roomCode});

  final String roomCode;

  @override
  List<Object?> get props => [roomCode];
}
