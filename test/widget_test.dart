import 'package:flutter_test/flutter_test.dart';
import 'package:workerlab/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkerLabApp());
    expect(find.text('직장인 생활백서'), findsOneWidget);
  });
}
