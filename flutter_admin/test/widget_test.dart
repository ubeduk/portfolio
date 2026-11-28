import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_admin/main.dart';

void main() {
  testWidgets('App renders setup screen when Supabase is not configured yet', (WidgetTester tester) async {
    await tester.pumpWidget(const PortfolioAdminApp());
    expect(find.text('Connect Supabase'), findsOneWidget);
  });
}
