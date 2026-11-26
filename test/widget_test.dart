import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_clean_starter/core/di/injection_container.dart' as di;
import 'package:flutter_clean_starter/main.dart';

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
