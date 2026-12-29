import 'widgets/retour.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../data/services/room_service.dart';
import '../domain/models/room_model.dart';
import 'screens/accueil_screen.dart';
import 'screens/chambres_vides_screen.dart';
import 'screens/reservation_screen.dart';
import 'screens/avis_screen.dart';
import 'screens/inscription_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/mes_reservations_screen.dart';
import 'widgets/messages.dart';

String destination(String? next) {
  final uri = Uri.tryParse(next ?? '');
  if (uri == null || uri.hasScheme || uri.hasAuthority ||
      !uri.path.startsWith('/')) { return '/chambres'; }
  final parts = uri.pathSegments;
  if (const ['/chambres', '/profil', '/mes-reservations'].contains(uri.path) ||
      (parts.length == 2 && const ['reservation', 'avis'].contains(parts.first)
          && parts.last.isNotEmpty && !parts.last.contains('/'))) {
    return uri.toString();
  }
  return '/chambres';
}

GoRouter creerRouteur(ValueNotifier<String?> session) => GoRouter(
  refreshListenable: session,
  redirect: (_, state) {
    final path = state.uri.path;
    if (path == '/' || path == '/inscription') return null;
    if (FirebaseAuth.instance.currentUser == null) {
      return Uri(path: '/inscription', queryParameters: {
        'next': state.uri.toString(),
      }).toString();
    }
    return null;
  },
  errorBuilder: (_, _) => const AccueilScreen(),
  routes: [
    GoRoute(path: '/', builder: (_, _) => const AccueilScreen()),
    GoRoute(
      path: '/inscription',
      builder: (_, state) => InscriptionScreen(
        suite: destination(state.uri.queryParameters['next']),
      ),
    ),
    GoRoute(
      path: '/chambres',
      builder: (_, _) => const ChambresVidesScreen(),
    ),
    for (final page in ['reservation', 'avis'])
      GoRoute(
        path: '/$page/:id',
        builder: (_, state) => _Detail(
          key: ValueKey(state.uri.toString()),
          id: state.pathParameters['id']!,
          avis: page == 'avis',
          options: state.uri.queryParameters,
        ),
      ),
    GoRoute(path: '/profil', builder: (_, _) => const ProfilScreen()),
    GoRoute(
      path: '/mes-reservations',
      builder: (_, _) => const MesReservationsScreen(),
    ),
  ],
);

class _Detail extends StatefulWidget {
  final String id;
  final bool avis;
  final Map<String, String> options;
  const _Detail({super.key, required this.id, required this.avis, required this.options});
  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  Future<RoomModel?> _charger() async {
    if (widget.id.isEmpty || widget.id.contains('/')) return null;
    return RoomService().getRoomById(widget.id);
  }

  late Future<RoomModel?> chambre = _charger();

  @override
  Widget build(BuildContext context) => FutureBuilder<RoomModel?>(
    future: chambre,
    builder: (context, snap) {
      final c = snap.data;
      if (c != null && c.active) {
        return widget.avis
            ? AvisScreen(chambre: c)
            : ReservationScreen(chambre: c, options: widget.options);
      }
      return Scaffold(
        appBar: AppBar(leading: const Retour(), title: const Text('Chambre')),
        body: snap.connectionState != ConnectionState.done
            ? const Center(child: CircularProgressIndicator())
            : Echec(snap.error ?? Exception('Chambre introuvable.'),
                () => setState(() { chambre = _charger(); })),
      );
    },
  );
}
