import 'package:equatable/equatable.dart';

sealed class RoomEntryState extends Equatable {
  const RoomEntryState();

  @override
  List<Object?> get props => [];
}

final class RoomEntryInitial extends RoomEntryState {
  const RoomEntryInitial();
}

final class RoomEntryLoading extends RoomEntryState {
  const RoomEntryLoading();
}

final class RoomEntryReady extends RoomEntryState {
  const RoomEntryReady({required this.roomCode});

  final String roomCode;

  @override
  List<Object?> get props => [roomCode];
}

final class RoomEntryError extends RoomEntryState {
  const RoomEntryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
