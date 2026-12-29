import 'package:hotel_booking/data/services/room_service.dart';
import 'package:hotel_booking/domain/models/room_model.dart';

class ChambresTest implements RoomService {
  final rooms =
      [
        ('Simple', 1, 300),
        ('Double', 2, 500),
        ('Triple', 3, 700),
        ('Familiale', 4, 900),
        ('Luxe', 2, 1200),
      ].indexed.map((item) {
        final (index, (type, capacity, price)) = item;
        return RoomModel(
          id: 'r${101 + index}',
          numero: '${101 + index}',
          type: type,
          prix: price.toDouble(),
          capacite: capacity,
          active: true,
          description: 'Chambre ${type.toLowerCase()} spacieuse',
          imageUrl: '',
        );
      }).toList();

  @override
  Future<List<RoomModel>> getRooms() async => rooms;
  @override
  Future<RoomModel?> getRoomById(String id) async =>
      rooms.firstWhere((c) => c.id == id);
  @override
  Future<List<RoomModel>> getRoomsByCapacity(int personnes) async =>
      rooms.where((r) => r.capacite >= personnes).toList();
  @override
  Future<List<RoomModel>> getAvailableRooms(
    DateTime arrivee,
    DateTime depart, {
    int personnes = 0,
  }) => getRoomsByCapacity(personnes);
}
