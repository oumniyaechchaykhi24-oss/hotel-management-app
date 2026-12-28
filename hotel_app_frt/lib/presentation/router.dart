import 'package:go_router/go_router.dart';
import '../data/chambres_data.dart';
import '../domain/models/reservation_client.dart';
import 'screens/accueil_screen.dart';
import 'screens/chambres_vides_screen.dart';
import 'screens/reservation_screen.dart';
import 'screens/avis_screen.dart';
import 'screens/inscription_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/mes_reservations_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (ctx, state) => const AccueilScreen(),
    ),
    GoRoute(
      path: '/chambres',
      builder: (ctx, state) => const ChambresVidesScreen(),
    ),
    GoRoute(
      path: '/reservation/:id',
      builder: (ctx, state) {
        final id = int.parse(state.pathParameters['id']!);
        final chambre = chambresData.firstWhere((c) => c.id == id);
        return ReservationScreen(chambre: chambre);
      },
    ),
    GoRoute(
      path: '/avis/:id',
      builder: (ctx, state) {
        final id = int.parse(state.pathParameters['id']!);
        final chambre = chambresData.firstWhere((c) => c.id == id);
        return AvisScreen(chambre: chambre);
      },
    ),
    GoRoute(
      path: '/inscription',
      builder: (ctx, state) {
        final reservation = state.extra as ReservationClient?;
        if (reservation == null) return const ChambresVidesScreen();
        return InscriptionScreen(reservation: reservation);
      },
    ),
    GoRoute(                                          
      path: '/profil',
      builder: (ctx, state) => const ProfilScreen(),
    ),
    GoRoute(                                           
      path: '/mes-reservations',
      builder: (ctx, state) => const MesReservationsScreen(),
    ),
  ],
);
