import '../widgets/photo_box.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../domain/models/chambre.dart';
import '../../data/session.dart';
import '../../domain/models/reservation_client.dart';
import '../widgets/photo_box.dart';

class ReservationScreen extends StatefulWidget {
  final Chambre chambre;
  const ReservationScreen({super.key, required this.chambre});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _debut;
  DateTime? _fin;
  int _personnes = 1;
  final _nomCtrl = TextEditingController();

  int get _nuits =>
      (_debut != null && _fin != null) ? _fin!.difference(_debut!).inDays : 0;

  double get _total => _nuits * widget.chambre.prixNuit;

  @override
  void dispose() {
    _nomCtrl.dispose();
    super.dispose();
  }

  void _confirmer() {
  if (_nomCtrl.text.trim().isEmpty || _nuits <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entrez votre nom et choisissez 2 dates')),
    );
    return;
  }

  final reservation = ReservationClient(
    chambre: widget.chambre,
    debut: _debut!,
    fin: _fin!,
    personnes: _personnes,
    total: _total,
  );

  if (Session.connecte) {
    // Déjà connecté : on confirme directement
    Session.reservations.add(reservation);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Réservation confirmée : retrouvez-la dans Mes réservations'),
      ),
    );
    context.go('/chambres');
  } else {
    // Pas connecté : page d'inscription
    context.push('/inscription', extra: reservation);
  }
}

  @override
  Widget build(BuildContext context) {
    final c = widget.chambre;

    return Scaffold(
      appBar: AppBar(title: Text('Réserver : ${c.nom}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             PhotoBox(
            path: c.image,
            width: double.infinity,
            height: 200,
            radius: 12,
            label: 'Photo de la chambre',
          ),
           const SizedBox(height: 12),
            Text(c.description),
            const SizedBox(height: 16),

            // Calendrier (choix d'une période)
            TableCalendar(
              firstDay: DateTime.utc(2026, 1, 1),
              lastDay: DateTime.utc(2028, 12, 31),
              focusedDay: _focusedDay,
              rangeSelectionMode: RangeSelectionMode.toggledOn,
              rangeStartDay: _debut,
              rangeEndDay: _fin,
              onRangeSelected: (start, end, focused) {
                setState(() {
                  _debut = start;
                  _fin = end;
                  _focusedDay = focused;
                });
              },
              onPageChanged: (focused) => _focusedDay = focused,
              calendarStyle: const CalendarStyle(
  defaultTextStyle: TextStyle(color: Color(0xFFF5EFE6)),
  weekendTextStyle: TextStyle(color: Color(0xFFE9CD6B)),
  outsideTextStyle: TextStyle(color: Color(0xFF6B6359)),
  disabledTextStyle: TextStyle(color: Color(0xFF6B6359)),
  todayDecoration: BoxDecoration(
    color: Color(0x55D4AF37),
    shape: BoxShape.circle,
  ),
  todayTextStyle: TextStyle(color: Colors.white),
  rangeStartDecoration: BoxDecoration(
    color: Color(0xFFD4AF37),
    shape: BoxShape.circle,
  ),
  rangeEndDecoration: BoxDecoration(
    color: Color(0xFFD4AF37),
    shape: BoxShape.circle,
  ),
  rangeStartTextStyle:
      TextStyle(color: Color(0xFF3B2A06), fontWeight: FontWeight.bold),
  rangeEndTextStyle:
      TextStyle(color: Color(0xFF3B2A06), fontWeight: FontWeight.bold),
  rangeHighlightColor: Color(0x33D4AF37),
  withinRangeTextStyle: TextStyle(color: Color(0xFFF5EFE6)),
),
headerStyle: const HeaderStyle(
  formatButtonVisible: false,
  titleCentered: true,
  titleTextStyle: TextStyle(
    color: Color(0xFFF5EFE6),
    fontSize: 17,
    fontWeight: FontWeight.w600,
  ),
  leftChevronIcon: Icon(Icons.chevron_left, color: Color(0xFFD4AF37)),
  rightChevronIcon: Icon(Icons.chevron_right, color: Color(0xFFD4AF37)),
),
daysOfWeekStyle: const DaysOfWeekStyle(
  weekdayStyle: TextStyle(color: Color(0xFFB8AFA3)),
  weekendStyle: TextStyle(color: Color(0xFFB8AFA3)),
),
            ),
            const SizedBox(height: 16),

            // Nom
            TextField(
              controller: _nomCtrl,
              decoration: const InputDecoration(
                labelText: 'Nom du client',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Nombre de personnes
            Row(
              children: [
                const Text('Personnes :'),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _personnes > 1
                      ? () => setState(() => _personnes--)
                      : null,
                ),
                Text('$_personnes'),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _personnes < c.capacite
                      ? () => setState(() => _personnes++)
                      : null,
                ),
              ],
            ),
            const Divider(),

            // Récapitulatif
            Text('Nuits : $_nuits'),
            Text(
              'Total : ${_total.toStringAsFixed(0)} MAD',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmer,
                child: const Text('Confirmer la réservation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}