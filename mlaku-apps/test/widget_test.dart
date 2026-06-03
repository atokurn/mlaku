import 'package:flutter_test/flutter_test.dart';

import 'package:freelancer_time_guard/main.dart';

void main() {
  testWidgets('shows Mlaku app shell', (tester) async {
    await tester.pumpWidget(const FreelancerTimeGuardApp());

    expect(find.text('Mlaku'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Move'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
