import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_booking/domain/models/room_model.dart';
import 'package:hotel_booking/presentation/screens/accueil_screen.dart';
import 'package:hotel_booking/presentation/screens/chambres_vides_screen.dart';
import 'package:hotel_booking/presentation/screens/reservation_screen.dart';
import 'package:hotel_booking/presentation/theme/app_theme.dart';
import 'package:hotel_booking/presentation/widgets/photo_box.dart';
import 'package:material_ui/material_ui.dart';

import 'support/chambres.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final data = ChambresTest();
  test('Les cinq types de chambre ont chacun leur photo', () {
    expect(data.rooms.map(photoChambre), [
      'assets/images/room_1p.jpg',
      'assets/images/room_2p.jpg',
      'assets/images/room_3p2.jpg',
      'assets/images/room_fm.jpg',
      'assets/images/room_luxe2.jpg',
    ]);
    RoomModel asType(String type) =>
        RoomModel.fromMap({...data.rooms[1].toMap(), 'type': type}, 'id');
    expect(photoChambre(asType(' Suite de LUXE ')), endsWith('room_luxe2.jpg'));
    expect(photoChambre(asType('Standard')), endsWith('room_2p.jpg'));
  });
  test('Les six images JPEG sont dans les ressources Flutter', () async {
    for (final path in [
      'assets/images/hotel.jpg',
      ...data.rooms.map(photoChambre),
    ]) {
      final bytes = await rootBundle.load(path);
      expect(bytes.getUint16(0), 0xffd8);
      expect(bytes.lengthInBytes, greaterThan(1024));
    }
  });
  testWidgets('Accueil animé et bouton lisible dans une fenêtre étroite', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const AccueilScreen()),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<PhotoBox>(find.byType(PhotoBox)).asset,
      'assets/images/hotel.jpg',
    );
    expect(find.text('Voir les chambres').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Nos chambres filtre les photos et la capacité ensemble', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ChambresVidesScreen(service: data),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nos chambres'), findsOneWidget);
    expect(find.text('Chambre 101'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    expect(find.text('Chambre 101'), findsNothing);
    expect(find.text('Chambre 102'), findsOneWidget);
    expect(
      tester.widgetList<PhotoBox>(find.byType(PhotoBox)).first.asset,
      endsWith('room_2p.jpg'),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('La carte et le calendrier utilisent la même image familiale', (
    tester,
  ) async {
    final chambre = data.rooms[3];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ChambreCard(chambre: chambre, reserver: () {}, avis: () {}),
        ),
      ),
    );
    final asset = tester.widget<PhotoBox>(find.byType(PhotoBox)).asset;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ReservationScreen(chambre: chambre, options: const {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<PhotoBox>(find.byType(PhotoBox)).asset, asset);
    expect(tester.takeException(), isNull);
  });
}
