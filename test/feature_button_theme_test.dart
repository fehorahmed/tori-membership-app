import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tori_mfi_bank/ui.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('Action buttons inherit page accent dark=$dark',
        (tester) async {
      for (final accent in const [
        Color(0xFF2563EB),
        Color(0xFFEA580C),
        Color(0xFF7C3AED),
        Color(0xFF059669),
        Color(0xFFDB2777),
        Color(0xFF0891B2),
        Color(0xFF4F46E5)
      ]) {
        var taps = 0;
        await tester.pumpWidget(MaterialApp(
            theme: buildTheme(dark),
            home: Builder(
                builder: (context) => Theme(
                      data: featureTheme(context, accent),
                      child: Scaffold(
                          body: Column(children: [
                        primary('Primary action', () => taps++),
                        secondary('Secondary action', () {}, Palette(dark)),
                        FilledButton(
                            onPressed: () {},
                            child: const Text('Native action')),
                        primary('Disabled action', null),
                      ])),
                    ))));
        await tester.pumpAndSettle();
        final theme = Theme.of(tester.element(find.text('Native action')));
        final fill =
            theme.filledButtonTheme.style!.backgroundColor!.resolve({});
        final container = tester.widget<Container>(find
            .ancestor(
                of: find.text('Primary action'),
                matching: find.byType(Container))
            .first);
        expect((container.decoration as BoxDecoration).color, fill);
        expect(fill, Color.lerp(accent, Colors.black, .1));
        expect(tester.widget<Text>(find.text('Secondary action')).style!.color,
            theme.colorScheme.primary);
        await tester.tap(find.text('Primary action'));
        expect(taps, 1);
        await tester.tap(find.text('Disabled action'));
        expect(taps, 1);
      }
    });
  }
}
