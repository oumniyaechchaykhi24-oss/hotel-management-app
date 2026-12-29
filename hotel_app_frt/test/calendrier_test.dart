import 'package:hotel_booking/presentation/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_booking/domain/models/room_model.dart';
import 'package:hotel_booking/domain/sejour.dart';
import 'package:hotel_booking/presentation/screens/reservation_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  final chambre = RoomModel(
    id: 'ch104',
    numero: '104',
    type: 'Familiale',
    prix: 900,
    capacite: 4,
    description: 'Chambre familiale spacieuse',
    imageUrl: '',
    active: true,
  );
  for (final width in [1200.0, 360.0]) {
    testWidgets('Chambre 104, navigation et sélection des nuits ($width px)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 960);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: ReservationScreen(chambre: chambre, options: const {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Réserver · Chambre 104'), findsOneWidget);
      final calendar = find.byType(TableCalendar<Object>);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      Finder day(int n) =>
          find.descendant(of: calendar, matching: find.text('$n'));
      final next = find.byIcon(Icons.chevron_right);
      await tap(next);
      await tap(find.byIcon(Icons.chevron_left));
      await tap(next);
      final today = aujourdhui();
      final start = DateTime.utc(today.year, today.month + 1, 10);
      final end = start.add(const Duration(days: 2));
      await tap(day(10));
      await tap(day(12));
      expect(
        find.text('${dateCourte(start)} – ${dateCourte(end)} · 2 nuit(s)'),
        findsOneWidget,
      );
      expect(find.text('Total · 1800 MAD'), findsOneWidget);
      ElevatedButton button() =>
          tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button().onPressed, isNotNull);
      await tap(day(11));
      await tap(day(19));
      expect(find.text('Choisissez entre 1 et 7 nuits.'), findsOneWidget);
      expect(button().onPressed, isNull);
    });
  }
}
