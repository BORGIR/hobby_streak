import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_streak/main.dart';

void main() {
  testWidgets('HobbyStreak app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const HobbyStreakApp());

    expect(find.byType(HobbyStreakApp), findsOneWidget);
  });
}