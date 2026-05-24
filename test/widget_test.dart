import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_app/main.dart';

void main() {
  testWidgets('SocialApp smoke test — renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SocialApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
