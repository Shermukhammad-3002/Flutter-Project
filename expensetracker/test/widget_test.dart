import 'package:flutter_test/flutter_test.dart';
import 'package:expensetracker/main.dart';
import 'package:expensetracker/providers/expense_provider.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ExpenseTracker(provider: ExpenseProvider()),
    );

    await tester.pumpAndSettle();

    expect(find.byType(ExpenseTracker), findsOneWidget);
  });
}