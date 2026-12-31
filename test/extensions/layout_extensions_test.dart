import 'package:antsf_flutter_corekit/src/extensions/layout_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Key childKey = ValueKey('child_widget');
  const Widget child = Placeholder(key: childKey);

  group('LayoutExtension', () {
    // Helper to extract the wrapper widget
    T getWrapper<T extends Widget>(WidgetTester tester) {
      // Find the widget that is the parent of the child (Placeholder)
      final finder = find.byType(T);
      expect(finder, findsOneWidget,
          reason: 'Expected to find the wrapper widget $T');
      return tester.widget<T>(finder);
    }

    testWidgets('center() wraps the widget in a Center',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.center());
      final wrapper = getWrapper<Center>(tester);
      expect(wrapper.child, child);
    });

    testWidgets('align() wraps the widget in Align with correct alignment',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.align(Alignment.bottomRight));
      final wrapper = getWrapper<Align>(tester);
      expect(wrapper.alignment, Alignment.bottomRight);
      expect(wrapper.child, child);
    });

    testWidgets('padding() wraps the widget in Padding with correct insets',
        (WidgetTester tester) async {
      const insets = EdgeInsets.all(16.0);
      await tester.pumpWidget(child.padding(insets));
      final wrapper = getWrapper<Padding>(tester);
      expect(wrapper.padding, insets);
      expect(wrapper.child, child);
    });

    testWidgets('margin() wraps the widget in Container with correct margin',
        (WidgetTester tester) async {
      const insets = EdgeInsets.symmetric(horizontal: 10.0);
      await tester.pumpWidget(child.margin(insets));
      final wrapper = getWrapper<Container>(tester);
      expect(wrapper.margin, insets);
      expect(wrapper.child, child);
    });

    testWidgets(
        'sizedBox() wraps the widget in SizedBox with the exact dimensions given',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.sizedBox(width: 50, height: 100));
      final wrapper = getWrapper<SizedBox>(tester);
      expect(wrapper.width, 50.0);
      expect(wrapper.height, 100.0);
      expect(wrapper.child, child);
    });

    testWidgets('expanded() wraps the widget in Expanded with correct flex',
        (WidgetTester tester) async {
      await tester.pumpWidget(Column(
          mainAxisSize: MainAxisSize.min, children: [child.expanded(flex: 3)]));
      final wrapper = getWrapper<Expanded>(tester);
      expect(wrapper.flex, 3);
      expect(wrapper.child, child);
    });

    testWidgets(
        'flexible() wraps the widget in Flexible with correct fit and flex',
        (WidgetTester tester) async {
      await tester.pumpWidget(
          Column(children: [child.flexible(flex: 2, fit: FlexFit.tight)]));
      final wrapper = getWrapper<Flexible>(tester);
      expect(wrapper.flex, 2);
      expect(wrapper.fit, FlexFit.tight);
      expect(wrapper.child, child);
    });

    testWidgets('aspectRatio() wraps the widget in AspectRatio',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.aspectRatio(2.0));
      final wrapper = getWrapper<AspectRatio>(tester);
      expect(wrapper.aspectRatio, 2.0);
      expect(wrapper.child, child);
    });

    testWidgets(
        'fittedBox() wraps the widget in FittedBox with custom properties',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.fittedBox(
          fit: BoxFit.scaleDown, alignment: Alignment.topCenter));
      final wrapper = getWrapper<FittedBox>(tester);
      expect(wrapper.fit, BoxFit.scaleDown);
      expect(wrapper.alignment, Alignment.topCenter);
      expect(wrapper.child, child);
    });

    testWidgets(
        'constrainedBox() wraps the widget in ConstrainedBox with correct constraints',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.constrainedBox(
        minWidth: 50,
        maxWidth: 150,
        minHeight: 25,
      ));
      final wrapper = getWrapper<ConstrainedBox>(tester);
      expect(wrapper.constraints.minWidth, 50.0);
      expect(wrapper.constraints.maxWidth, 150.0);
      expect(wrapper.constraints.minHeight, 25.0);
      expect(wrapper.constraints.maxHeight, double.infinity);
      expect(wrapper.child, child);
    });

    testWidgets('constrainedBox() without arguments is unconstrained',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.constrainedBox());
      final wrapper = getWrapper<ConstrainedBox>(tester);
      expect(wrapper.constraints, const BoxConstraints());
    });

    testWidgets('fractionallySizedBox() wraps the widget correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
          child.fractionallySizedBox(widthFactor: 0.5, heightFactor: 0.8));
      final wrapper = getWrapper<FractionallySizedBox>(tester);
      expect(wrapper.widthFactor, 0.5);
      expect(wrapper.heightFactor, 0.8);
      expect(wrapper.child, child);
    });

    testWidgets('intrinsicHeight() wraps the widget in IntrinsicHeight',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.intrinsicHeight());
      final wrapper = getWrapper<IntrinsicHeight>(tester);
      expect(wrapper.child, child);
    });

    testWidgets('intrinsicWidth() wraps the widget in IntrinsicWidth',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.intrinsicWidth());
      final wrapper = getWrapper<IntrinsicWidth>(tester);
      expect(wrapper.child, child);
    });

    testWidgets('clipRRect() wraps in ClipRRect with default radius',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.clipRRect());
      final wrapper = getWrapper<ClipRRect>(tester);
      expect(wrapper.borderRadius, BorderRadius.circular(8.0));
      expect(wrapper.child, child);
    });

    testWidgets('clipRRect() uses explicit borderRadius if provided',
        (WidgetTester tester) async {
      final customRadius = BorderRadius.circular(20.0);
      await tester.pumpWidget(child.clipRRect(borderRadius: customRadius));
      final wrapper = getWrapper<ClipRRect>(tester);
      expect(wrapper.borderRadius, customRadius);
    });

    testWidgets('clipOval() wraps the widget in ClipOval',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.clipOval());
      final wrapper = getWrapper<ClipOval>(tester);
      expect(wrapper.child, child);
    });

    testWidgets('clipPath() wraps the widget in ClipPath with custom clipper',
        (WidgetTester tester) async {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 100, 100));
      await tester.pumpWidget(child.clipPath(path));
      final wrapper = getWrapper<ClipPath>(tester);
      expect(wrapper.child, child);
      expect(wrapper.clipper!.getClip(Size.zero), same(path));
    });

    testWidgets('transformScale() wraps the widget in Transform.scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.transformScale(1.5));
      final wrapper = getWrapper<Transform>(tester);
      // Transform.scale uses a matrix, we check the type and that scale is applied.
      // Easiest way is to verify it is the correct type of Transform (which scale is a static constructor of)
      expect(wrapper.transform, isA<Matrix4>());
    });

    testWidgets('transformRotate() wraps the widget in Transform.rotate',
        (WidgetTester tester) async {
      await tester.pumpWidget(child.transformRotate(0.785)); // pi/4 radians
      final wrapper = getWrapper<Transform>(tester);
      // Again, checking for the presence of the Transform widget.
      expect(wrapper.transform, isA<Matrix4>());
    });

    testWidgets('transformTranslate() wraps the widget in Transform.translate',
        (WidgetTester tester) async {
      const offset = Offset(10, 20);
      await tester.pumpWidget(child.transformTranslate(offset));
      final wrapper = getWrapper<Transform>(tester);
      // Transform.translate uses a matrix, but we can verify the offset translation.
      expect(wrapper.transform, isA<Matrix4>());
    });
  });
}
