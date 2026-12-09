import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thenicsai/core/controller.dart';
import 'package:thenicsai/core/theme.dart';
import 'package:thenicsai/models/data.dart';

void main() {
  test('Demo exercises have unique IDs', () {
    final ids = DemoData.exercises.map((e) => e.id).toSet();
    expect(ids.length, DemoData.exercises.length);
  });

  testWidgets('Can enter demo mode and show app state', (tester) async {
    final app = AppController();
    await app.enterDemo();
    await tester.pumpWidget(MaterialApp(theme: thenicsTheme(), home: Scaffold(body: Center(child: Text(app.profile.name)))));
    expect(find.text('Demo athlete'), findsOneWidget);
    expect(app.signedIn, isTrue);
    expect(app.demo, isTrue);
  });
}
