import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:mobile/navigation/main_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('switches between the movies and tickets tabs', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TicketProvider(),
        child: const MaterialApp(
          home: MainScreen(homeScreen: SizedBox.shrink()),
        ),
      ),
    );

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Em Cartaz'), findsOneWidget);
    expect(find.text('Ingressos'), findsOneWidget);
    expect(find.byType(Navigator), findsWidgets);

    await tester.tap(find.text('Ingressos'));
    await tester.pumpAndSettle();

    expect(find.text('Meus Ingressos'), findsOneWidget);
    expect(find.text('Você ainda não possui ingressos.'), findsOneWidget);

    await tester.tap(find.text('Em Cartaz'));
    await tester.pumpAndSettle();

    expect(find.text('Meus Ingressos'), findsNothing);
  });
}
