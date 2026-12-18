import 'package:material_ui/material_ui.dart';

import '../data/services/reservation_service.dart';
import '../domain/models/reservation_model.dart';

class ReservationTest extends StatefulWidget {
  const ReservationTest({super.key});

  @override
  State<ReservationTest> createState() => _ReservationTestState();
}

class _ReservationTestState extends State<ReservationTest> {
  final ReservationService service = ReservationService();

  List<ReservationModel> reservations = [];

  bool loading = true;
  String message = '';

  Future<void> loadReservations() async {
    try {
      final result = await service.getMyReservations();

      if (!mounted) return;

      setState(() {
        reservations = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = e.toString();
        loading = false;
      });
    }
  }

  bool annulationEnCours = false;

  Future<void> annuler(String reservationId) async {
    if (annulationEnCours) return;

    final confirmation = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Annulation'),

          content: const Text(
            'Voulez-vous vraiment annuler cette réservation ?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Non'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );

    if (confirmation != true || !mounted) return;

    setState(() {
      annulationEnCours = true;
    });

    try {
      await service.annulerReservation(reservationId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Réservation annulée ✅'),
          backgroundColor: Colors.green,
        ),
      );

      await loadReservations();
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
          annulationEnCours = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : message.isNotEmpty
          ? Center(child: Text(message))
          : reservations.isEmpty
          ? const Center(child: Text('Aucune réservation'))
          : ListView.builder(
              itemCount: reservations.length,

              itemBuilder: (context, index) {
                final res = reservations[index];

                return Card(
                  margin: const EdgeInsets.all(12),

                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Chambre : ${res.roomId}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text('Arrivée : ${formatDate(res.dateArrivee)}'),

                        Text('Départ : ${formatDate(res.dateDepart)}'),

                        Text('Nombre de nuits : ${res.nombreNuits}'),

                        Text('Prix total : ${res.prixTotal} DH'),

                        Text(
                          'Statut : ${res.statut}',
                          style: TextStyle(
                            color: res.statut == 'confirmee'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 10),

                        if (res.statut == 'confirmee' &&
                            res.dateArrivee.isAfter(DateTime.now().toUtc()))
                          ElevatedButton.icon(
                            onPressed: annulationEnCours
                                ? null
                                : () => annuler(res.id),

                            icon: const Icon(Icons.cancel),

                            label: const Text('Annuler la réservation'),

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
