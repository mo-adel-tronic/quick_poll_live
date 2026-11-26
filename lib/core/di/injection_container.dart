import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/ensure_signed_in.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/poll/data/datasources/poll_remote_data_source.dart';
import '../../features/poll/data/repositories/poll_repository_impl.dart';
import '../../features/poll/domain/repositories/poll_repository.dart';
import '../../features/poll/domain/usecases/check_room_exists.dart';
import '../../features/poll/domain/usecases/create_poll_room.dart';
import '../../features/poll/domain/usecases/submit_question.dart';
import '../../features/poll/domain/usecases/submit_vote.dart';
import '../../features/poll/domain/usecases/toggle_question_upvote.dart';
import '../../features/poll/domain/usecases/toggle_room_status.dart';
import '../../features/poll/domain/usecases/watch_poll_questions.dart';
import '../../features/poll/domain/usecases/watch_poll_room.dart';
import '../../features/poll/presentation/bloc/poll_bloc.dart';
import '../../features/poll/presentation/bloc/room_entry_cubit.dart';
import '../network/dio_client.dart';

/// Global Service Locator instance shared across the application.
final GetIt sl = GetIt.instance;

/// Initializes all core services and feature dependency graphs.
///
/// Must be awaited in `main()` before `runApp(...)`.
Future<void> init({String baseUrl = ''}) async {
  // ===========================================================================
  // Features — Shared DI file is a common team merge-conflict hotspot; keep
  // each feature in its own delimited block below.
  // ===========================================================================

  // --- Feature: Auth ---
  if (!sl.isRegistered<AuthCubit>()) {
    sl.registerFactory<AuthCubit>(() => AuthCubit(ensureSignedIn: sl()));
  }
  if (!sl.isRegistered<EnsureSignedIn>()) {
    sl.registerLazySingleton<EnsureSignedIn>(() => EnsureSignedIn(sl()));
  }
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl()),
    );
  }
  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
    );
  }

  // --- Feature: Poll ---
  if (!sl.isRegistered<PollBloc>()) {
    sl.registerFactory<PollBloc>(
      () => PollBloc(
        watchPollRoom: sl(),
        watchPollQuestions: sl(),
        submitVote: sl(),
        submitQuestion: sl(),
        toggleQuestionUpvote: sl(),
        toggleRoomStatus: sl(),
      ),
    );
  }
  if (!sl.isRegistered<RoomEntryCubit>()) {
    sl.registerFactory<RoomEntryCubit>(
      () => RoomEntryCubit(checkRoomExists: sl(), createPollRoom: sl()),
    );
  }
  if (!sl.isRegistered<CreatePollRoom>()) {
    sl.registerLazySingleton<CreatePollRoom>(() => CreatePollRoom(sl()));
  }
  if (!sl.isRegistered<CheckRoomExists>()) {
    sl.registerLazySingleton<CheckRoomExists>(() => CheckRoomExists(sl()));
  }
  if (!sl.isRegistered<WatchPollRoom>()) {
    sl.registerLazySingleton<WatchPollRoom>(() => WatchPollRoom(sl()));
  }
  if (!sl.isRegistered<WatchPollQuestions>()) {
    sl.registerLazySingleton<WatchPollQuestions>(
      () => WatchPollQuestions(sl()),
    );
  }
  if (!sl.isRegistered<SubmitVote>()) {
    sl.registerLazySingleton<SubmitVote>(() => SubmitVote(sl()));
  }
  if (!sl.isRegistered<SubmitQuestion>()) {
    sl.registerLazySingleton<SubmitQuestion>(() => SubmitQuestion(sl()));
  }
  if (!sl.isRegistered<ToggleQuestionUpvote>()) {
    sl.registerLazySingleton<ToggleQuestionUpvote>(
      () => ToggleQuestionUpvote(sl()),
    );
  }
  if (!sl.isRegistered<ToggleRoomStatus>()) {
    sl.registerLazySingleton<ToggleRoomStatus>(() => ToggleRoomStatus(sl()));
  }
  if (!sl.isRegistered<PollRepository>()) {
    sl.registerLazySingleton<PollRepository>(
      () => PollRepositoryImpl(remoteDataSource: sl()),
    );
  }
  if (!sl.isRegistered<PollRemoteDataSource>()) {
    sl.registerLazySingleton<PollRemoteDataSource>(
      () => PollRemoteDataSourceImpl(firestore: sl()),
    );
  }

  // ===========================================================================
  // Core
  // ===========================================================================
  if (!sl.isRegistered<DioClient>()) {
    sl.registerLazySingleton<DioClient>(() => DioClient(baseUrl: baseUrl));
  }

  // ===========================================================================
  // External
  // ===========================================================================
  // Lazy registration keeps Firebase SDKs untouched during unit/widget tests
  // that pre-register mocked repositories before calling init().
  if (!sl.isRegistered<FirebaseAuth>()) {
    sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  }
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }
}
