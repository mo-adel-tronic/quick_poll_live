import 'package:flutter_test/flutter_test.dart';

import 'package:quick_poll_live/core/di/injection_container.dart' as di;
import 'package:quick_poll_live/main.dart';

void main() {
  setUp(() async {
    await di.sl.reset();
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  testWidgets('StarterApp renders template readiness confirmation screen', (
    tester,
  ) async {
    await tester.pumpWidget(const StarterApp());

    expect(find.text('Flutter Clean Starter'), findsOneWidget);
    expect(find.text('Clean Architecture Template Ready'), findsOneWidget);
  });
}
