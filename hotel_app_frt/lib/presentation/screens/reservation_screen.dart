// TableCalendar 3.3.0 utilise encore le Material du SDK, distinct de material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk show Material, MaterialType;

import '../widgets/retour.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../data/services/reservation_service.dart';
import '../../domain/models/room_model.dart';
import '../../domain/sejour.dart';
import '../widgets/messages.dart';
import '../widgets/photo_box.dart';
import '../theme/app_theme.dart';

class ReservationScreen extends StatefulWidget {
  final RoomModel chambre;
  final Map<String, String> options;
  const ReservationScreen({
    super.key,
    required this.chambre,
    required this.options,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  late final _service = ReservationService();
  final _today = aujourdhui();
  late final DateTime _last = DateTime.utc(_today.year + 2, 12, 31);
  late DateTime _focusedDay = _today;
  DateTime? _debut;
  DateTime? _fin;
  int _personnes = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final options = widget.options;
    final n = int.tryParse(options['personnes'] ?? '') ?? 1;
    if (n >= 1 && n <= widget.chambre.capacite) _personnes = n;
    final a = DateTime.tryParse(options['debut'] ?? '');
    final b = DateTime.tryParse(options['fin'] ?? '');
    if (a != null &&
        b != null &&
        erreurSejour(a, b) == null &&
        !jour(b).isAfter(_last)) {
      _focusedDay = jour(a);
      _debut = jour(a);
      _fin = jour(b);
    }
  }

  Future<void> _confirmer() async {
    final debut = _debut;
    final fin = _fin;
    if (_busy || debut == null || fin == null) return;
    final erreur = erreurSejour(debut, fin);
    if (erreur != null) {
      informer(context, erreur);
      return;
    }
    setState(() => _busy = true);
    try {
      await _service.reserver(
        widget.chambre,
        debut,
        fin,
        personnes: _personnes,
      );
      if (!mounted) return;
      informer(
        context,
        'Réservation confirmée. Retrouvez-la dans Mes réservations.',
      );
      context.go('/chambres');
    } catch (error) {
      if (mounted) informer(context, messageErreur(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.chambre;
    final complet = _debut != null && _fin != null;
    final erreur = complet ? erreurSejour(_debut!, _fin!) : null;
    final valide = complet && erreur == null;
    return Scaffold(
      appBar: AppBar(
        leading: const Retour(),
        title: Text('Réserver · ${c.nom}'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PhotoBox(
                  path: c.imageUrl,
                  asset: photoChambre(c),
                  width: double.infinity,
                  height: 240,
                  radius: 12,
                  label: c.nom,
                ),
                const SizedBox(height: 12),
                Text(c.description),
                Text('${montant(c.prix)} / nuit · ${c.capacite} pers. maximum'),
                const SizedBox(height: 12),
                const Text('Arrivée et départ · 1 à 7 nuits'),
                IgnorePointer(
                  ignoring: _busy,
                  // TableCalendar utilise les InkWell du SDK Flutter.
                  child: sdk.Material(
                    type: sdk.MaterialType.transparency,
                    child: TableCalendar<Object>(
                      firstDay: _today,
                      lastDay: _last,
                      focusedDay: _focusedDay,
                      calendarStyle: const CalendarStyle(
                        defaultTextStyle: TextStyle(color: AppTheme.texte),
                        weekendTextStyle: TextStyle(color: AppTheme.orClair),
                        outsideTextStyle: TextStyle(color: Color(0xFF6B6359)),
                        disabledTextStyle: TextStyle(color: Color(0xFF6B6359)),
                        todayDecoration: BoxDecoration(
                          color: Color(0x55D4AF37),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(color: Colors.white),
                        rangeStartDecoration: BoxDecoration(
                          color: AppTheme.or,
                          shape: BoxShape.circle,
                        ),
                        rangeEndDecoration: BoxDecoration(
                          color: AppTheme.or,
                          shape: BoxShape.circle,
                        ),
                        rangeStartTextStyle: TextStyle(
                          color: AppTheme.surOr,
                          fontWeight: FontWeight.bold,
                        ),
                        rangeEndTextStyle: TextStyle(
                          color: AppTheme.surOr,
                          fontWeight: FontWeight.bold,
                        ),
                        rangeHighlightColor: Color(0x33D4AF37),
                        withinRangeTextStyle: TextStyle(color: AppTheme.texte),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                          color: AppTheme.texte,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        leftChevronIcon: Icon(
                          Icons.chevron_left,
                          color: AppTheme.or,
                        ),
                        rightChevronIcon: Icon(
                          Icons.chevron_right,
                          color: AppTheme.or,
                        ),
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: AppTheme.texteDoux),
                        weekendStyle: TextStyle(color: AppTheme.texteDoux),
                      ),
                      rangeSelectionMode: RangeSelectionMode.toggledOn,
                      rangeStartDay: _debut,
                      rangeEndDay: _fin,
                      onRangeSelected: (start, end, focused) => setState(() {
                        _debut = start;
                        _fin = end;
                        _focusedDay = focused;
                      }),
                      onPageChanged: (focused) => _focusedDay = focused,
                    ),
                  ),
                ),
                if (erreur != null)
                  Text(
                    erreur,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                Row(
                  children: [
                    const Text('Personnes'),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: !_busy && _personnes > 1
                          ? () => setState(() => _personnes--)
                          : null,
                    ),
                    Text('$_personnes'),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: !_busy && _personnes < c.capacite
                          ? () => setState(() => _personnes++)
                          : null,
                    ),
                  ],
                ),
                const Divider(),
                if (valide) ...[
                  Text(
                    '${dateCourte(_debut!)} – ${dateCourte(_fin!)} · '
                    '${nuits(_debut!, _fin!)} nuit(s)',
                  ),
                  Text(
                    'Total · ${montant(nuits(_debut!, _fin!) * c.prix)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.or,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: valide && !_busy ? _confirmer : null,
                    child: Text(
                      _busy ? 'Vérification…' : 'Confirmer la réservation',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
