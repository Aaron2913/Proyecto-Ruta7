import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('La aplicación inicia y muestra el splash', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MacaraMovilidadApp()),
    );

    expect(find.text('MACARÁ MOVILIDAD'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
