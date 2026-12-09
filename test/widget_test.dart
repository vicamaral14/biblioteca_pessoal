import 'package:biblioteca_pessoal/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Exibe título da Biblioteca Pessoal', (WidgetTester tester) async {
    await tester.pumpWidget(const PersonalLibraryApp());
    expect(find.text('Biblioteca Pessoal'), findsOneWidget);
  });
}