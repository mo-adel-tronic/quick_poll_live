import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/poll_question.dart';

class QaSectionView extends StatefulWidget {
  const QaSectionView({
    super.key,
    required this.questions,
    required this.currentUid,
    required this.isSubmittingQuestion,
    required this.onSubmitQuestion,
    required this.onToggleUpvote,
  });

  final List<PollQuestion> questions;
  final String currentUid;
  final bool isSubmittingQuestion;
  final ValueChanged<String> onSubmitQuestion;
  final ValueChanged<String> onToggleUpvote;

  @override
  State<QaSectionView> createState() => _QaSectionViewState();
}

class _QaSectionViewState extends State<QaSectionView> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final text = _questionController.text.trim();
    widget.onSubmitQuestion(text);
    _questionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Icon(Icons.forum_outlined, color: colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'الأسئلة المباشرة (Q&A)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Badge.count(
                count: widget.questions.length,
                backgroundColor: colorScheme.primaryContainer,
                textColor: colorScheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: widget.questions.isEmpty
                ? _QaEmptyState(key: const ValueKey('qa_empty'))
                : ListView.separated(
                    key: const ValueKey('qa_list'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    itemCount: widget.questions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final question = widget.questions[index];
                      final isUpvoted = question.isUpvotedBy(widget.currentUid);
                      return _QuestionCard(
                        key: ValueKey<String>(question.id),
                        question: question,
                        isUpvoted: isUpvoted,
                        onToggleUpvote: () {
                          HapticFeedback.lightImpact();
                          widget.onToggleUpvote(question.id);
                        },
                      );
                    },
                  ),
          ),
        ),
        const Divider(height: 1),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _questionController,
                      maxLength: 200,
                      maxLines: 2,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onFieldSubmitted: (_) => _handleSubmit(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب سؤالك للمحاضر...',
                        counterText: '',
                        isDense: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 3) {
                          return 'اكتب 3 أحرف على الأقل';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'إرسال السؤال',
                    onPressed: widget.isSubmittingQuestion
                        ? null
                        : _handleSubmit,
                    icon: widget.isSubmittingQuestion
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.question,
    required this.isUpvoted,
    required this.onToggleUpvote,
  });

  final PollQuestion question;
  final bool isUpvoted;
  final VoidCallback onToggleUpvote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(question.text, style: theme.textTheme.bodyLarge),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: onToggleUpvote,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isUpvoted
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isUpvoted
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      size: 16,
                      color: isUpvoted
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${question.upvotes}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isUpvoted
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QaEmptyState extends StatelessWidget {
  const _QaEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.question_answer_outlined,
              size: 48,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text('لا توجد أسئلة بعد', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'اطرح أول سؤال في الحقل بالأسفل ليظهر مباشرة لجميع الحضور.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
