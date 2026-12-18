import 'package:material_ui/material_ui.dart';

import '../data/services/reservation_service.dart';
import '../data/services/room_service.dart';
import '../domain/models/room_model.dart';

class RoomTest extends StatefulWidget {
  const RoomTest({super.key});

  @override
  State<RoomTest> createState() => _RoomTestState();
}

class _RoomTestState extends State<RoomTest> {
  final RoomService roomService = RoomService();
  final ReservationService reservationService = ReservationService();

  bool reserving = false;
  DateTimeRange? periode;
  int capacite = 0;

  List<RoomModel> rooms = [];
  bool loading = false;
  String message = '';

  Future<void> choisirDates() async {
    final choix = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Choisir les dates du séjour',
      saveText: 'Rechercher',
    );

    if (choix == null || !mounted) return;

    try {
      final nuits = reservationService.calculerNuits(choix.start, choix.end);

      if (nuits > 7) {
        throw Exception('Maximum 7 nuits');
      }

      periode = choix;

      await loadRooms(capacite);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  // Récupérer les chambres
  Future<void> loadRooms(int personnes) async {
    setState(() {
      loading = true;
      capacite = personnes;
      rooms = [];
      message = '';
    });

    try {
      List<RoomModel> result;

      if (periode != null) {
        result = await roomService.getAvailableRooms(
          periode!.start,
          periode!.end,
          personnes: personnes,
        );
      } else if (personnes == 0) {
        result = await roomService.getRooms();
      } else {
        result = await roomService.getRoomsByCapacity(personnes);
      }

      if (!mounted) return;

      setState(() {
        rooms = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        rooms = [];
        message = e.toString();
        loading = false;
      });
    }
  }

  Future<void> reserverChambre(RoomModel room) async {
    if (reserving) return;

    final dates =
        periode ??
        await showDateRangePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          helpText: 'Choisir les dates du séjour',
          saveText: 'Valider',
        );

    if (dates == null || !mounted) return;

    try {
      final arrivee = dates.start;
      final depart = dates.end;

      final nuits = reservationService.calculerNuits(arrivee, depart);

      if (nuits > 7) {
        throw Exception('Maximum 7 nuits');
      }

      final prixTotal = reservationService.calculerPrix(room, arrivee, depart);

      final confirmation = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Confirmer la réservation'),

            content: Text(
              'Chambre : ${room.numero}\n'
              'Type : ${room.type}\n'
              'Arrivée : ${arrivee.day}/${arrivee.month}/${arrivee.year}\n'
              'Départ : ${depart.day}/${depart.month}/${depart.year}\n'
              'Nombre de nuits : $nuits\n'
              'Prix total : $prixTotal DH',
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Annuler'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text('Confirmer'),
              ),
            ],
          );
        },
      );

      if (confirmation != true || !mounted) return;

      setState(() {
        reserving = true;
      });

      await reservationService.reserver(room, arrivee, depart);
      if (mounted && periode != null) {
        await loadRooms(capacite);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Réservation réussie ✅'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          reserving = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadRooms(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test des chambres')),

      body: Column(
        children: [
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: loading || reserving ? null : choisirDates,

            icon: const Icon(Icons.calendar_month),

            label: const Text('Rechercher par dates'),
          ),

          if (periode != null)
            Text(
              'Du ${periode!.start.day}/${periode!.start.month}/${periode!.start.year}'
              ' au ${periode!.end.day}/${periode!.end.month}/${periode!.end.year}',
            ),

          if (periode != null)
            TextButton(
              onPressed: loading || reserving
                  ? null
                  : () {
                      periode = null;
                      loadRooms(capacite);
                    },
              child: const Text('Effacer les dates'),
            ),

          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              ElevatedButton(
                onPressed: loading ? null : () => loadRooms(0),
                child: const Text('Toutes'),
              ),

              ElevatedButton(
                onPressed: loading ? null : () => loadRooms(2),
                child: const Text('2 personnes'),
              ),

              ElevatedButton(
                onPressed: loading ? null : () => loadRooms(3),
                child: const Text('3 personnes'),
              ),

              ElevatedButton(
                onPressed: loading ? null : () => loadRooms(4),
                child: const Text('4 personnes'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (loading) const CircularProgressIndicator(),

          if (message.isNotEmpty)
            Text(message, style: const TextStyle(color: Colors.red)),

          if (!loading && message.isEmpty)
            Text('${rooms.length} chambre(s) trouvée(s)'),

          Expanded(
            child: ListView.builder(
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(Icons.hotel),

                    title: Text('Chambre ${room.numero} - ${room.type}'),

                    subtitle: Text(
                      '${room.description}\n'
                      'Capacité : ${room.capacite} personne(s)',
                    ),

                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${room.prix} DH/nuit'),

                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: reserving
                                ? null
                                : () => reserverChambre(room),
                            child: const Text('Réserver'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
