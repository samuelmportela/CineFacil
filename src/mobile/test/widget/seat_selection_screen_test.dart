import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/screens/seat_selection_screen.dart';

void main() {
  testWidgets('starts with the advance button disabled and 48 seats', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SeatSelectionScreen(movieTitle: 'Filme X')),
    );

    expect(find.text('TELA DO CINEMA'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('seat_H6')),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byKey(const Key('seat_H6')), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNull);
    expect(find.text('Assento selecionado: A1'), findsNothing);
  });

  testWidgets('occupied seats cannot be selected', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SeatSelectionScreen(movieTitle: 'Filme X')),
    );

    await tester.tap(find.byKey(const Key('seat_A3')));
    await tester.pump();

    expect(find.textContaining('Assento selecionado:'), findsNothing);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('selects a seat and navigates to checkout', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SeatSelectionScreen(movieTitle: 'Filme X')),
    );

    await tester.tap(find.byKey(const Key('seat_A1')));
    await tester.pump();

    expect(find.text('Assento selecionado: A1'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('advance_button')));
    await tester.pumpAndSettle();

    expect(find.text('Resumo do Pedido'), findsOneWidget);
    expect(find.text('Filme: Filme X'), findsOneWidget);
    expect(find.text('Assento: A1'), findsOneWidget);
  });
}
