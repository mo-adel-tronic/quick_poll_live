import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class ToggleRoomStatus extends UseCase<void, ToggleRoomStatusParams> {
  ToggleRoomStatus(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, void>> call(ToggleRoomStatusParams params) {
    return repository.setRoomOpen(
      roomCode: params.roomCode,
      isOpen: params.isOpen,
    );
  }
}

class ToggleRoomStatusParams extends Equatable {
  const ToggleRoomStatusParams({required this.roomCode, required this.isOpen});

  final String roomCode;
  final bool isOpen;

  @override
  List<Object?> get props => [roomCode, isOpen];
}
