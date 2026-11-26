import 'package:equatable/equatable.dart';

import 'poll_option.dart';

/// Pure Dart aggregate holding poll metadata, live vote counts, and the current user's vote.
class PollRoom extends Equatable {
  const PollRoom({
    required this.code,
    required this.hostId,
    required this.question,
    required this.isOpen,
    required this.options,
    this.userVotedOptionId,
    this.createdAt,
  });

  final String code;
  final String hostId;
  final String question;
  final bool isOpen;
  final List<PollOption> options;
  final String? userVotedOptionId;
  final DateTime? createdAt;

  int get totalVotes => options.fold(0, (sum, option) => sum + option.votes);

  bool get hasVoted => userVotedOptionId != null;

  bool isHost(String uid) => hostId == uid;

  /// Returns a 0.0..1.0 ratio for progress bar sizing, safely avoiding division by zero.
  double fractionFor(String optionId) {
    final total = totalVotes;
    if (total == 0) return 0;
    for (final option in options) {
      if (option.id == optionId) {
        return (option.votes / total).clamp(0.0, 1.0);
      }
    }
    return 0;
  }

  /// Returns a 0.0..100.0 percentage value for numeric display and animations.
  double percentageFor(String optionId) => fractionFor(optionId) * 100;

  @override
  List<Object?> get props => [
    code,
    hostId,
    question,
    isOpen,
    options,
    userVotedOptionId,
    createdAt,
  ];
}
