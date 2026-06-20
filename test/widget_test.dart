import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_story_buddy/main.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AiStoryBuddyApp(),
      ),
    );
    expect(find.text('AI Story Buddy'), findsOneWidget);
  });
}