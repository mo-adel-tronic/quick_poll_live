import 'package:material_ui/material_ui.dart';

/// Zero-dependency skeleton placeholder for loading states across screens.
class PollShimmerView extends StatefulWidget {
  const PollShimmerView({super.key});

  @override
  State<PollShimmerView> createState() => _PollShimmerViewState();
}

class _PollShimmerViewState extends State<PollShimmerView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final barColor = Color.lerp(
          colorScheme.surfaceContainerHighest,
          colorScheme.surfaceContainerLow,
          _controller.value,
        )!;

        Widget box({
          double? width,
          required double height,
          double radius = 12,
        }) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(radius),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      box(width: 110, height: 32, radius: 16),
                      const SizedBox(width: 12),
                      box(width: 84, height: 32, radius: 16),
                    ],
                  ),
                  const SizedBox(height: 20),
                  box(height: 28),
                  const SizedBox(height: 10),
                  box(width: 240, height: 22),
                  const SizedBox(height: 24),
                  box(height: 60),
                  const SizedBox(height: 12),
                  box(height: 60),
                  const SizedBox(height: 12),
                  box(height: 60),
                  const SizedBox(height: 28),
                  box(width: 160, height: 22),
                  const SizedBox(height: 12),
                  box(height: 76),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
