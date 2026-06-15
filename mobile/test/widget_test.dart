import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sastra/shared/widgets.dart';

void main() {
  testWidgets('ChunkyButton renders its label and fires onPressed',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChunkyButton(
            label: 'Go',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.text('GO'), findsOneWidget); // label is upper-cased
    await tester.tap(find.byType(ChunkyButton));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
