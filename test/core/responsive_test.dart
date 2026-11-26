import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_clean_starter/core/utils/responsive.dart';

void main() {
  group('Responsive width breakpoints', () {
    test('classifies widths strictly below 600 as mobile', () {
      expect(Responsive.isMobileWidth(0), isTrue);
      expect(Responsive.isMobileWidth(375), isTrue);
      expect(Responsive.isMobileWidth(599.9), isTrue);
      expect(Responsive.isMobileWidth(600), isFalse);
      expect(Responsive.screenTypeForWidth(599), DeviceScreenType.mobile);
    });

    test('classifies widths from 600 up to 1023.9 as tablet', () {
      expect(Responsive.isTabletWidth(599.9), isFalse);
      expect(Responsive.isTabletWidth(600), isTrue);
      expect(Responsive.isTabletWidth(800), isTrue);
      expect(Responsive.isTabletWidth(1023.9), isTrue);
      expect(Responsive.isTabletWidth(1024), isFalse);
      expect(Responsive.screenTypeForWidth(600), DeviceScreenType.tablet);
      expect(Responsive.screenTypeForWidth(1023), DeviceScreenType.tablet);
    });

    test('classifies widths 1024 and above as desktop', () {
      expect(Responsive.isDesktopWidth(1023.9), isFalse);
      expect(Responsive.isDesktopWidth(1024), isTrue);
      expect(Responsive.isDesktopWidth(1440), isTrue);
      expect(Responsive.screenTypeForWidth(1024), DeviceScreenType.desktop);
    });
  });

  group('Responsive BuildContext helpers', () {
    Future<void> pumpWithSize(
      WidgetTester tester,
      Size size,
      Widget child,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: child));
    }

    testWidgets('detects mobile screen via MediaQuery', (tester) async {
      late bool isMobile;
      late bool isTablet;
      late bool isDesktop;
      late DeviceScreenType screenType;

      await pumpWithSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) {
            isMobile = Responsive.isMobile(context);
            isTablet = Responsive.isTablet(context);
            isDesktop = Responsive.isDesktop(context);
            screenType = Responsive.screenType(context);
            return const SizedBox.shrink();
          },
        ),
      );

      expect(isMobile, isTrue);
      expect(isTablet, isFalse);
      expect(isDesktop, isFalse);
      expect(screenType, DeviceScreenType.mobile);
    });

    testWidgets('detects tablet screen via MediaQuery', (tester) async {
      late bool isTablet;
      late DeviceScreenType screenType;

      await pumpWithSize(
        tester,
        const Size(768, 1024),
        Builder(
          builder: (context) {
            isTablet = Responsive.isTablet(context);
            screenType = Responsive.screenType(context);
            return const SizedBox.shrink();
          },
        ),
      );

      expect(isTablet, isTrue);
      expect(screenType, DeviceScreenType.tablet);
    });

    testWidgets('detects desktop screen via MediaQuery', (tester) async {
      late bool isDesktop;
      late DeviceScreenType screenType;

      await pumpWithSize(
        tester,
        const Size(1280, 800),
        Builder(
          builder: (context) {
            isDesktop = Responsive.isDesktop(context);
            screenType = Responsive.screenType(context);
            return const SizedBox.shrink();
          },
        ),
      );

      expect(isDesktop, isTrue);
      expect(screenType, DeviceScreenType.desktop);
    });
  });

  group('ResponsiveLayout widget', () {
    Future<void> pumpLayout(
      WidgetTester tester, {
      required double width,
      required Widget layout,
    }) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: layout));
    }

    testWidgets('renders mobile, tablet, and desktop builders by width', (
      tester,
    ) async {
      final layout = ResponsiveLayout(
        mobile: (_) => const Text('mobile-view'),
        tablet: (_) => const Text('tablet-view'),
        desktop: (_) => const Text('desktop-view'),
      );

      await pumpLayout(tester, width: 400, layout: layout);
      expect(find.text('mobile-view'), findsOneWidget);

      await pumpLayout(tester, width: 700, layout: layout);
      expect(find.text('tablet-view'), findsOneWidget);

      await pumpLayout(tester, width: 1200, layout: layout);
      expect(find.text('desktop-view'), findsOneWidget);
    });

    testWidgets('falls back cleanly when optional builders are omitted', (
      tester,
    ) async {
      final desktopFallsBackToTablet = ResponsiveLayout(
        mobile: (_) => const Text('mobile-view'),
        tablet: (_) => const Text('tablet-view'),
      );

      await pumpLayout(tester, width: 1200, layout: desktopFallsBackToTablet);
      expect(find.text('tablet-view'), findsOneWidget);

      final allFallBackToMobile = ResponsiveLayout(
        mobile: (_) => const Text('mobile-only'),
      );

      await pumpLayout(tester, width: 800, layout: allFallBackToMobile);
      expect(find.text('mobile-only'), findsOneWidget);

      await pumpLayout(tester, width: 1200, layout: allFallBackToMobile);
      expect(find.text('mobile-only'), findsOneWidget);
    });
  });
}
