import 'package:antsf_flutter_corekit/src/constants/colors.dart';
import 'package:antsf_flutter_corekit/src/extensions/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final mockColorScheme = const ColorScheme.light().copyWith(
  primary: const Color(0xFF0000FF), // Blue
  secondary: const Color(0xFF00FF00), // Green
  tertiary: const Color(0xFFFF0000), // Red
  error: const Color(0xFFFF00FF), // Magenta
  surface: const Color(0xFFCCCCCC),
  outline: const Color(0xFF333333),
);

const mockTextTheme = TextTheme(
  displayLarge: TextStyle(fontSize: 50.0),
  headlineMedium: TextStyle(fontSize: 30.0),
  bodySmall: TextStyle(fontSize: 12.0),
);

void main() {
  // Use a mock widget to provide a BuildContext
  late BuildContext testContext;

  // A helper function to create a testable context
  // This is required because find.byType().evaluate() needs to be run inside a widget test.
  // We use `MaterialApp` and `Placeholder` to create the context tree.
  Widget buildTestWidget() {
    return MaterialApp(
      theme: ThemeData.from(
          colorScheme: mockColorScheme, textTheme: mockTextTheme),
      home: Builder(
        builder: (context) {
          testContext = context;
          return const Placeholder();
        },
      ),
    );
  }

  group('ColorContextExtensions', () {
    testWidgets('accesses standard ColorScheme colors correctly',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(testContext.primaryColor, mockColorScheme.primary);
      expect(testContext.secondaryColor, mockColorScheme.secondary);
      expect(testContext.tertiaryColor, mockColorScheme.tertiary);
      expect(testContext.errorColor, mockColorScheme.error);
      expect(testContext.surfaceColor, mockColorScheme.surface);
      expect(testContext.outlineColor, mockColorScheme.outline);
    });

    testWidgets('accesses custom FcColors correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(testContext.successColor, FcColors.success);
      expect(testContext.warningColor, FcColors.warning);
      expect(testContext.disabledColor, FcColors.disabled);
    });

    testWidgets('accesses color utility methods correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      const Color baseColor = Colors.black;
      const Color targetColor = Colors.white;

      // colorWithOpacity
      expect(testContext.colorWithOpacity(baseColor, 0.5),
          baseColor.withValues(alpha: .5));

      // darken / lighten move the HSL lightness by the given amount
      expect(testContext.darken(targetColor, 0.2).toARGB32(), 0xFFCCCCCC);
      expect(testContext.lighten(baseColor, 0.2).toARGB32(), 0xFF333333);

      // blend
      expect(
        testContext.blend(baseColor, targetColor, 0.75),
        Color.lerp(baseColor, targetColor, 0.75),
      );
    });
  });

  group('TextThemeExtensions', () {
    testWidgets('accesses base TextTheme styles correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      final textTheme = Theme.of(testContext).textTheme;
      expect(testContext.displayLarge, textTheme.displayLarge);
      expect(testContext.headlineMedium, textTheme.headlineMedium);
      expect(testContext.bodySmall, textTheme.bodySmall);
      expect(testContext.titleLarge, textTheme.titleLarge);
      expect(testContext.displayLarge!.fontSize, 50.0);
      expect(testContext.headlineMedium!.fontSize, 30.0);
      expect(testContext.bodySmall!.fontSize, 12.0);
    });

    testWidgets('accesses bold styles correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(testContext.displayLargeBold!.fontWeight, FontWeight.bold);
      expect(testContext.displayLargeBold!.fontSize,
          mockTextTheme.displayLarge!.fontSize);
      expect(testContext.headlineMediumBold!.fontWeight, FontWeight.bold);
    });

    testWidgets('accesses italic styles correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(testContext.displayLargeItalic?.fontStyle, FontStyle.italic);
      expect(testContext.bodySmallItalic!.fontStyle, FontStyle.italic);
    });
  });

  group('TextStyleExtension', () {
    const TextStyle baseStyle = TextStyle(
      fontSize: 10.0,
      color: Colors.red,
      fontWeight: FontWeight.normal,
    );

    test('applies bold weight', () {
      expect(baseStyle.bold.fontWeight, FontWeight.bold);
      // Ensure other properties are preserved
      expect(baseStyle.bold.color, baseStyle.color);
    });

    test('applies italic style', () {
      expect(baseStyle.italic.fontStyle, FontStyle.italic);
    });

    test('applies underline decoration', () {
      expect(baseStyle.underline.decoration, TextDecoration.underline);
    });

    test('applies strikethrough decoration', () {
      expect(baseStyle.strikethrough.decoration, TextDecoration.lineThrough);
    });

    test('applies the exact font size', () {
      // Called explicitly: TextStyle's own `fontSize` field shadows the
      // extension method, so `baseStyle.fontSize(20.0)` does not compile.
      expect(TextStyleExtension(baseStyle).fontSize(20.0).fontSize, 20.0);
    });

    test('applies height space', () {
      expect(baseStyle.withLineHeight(1.5).height, 1.5);
    });

    test('applies letter space', () {
      expect(baseStyle.withLetterSpacing(2.0).letterSpacing, 2.0);
    });

    test('applies color', () {
      expect(baseStyle.withColor(Colors.blue).color, Colors.blue);
    });

    test('applies overflow property', () {
      expect(baseStyle.withOverflow(TextOverflow.ellipsis).overflow,
          TextOverflow.ellipsis);
    });
  });
}
