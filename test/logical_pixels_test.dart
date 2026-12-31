import 'package:antsf_flutter_corekit/antsf_flutter_corekit.dart' as corekit;
import 'package:antsf_flutter_corekit/antsf_flutter_corekit.dart'
    hide kBottomNavigationBarHeight;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Sizes are plain logical pixels: identical on every screen, with no setup.
void main() {
  // Only avoids Google Fonts' network fetch; sizing itself needs no setup.
  setUpAll(() => setFontBuilderForTesting(setFontForTesting));

  void setScreen(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  for (final size in const [Size(360, 800), Size(812, 375), Size(1024, 1366)]) {
    group('${size.width.toInt()}x${size.height.toInt()}', () {
      testWidgets('spacing, padding and radius', (tester) async {
        setScreen(tester, size);
        const child = Key('child'), padded = Key('padded');
        const across = Key('across'), down = Key('down');
        late BorderRadius radius;
        late EdgeInsets padding, inset;
        await tester.pumpWidget(MaterialApp(
          home: Builder(builder: (context) {
            expect(MediaQuery.sizeOf(context), size);
            radius = 1.radius;
            padding = 1.padding;
            inset = UiHelper.inset(1, 1, 1, 1);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyedSubtree(key: down, child: 1.spacingHeight),
                Row(children: [
                  KeyedSubtree(key: across, child: 1.spacingWidth),
                ]),
                Padding(
                  key: padded,
                  padding: 1.padding,
                  child: const SizedBox(key: child, width: 20, height: 20),
                ),
              ],
            );
          }),
        ));

        expect(padding, const EdgeInsets.all(16));
        expect(inset, const EdgeInsets.all(16));
        expect(radius, BorderRadius.circular(10));
        expect(1.cornerRadius, const Radius.circular(10));
        expect(tester.getSize(find.byKey(down)).height, 16);
        expect(tester.getSize(find.byKey(across)).width, 16);
        expect(tester.getSize(find.byKey(padded)), const Size(52, 52));
      });

      testWidgets('text theme and bar heights', (tester) async {
        setScreen(tester, size);
        late TextTheme text;
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.defaultLightTheme,
          home: Builder(builder: (context) {
            text = context.textTheme;
            return const SizedBox();
          }),
        ));

        expect(text.bodyLarge!.fontSize, 14);
        expect(text.titleMedium!.fontSize, 16);
        expect(TextStyleExtension(const TextStyle()).fontSize(20).fontSize, 20);
        expect(kAppBarHeight, 56);
        expect(corekit.kBottomNavigationBarHeight, 56);
      });
    });
  }

  testWidgets('text still grows with the OS text scale', (tester) async {
    Future<Size> sizeAt(TextScaler scaler) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.defaultLightTheme,
        home: MediaQuery(
          data: MediaQueryData(textScaler: scaler),
          child: ScreenUtilWrapper(
            child: Builder(
              builder: (context) => Center(
                child: Text(
                  'Halo',
                  // The test font helper drops the theme's letterSpacing: 0.
                  style:
                      context.textTheme.bodyLarge!.copyWith(letterSpacing: 0),
                ),
              ),
            ),
          ),
        ),
      ));
      return tester.getSize(find.text('Halo'));
    }

    final normal = await sizeAt(TextScaler.noScaling);
    final doubled = await sizeAt(const TextScaler.linear(2));
    expect(doubled, normal * 2);
  });

  testWidgets('deprecated ScreenUtilWrapper only returns its child',
      (tester) async {
    const child = SizedBox();
    const wrapper = ScreenUtilWrapper(
      designSize: Size(100, 100),
      minTextAdapt: false,
      splitScreenMode: false,
      child: child,
    );
    await tester.pumpWidget(wrapper);
    expect(tester.element(find.byWidget(wrapper)).renderObject,
        same(tester.renderObject(find.byWidget(child))));
    expect(wrapper.build(tester.element(find.byWidget(wrapper))), same(child));
  });
}
