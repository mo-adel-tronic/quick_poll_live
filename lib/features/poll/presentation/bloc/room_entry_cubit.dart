import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/check_room_exists.dart';
import '../../domain/usecases/create_poll_room.dart';
import 'room_entry_state.dart';

/// Cubit suffices for one-shot Join/Create submissions before entering the live stream room.
class RoomEntryCubit extends Cubit<RoomEntryState> {
  RoomEntryCubit({required this.checkRoomExists, required this.createPollRoom})
    : super(const RoomEntryInitial());

  final CheckRoomExists checkRoomExists;
  final CreatePollRoom createPollRoom;

  Future<void> joinRoom(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.length != 6) {
      emit(const RoomEntryError('Room code must be 6 characters.'));
      return;
    }

    emit(const RoomEntryLoading());
    final result = await checkRoomExists(CheckRoomExistsParams(roomCode: code));
    result.fold((failure) => emit(RoomEntryError(failure.message)), (exists) {
      if (exists) {
        emit(RoomEntryReady(roomCode: code));
      } else {
        emit(RoomEntryError('No room found with code "$code".'));
      }
    });
  }

  Future<void> createRoom({
    required String hostId,
    required String question,
    required List<String> optionLabels,
  }) async {
    emit(const RoomEntryLoading());
    final result = await createPollRoom(
      CreatePollRoomParams(
        hostId: hostId,
        question: question,
        optionLabels: optionLabels,
      ),
    );
    result.fold(
      (failure) => emit(RoomEntryError(failure.message)),
      (code) => emit(RoomEntryReady(roomCode: code)),
    );
  }

  void reset() => emit(const RoomEntryInitial());
}
