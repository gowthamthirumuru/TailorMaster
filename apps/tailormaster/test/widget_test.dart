import 'package:flutter_test/flutter_test.dart';
import 'package:tailormaster/main.dart';

void main() {
  testWidgets('renders Phase 0 TailorMaster studio shell', (tester) async {
    await tester.pumpWidget(const TailorMasterApp());

    expect(find.text('TailorMaster'), findsOneWidget);
    expect(find.text('Precision Pattern Studio'), findsOneWidget);
    expect(find.textContaining('40.00 in'), findsOneWidget);
  });
}
