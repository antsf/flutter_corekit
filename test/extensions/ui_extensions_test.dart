import 'package:antsf_flutter_corekit/src/extensions/ui_ext.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Mock data for MediaQuery
  const double mockWidth = 450.0;
  const double mockHeight = 800.0;
  const double mockPixelRatio = 3.0;
  const EdgeInsets mockPadding =
      EdgeInsets.fromLTRB(10.0, 44.0, 10.0, 34.0); // top=44, bottom=34
  const EdgeInsets mockViewInsets =
      EdgeInsets.only(bottom: 300.0); // keyboard visible
  const TextScaler mockTextScaler = TextScaler.linear(1.2);

  Widget createTestWidget({
    required Widget Function(BuildContext) child,
    Size size = const Size(mockWidth, mockHeight),
    double pixelRatio = mockPixelRatio,
    EdgeInsets padding = mockPadding,
    EdgeInsets viewInsets = mockViewInsets,
    TargetPlatform platform = TargetPlatform.android,
  }) {
    return MaterialApp(
      theme: ThemeData(
          platform: platform,
          colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue, secondary: Colors.red)),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          devicePixelRatio: pixelRatio,
          padding: padding,
          viewInsets: viewInsets,
          textScaler: mockTextScaler,
        ),
        child: Builder(builder: child),
      ),
    );
  }

  group('BuildContextExtension - Screen/Insets', () {
    testWidgets('Screen and Inset getters return correct values',
        (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        child: (context) {
          testContext = context;
          return Container();
        },
      ));

      expect(testContext.screenWidth, mockWidth);
      expect(testContext.screenHeight, mockHeight);
      expect(testContext.orientation, Orientation.portrait);
      expect(testContext.isPortrait, isTrue);
      expect(testContext.pixelRatio, mockPixelRatio);
      expect(testContext.textScaler, mockTextScaler);

      expect(testContext.safeAreaPadding, mockPadding);
      expect(testContext.viewInsets, mockViewInsets);
      expect(testContext.statusBarHeight, 44.0);
      expect(testContext.bottomSafeAreaHeight, 34.0);
      expect(testContext.keyboardHeight, 300.0);
      expect(testContext.isKeyboardVisible, isTrue);
    });
  });

  group('BuildContextExtension - Theme Access', () {
    testWidgets('Theme getters return correct theme data', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        child: (context) {
          testContext = context;
          return Container();
        },
      ));

      // Theme object itself
      expect(testContext.theme.platform, TargetPlatform.android);

      final theme = Theme.of(testContext);
      expect(testContext.iconTheme, theme.iconTheme);
      expect(testContext.primaryIconTheme, theme.primaryIconTheme);
      expect(testContext.inputDecorationTheme, theme.inputDecorationTheme);
      expect(testContext.buttonTheme, theme.buttonTheme);
      expect(testContext.elevatedButtonTheme, theme.elevatedButtonTheme);
      expect(testContext.textButtonTheme, theme.textButtonTheme);
      expect(testContext.outlinedButtonTheme, theme.outlinedButtonTheme);
      expect(testContext.dividerTheme, theme.dividerTheme);
      expect(
          testContext.bottomNavigationBarTheme, theme.bottomNavigationBarTheme);
      expect(testContext.floatingActionButtonTheme,
          theme.floatingActionButtonTheme);
      expect(testContext.navigationRailTheme, theme.navigationRailTheme);
      expect(testContext.materialTapTargetSize, theme.materialTapTargetSize);
      expect(testContext.dialogTheme, theme.dialogTheme);
      expect(testContext.snackBarTheme, theme.snackBarTheme);
      expect(testContext.bottomSheetTheme, theme.bottomSheetTheme);
      expect(testContext.popupMenuTheme, theme.popupMenuTheme);
      expect(testContext.tooltipTheme, theme.tooltipTheme);
      expect(testContext.chipTheme, theme.chipTheme);
      expect(testContext.cardTheme, theme.cardTheme);

      // Secondary (red) at 70% opacity.
      final secondary = testContext.secondaryIconTheme.color!;
      expect(secondary.a, closeTo(0.7, 0.0025));
      expect(secondary.withValues(alpha: 1),
          isSameColorAs(theme.colorScheme.secondary));
    });
  });

  group('BuildContextExtension - Platform Detection', () {
    testWidgets('Platform detection works for Android', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        platform: TargetPlatform.android,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isAndroid, isTrue);
      expect(testContext.isMobile, isTrue);
      expect(testContext.isDesktop, isFalse);
    });

    testWidgets('Platform detection works for iOS', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        platform: TargetPlatform.iOS,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isIOS, isTrue);
      expect(testContext.isMobile, isTrue);
      expect(testContext.isDesktop, isFalse);
    });

    testWidgets('Platform detection works for Desktop/Linux', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        platform: TargetPlatform.linux,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isLinux, isTrue);
      expect(testContext.isDesktop, isTrue);
      // isWeb follows the compile target, not the theme platform.
      expect(testContext.isWeb, kIsWeb);
    });
  });

  group('BuildContextExtension - Device Type & Size', () {
    testWidgets('isSmallScreen / isPhone (width < 600)', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        size: const Size(399.0, 800.0), // width < 400
        platform: TargetPlatform.android,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isSmallScreen, isTrue);
      expect(testContext.isExtraSmallScreen, isTrue);
      expect(testContext.isPhone, isTrue);
      expect(testContext.isHandheld, isTrue);
    });

    testWidgets('isMediumScreen / isTablet (600 <= width < 1200)',
        (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        size: const Size(768.0, 1024.0), // 600 <= width < 1200
        platform: TargetPlatform.iOS,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isMediumScreen, isTrue);
      expect(testContext.isTablet, isTrue);
    });

    testWidgets('isLargeScreen (width >= 1200)', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        size: const Size(1280.0, 720.0), // width >= 1200
        platform: TargetPlatform.android,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isLargeScreen, isTrue);
      expect(testContext.isMediumScreen, isFalse);
    });

    testWidgets('isExtraLargeScreen (width >= 1600)', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        size: const Size(1920.0, 1080.0), // width >= 1600
        platform: TargetPlatform.android,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isExtraLargeScreen, isTrue);
    });
  });

  group('BuildContextExtension - Display Density', () {
    testWidgets('isExtraHighDensity / isRetina (pixelRatio >= 3.0)',
        (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        pixelRatio: 3.5,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isRetina, isTrue);
      expect(testContext.isHighDensity, isTrue);
      expect(testContext.isExtraHighDensity, isTrue);
    });

    testWidgets('isMediumDensity (1.5 <= pixelRatio < 2.0)', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        pixelRatio: 1.75,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isMediumDensity, isTrue);
      expect(testContext.isHighDensity, isTrue);
    });

    testWidgets('isLowDensity (pixelRatio < 1.5)', (tester) async {
      late BuildContext testContext;
      await tester.pumpWidget(createTestWidget(
        pixelRatio: 1.2,
        child: (context) {
          testContext = context;
          return Container();
        },
      ));
      expect(testContext.isLowDensity, isTrue);
      expect(testContext.isNormalDensity, isTrue);
    });
  });

  // kPadding = 16, kRadius = 10. Literals on purpose: they pin the units.
  group('NumExtension - Spacing', () {
    test('spacing returns SizedBox with width and height x 16', () {
      final result = 2.5.spacing as SizedBox;
      expect(result.width, 40.0);
      expect(result.height, 40.0);
    });

    test('spacingWidth returns SizedBox with correct width', () {
      final result = 1.spacingWidth as SizedBox;
      expect(result.width, 16.0);
      expect(result.height, isNull);
    });

    test('spacingHeight returns SizedBox with correct height', () {
      final result = 3.spacingHeight as SizedBox;
      expect(result.height, 48.0);
      expect(result.width, isNull);
    });
  });

  group('NumExtension - Padding', () {
    test('each helper pads exactly its own sides by value x 16', () {
      expect(2.0.padding, const EdgeInsets.all(32));
      expect(2.0.paddingHorizontal, const EdgeInsets.symmetric(horizontal: 32));
      expect(2.0.paddingVertical, const EdgeInsets.symmetric(vertical: 32));
      expect(2.0.paddingLeft, const EdgeInsets.only(left: 32));
      expect(2.0.paddingTop, const EdgeInsets.only(top: 32));
      expect(2.0.paddingRight, const EdgeInsets.only(right: 32));
      expect(2.0.paddingBottom, const EdgeInsets.only(bottom: 32));
    });
  });

  group('NumExtension - Radius/BorderRadius', () {
    const r = Radius.circular(20);

    test('each helper rounds exactly its own corners by value x 10', () {
      expect(2.0.cornerRadius, r);
      expect(2.0.radius, const BorderRadius.all(r));
      expect(2.0.radiusHorizontal,
          const BorderRadius.horizontal(left: r, right: r));
      expect(2.0.radiusTop, const BorderRadius.vertical(top: r));
      expect(2.0.radiusBottom, const BorderRadius.vertical(bottom: r));
    });
  });

  group('deprecated .scaled returns the same object', () {
    test('EdgeInsets', () {
      const input = EdgeInsets.fromLTRB(10, 20, 30, 40);
      expect(input.scaled, same(input));
    });

    test('BorderRadius', () {
      const input = BorderRadius.only(topLeft: Radius.elliptical(5, 7));
      expect(input.scaled, same(input));
    });

    test('BoxShadow', () {
      const input = BoxShadow(
          offset: Offset(10, 20), blurRadius: 5, blurStyle: BlurStyle.outer);
      expect(input.scaled, same(input));
    });
  });
}
