import '../widgets/retour.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/services/reservation_service.dart';
import '../../data/services/room_service.dart';
import '../../domain/models/reservation_model.dart';
import '../../domain/models/room_model.dart';
import '../../domain/sejour.dart';
import '../widgets/messages.dart';

class MesReservationsScreen extends StatefulWidget {
  const MesReservationsScreen({super.key});
  @override
  State<MesReservationsScreen> createState() => _MesReservationsScreenState();
}

class _MesReservationsScreenState extends State<MesReservationsScreen> {
  final service = ReservationService();
  late Future<List<ReservationModel>> reservations = _charger();
  Map<String, String> noms = {};
  bool busy = false;

  Future<List<ReservationModel>> _charger() async {
    final liste = await service.getMyReservations();
    if (liste.isNotEmpty) {
      try {
        final rooms = await RoomService().getRooms();
        noms = {for (final c in rooms) c.id: c.nom};
      } catch (_) {
        // Conserver l'historique même si le catalogue est inaccessible.
        noms = {};
      }
    }
    return liste;
  }

  void _reload() => setState(() { reservations = _charger(); });

  Future<void> _annuler(ReservationModel r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler ce séjour ?'),
        content: Text('${noms[r.roomId] ?? r.roomId} · ${dateCourte(r.dateArrivee)}'
            ' – ${dateCourte(r.dateDepart)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Garder')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Annuler le séjour')),
        ],
      ),
    );
    if (ok != true || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await service.annulerReservation(r.id);
      if (!mounted) return;
      informer(context, 'Réservation annulée.');
      _reload();
    } catch (error) {
      if (mounted) informer(context, messageErreur(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const Retour(), title: const Text('Mes réservations'), actions: [
      IconButton(onPressed: busy ? null : _reload, icon: const Icon(Icons.refresh)),
    ]),
    body: FutureBuilder<List<ReservationModel>>(
      future: reservations,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Echec(snap.error!, _reload);
        final liste = snap.data!;
        if (liste.isEmpty) {
          return const Center(child: Text('Aucune réservation pour le moment.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: liste.length,
          itemBuilder: (_, i) {
            final r = liste[i];
            final annulee = r.statut == 'annulee';
            final persons = r.personnes == null ? '' : ' · ${r.personnes} pers.';
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: Icon(annulee ? Icons.event_busy : Icons.bed),
                title: Text(noms[r.roomId] ?? 'Chambre ${r.roomId}'),
                subtitle: Text(
                  '${dateCourte(r.dateArrivee)} – ${dateCourte(r.dateDepart)}\n'
                  '${r.nombreNuits} nuit(s)$persons · ${montant(r.prixTotal)}\n'
                  '${annulee ? "Annulée" : "Confirmée"}',
                ),
                isThreeLine: true,
                trailing: r.annulable(aujourdhui())
                    ? IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                        tooltip: 'Annuler la réservation',
                        onPressed: busy ? null : () => _annuler(r),
                      ) : null,
              ),
            );
          },
        );
      },
    ),
  );
}
