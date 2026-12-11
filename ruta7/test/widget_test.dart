import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Sin Supabase configurado el login informa el requisito',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MacaraMovilidadApp()),
    );

    await tester.pumpAndSettle();
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(
      find.textContaining('Autenticación pendiente de configuración'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
