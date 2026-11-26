import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../bloc/room_entry_cubit.dart';
import '../bloc/room_entry_state.dart';
import '../widgets/poll_error_view.dart';
import '../widgets/poll_shimmer_view.dart';
import 'poll_room_page.dart';

enum _EntryMode { join, create }

class RoomEntryPage extends StatelessWidget {
  const RoomEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RoomEntryCubit>(
      create: (_) => sl<RoomEntryCubit>(),
      child: const _RoomEntryView(),
    );
  }
}

class _RoomEntryView extends StatefulWidget {
  const _RoomEntryView();

  @override
  State<_RoomEntryView> createState() => _RoomEntryViewState();
}

class _RoomEntryViewState extends State<_RoomEntryView> {
  _EntryMode _mode = _EntryMode.join;
  final _joinFormKey = GlobalKey<FormState>();
  final _createFormKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    _codeController.dispose();
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOptionField() {
    if (_optionControllers.length >= 4) return;
    setState(() => _optionControllers.add(TextEditingController()));
  }

  void _removeOptionField(int index) {
    if (_optionControllers.length <= 2) return;
    final removed = _optionControllers.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  void _submitJoin() {
    if (!(_joinFormKey.currentState?.validate() ?? false)) return;
    context.read<RoomEntryCubit>().joinRoom(_codeController.text);
  }

  void _submitCreate(String uid) {
    if (!(_createFormKey.currentState?.validate() ?? false)) return;
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList(growable: false);

    context.read<RoomEntryCubit>().createRoom(
      hostId: uid,
      question: _questionController.text.trim(),
      optionLabels: options,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QuickPoll & Live Q&A')),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          return switch (authState) {
            AuthInitial() || AuthLoading() => const PollShimmerView(),
            AuthError(:final message) => PollErrorView(
              message: message,
              onRetry: () => context.read<AuthCubit>().signInAnonymously(),
            ),
            AuthAuthenticated(:final user) =>
              BlocConsumer<RoomEntryCubit, RoomEntryState>(
                listener: (context, entryState) {
                  if (entryState is RoomEntryError) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(entryState.message),
                          backgroundColor: Theme.of(context).colorScheme.error,
                        ),
                      );
                  } else if (entryState is RoomEntryReady) {
                    final code = entryState.roomCode;
                    context.read<RoomEntryCubit>().reset();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            PollRoomPage(roomCode: code, currentUid: user.uid),
                      ),
                    );
                  }
                },
                builder: (context, entryState) {
                  final isBusy = entryState is RoomEntryLoading;

                  Widget buildJoinCard() => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _joinFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'الانضمام إلى غرفة',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'أدخل كود الغرفة المكوّن من 6 أحرف للمشاركة الفورية.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _codeController,
                              maxLength: 6,
                              textCapitalization: TextCapitalization.characters,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp('[A-Za-z0-9]'),
                                ),
                                _UpperCaseFormatter(),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'كود الغرفة (مثال: FLUT26)',
                                prefixIcon: Icon(Icons.tag_rounded),
                              ),
                              validator: (value) {
                                final cleaned = value?.trim() ?? '';
                                if (cleaned.length != 6) {
                                  return 'يجب إدخال 6 أحرف أو أرقام';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: isBusy ? null : _submitJoin,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('دخول الغرفة'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  Widget buildCreateCard() => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _createFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'إنشاء غرفة تصويت جديدة',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'أنشئ سؤالاً مع 2 إلى 4 خيارات وسيُولد كود غرفة فوري.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _questionController,
                              decoration: const InputDecoration(
                                labelText: 'سؤال التصويت',
                                prefixIcon: Icon(Icons.help_outline_rounded),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 4) {
                                  return 'اكتب سؤالاً واضحاً (4 أحرف على الأقل)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            for (
                              var i = 0;
                              i < _optionControllers.length;
                              i++
                            ) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _optionControllers[i],
                                      decoration: InputDecoration(
                                        labelText: 'الخيار ${i + 1}',
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'أدخل نص الخيار';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  if (_optionControllers.length > 2) ...[
                                    const SizedBox(width: 6),
                                    IconButton(
                                      tooltip: 'حذف الخيار',
                                      onPressed: isBusy
                                          ? null
                                          : () => _removeOptionField(i),
                                      icon: const Icon(
                                        Icons.remove_circle_outline_rounded,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (_optionControllers.length < 4)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: isBusy ? null : _addOptionField,
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('إضافة خيار'),
                                ),
                              ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: isBusy
                                  ? null
                                  : () => _submitCreate(user.uid),
                              icon: const Icon(Icons.rocket_launch_outlined),
                              label: const Text('إنشاء الغرفة وبدء التصويت'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  return ResponsiveLayout(
                    mobile: (context) => SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isBusy) ...[
                            const LinearProgressIndicator(),
                            const SizedBox(height: 12),
                          ],
                          SegmentedButton<_EntryMode>(
                            segments: const [
                              ButtonSegment<_EntryMode>(
                                value: _EntryMode.join,
                                icon: Icon(Icons.login_rounded),
                                label: Text('انضمام'),
                              ),
                              ButtonSegment<_EntryMode>(
                                value: _EntryMode.create,
                                icon: Icon(Icons.add_box_outlined),
                                label: Text('إنشاء غرفة'),
                              ),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (selection) {
                              setState(() => _mode = selection.first);
                            },
                          ),
                          const SizedBox(height: 16),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: _mode == _EntryMode.join
                                ? KeyedSubtree(
                                    key: const ValueKey('entry_join'),
                                    child: buildJoinCard(),
                                  )
                                : KeyedSubtree(
                                    key: const ValueKey('entry_create'),
                                    child: buildCreateCard(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    tablet: (context) => SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1000),
                          child: Column(
                            children: [
                              if (isBusy) ...[
                                const LinearProgressIndicator(),
                                const SizedBox(height: 16),
                              ],
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: buildJoinCard()),
                                  const SizedBox(width: 20),
                                  Expanded(child: buildCreateCard()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
