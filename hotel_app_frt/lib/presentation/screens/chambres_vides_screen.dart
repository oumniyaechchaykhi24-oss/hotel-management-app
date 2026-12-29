import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../data/services/room_service.dart';
import '../../domain/models/room_model.dart';
import '../../domain/sejour.dart';
import '../widgets/menu_profil.dart';
import '../widgets/messages.dart';
import '../widgets/photo_box.dart';
import '../theme/app_theme.dart';

class ChambresVidesScreen extends StatefulWidget {
  const ChambresVidesScreen({super.key, this.service});
  final RoomService? service;
  @override
  State<ChambresVidesScreen> createState() => _ChambresState();
}

class _ChambresState extends State<ChambresVidesScreen> {
  late final service = widget.service ?? RoomService();
  DateTimeRange? dates;
  int personnes = 1;
  late Future<List<RoomModel>> rooms = _charger();

  Future<List<RoomModel>> _charger() async {
    final plage = dates;
    final liste = plage == null
        ? await service.getRoomsByCapacity(personnes)
        : await service.getAvailableRooms(
            plage.start,
            plage.end,
            personnes: personnes,
          );
    liste.sort((a, b) => a.numero.compareTo(b.numero));
    return liste;
  }

  void _actualiser() => setState(() {
    rooms = _charger();
  });

  Future<void> _choisirDates() async {
    final debut = aujourdhui();
    final plage = await showDateRangePicker(
      context: context,
      firstDate: debut,
      lastDate: DateTime.utc(debut.year + 2, 12, 31),
      initialDateRange: dates,
      helpText: 'Séjour de 1 à 7 nuits',
      saveText: 'Appliquer',
      cancelText: 'Annuler',
    );
    if (!mounted || plage == null) return;
    final erreur = erreurSejour(plage.start, plage.end);
    if (erreur != null) {
      informer(context, erreur);
      return;
    }
    dates = plage;
    _actualiser();
  }

  Future<void> _ouvrir(RoomModel chambre, bool avis) async {
    final plage = dates;
    final uri = Uri(
      pathSegments: ['', avis ? 'avis' : 'reservation', chambre.id],
      queryParameters: avis
          ? null
          : {
              'personnes': personnes.toString(),
              if (plage != null) ...{
                'debut': jour(plage.start).toIso8601String(),
                'fin': jour(plage.end).toIso8601String(),
              },
            },
    );
    await context.push<void>(uri.toString());
    if (mounted && !avis) _actualiser();
  }

  @override
  Widget build(BuildContext context) {
    final plage = dates;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/'),
        ),
        title: Text(plage == null ? 'Nos chambres' : 'Disponibilités'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _actualiser,
            tooltip: 'Actualiser',
          ),
          const MenuProfil(),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _choisirDates,
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        plage == null
                            ? 'Choisir les dates'
                            : '${dateCourte(plage.start)} – ${dateCourte(plage.end)}',
                      ),
                    ),
                    if (plage != null)
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Effacer les dates',
                        onPressed: () {
                          dates = null;
                          _actualiser();
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: personnes <= 1
                          ? null
                          : () {
                              personnes--;
                              _actualiser();
                            },
                    ),
                    Text('$personnes pers.'),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () {
                        personnes++;
                        _actualiser();
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<RoomModel>>(
                  future: rooms,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snap.hasError) return Echec(snap.error!, _actualiser);
                    final libres = snap.data!;
                    if (libres.isEmpty) {
                      return const Center(
                        child: Text('Aucune chambre pour ces critères.'),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: libres.length,
                      itemBuilder: (_, i) => ChambreCard(
                        chambre: libres[i],
                        reserver: () => _ouvrir(libres[i], false),
                        avis: () => _ouvrir(libres[i], true),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChambreCard extends StatelessWidget {
  final RoomModel chambre;
  final VoidCallback reserver;
  final VoidCallback avis;
  const ChambreCard({
    super.key,
    required this.chambre,
    required this.reserver,
    required this.avis,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Image à gauche
            PhotoBox(
              path: chambre.imageUrl,
              asset: photoChambre(chambre),
              label: chambre.nom,
              width: 100,
              height: 100,
            ),
            const SizedBox(width: 16),

            // Infos à droite
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chambre.nom,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${montant(chambre.prix)} / nuit',
                    style: const TextStyle(
                      color: AppTheme.or,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${chambre.type} · ${chambre.capacite} pers.',
                    style: const TextStyle(color: AppTheme.texteDoux),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: reserver,
                        child: const Text('Réserver'),
                      ),
                      //  bouton avis
                      OutlinedButton(
                        onPressed: avis,
                        child: const Text('Avis'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
