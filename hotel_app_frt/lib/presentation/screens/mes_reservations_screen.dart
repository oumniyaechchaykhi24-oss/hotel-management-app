import 'package:flutter/material.dart';
import '../../data/session.dart';

class MesReservationsScreen extends StatefulWidget {
  const MesReservationsScreen({super.key});

  @override
  State<MesReservationsScreen> createState() => _MesReservationsScreenState();
}

class _MesReservationsScreenState extends State<MesReservationsScreen> {
  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final liste = Session.reservations;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: liste.isEmpty
          ? const Center(
              child: Text(
                'Aucune réservation pour le moment.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: liste.length,
              itemBuilder: (ctx, i) {
                final r = liste[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(Icons.bed),
                    title: Text(
                      r.chambre.nom,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Du ${_date(r.debut)} au ${_date(r.fin)}\n'
                      '${r.nuits} nuit(s) · ${r.personnes} pers.\n'
                      'Total : ${r.total.toStringAsFixed(0)} MAD',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'Annuler la réservation',
                      onPressed: () =>
                          setState(() => Session.reservations.removeAt(i)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}