import '../../domain/entities/poll_option.dart';

class PollOptionModel extends PollOption {
  const PollOptionModel({
    required super.id,
    required super.label,
    required super.votes,
    this.order = 0,
  });

  final int order;

  factory PollOptionModel.fromFirestore(String id, Map<String, dynamic> data) {
    return PollOptionModel(
      id: (data['id'] as String?) ?? id,
      label: (data['label'] as String?) ?? '',
      votes: (data['votes'] as num?)?.toInt() ?? 0,
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'label': label, 'votes': votes, 'order': order};
  }

  PollOption toEntity() => PollOption(id: id, label: label, votes: votes);

  @override
  List<Object?> get props => [id, label, votes, order];
}
