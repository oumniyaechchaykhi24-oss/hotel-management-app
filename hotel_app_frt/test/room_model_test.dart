import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_booking/domain/models/room_model.dart';

void main() {
  group('Tests des chambres', () {
    final room = RoomModel(
      id: 'room102',
      numero: '102',
      type: 'Double',
      prix: 500,
      capacite: 2,
      description: 'Chambre double avec balcon',
      imageUrl: '',
      active: true,
    );

    test('Vérifier le numéro de chambre', () {
      expect(room.numero, '102');
    });

    test('Vérifier le prix de la chambre', () {
      expect(room.prix, 500);
    });

    test('Vérifier la capacité', () {
      expect(room.capacite, 2);
    });

    test('Conversion de RoomModel vers Map', () {
      final map = room.toMap();

      expect(map['numero'], '102');
      expect(map['prix'], 500);
      expect(map['active'], true);
    });

    test('Conversion de Map vers RoomModel', () {
      final map = room.toMap();

      final nouvelleRoom = RoomModel.fromMap(map, 'room102');

      expect(nouvelleRoom.type, 'Double');
      expect(nouvelleRoom.capacite, 2);
      expect(nouvelleRoom.prix, 500.0);
    });
  });
}
