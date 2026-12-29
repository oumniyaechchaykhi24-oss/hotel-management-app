import 'package:material_ui/material_ui.dart';

import '../../domain/models/room_model.dart';

/// Les numéros et identifiants Firestore ne déterminent pas le type.
String photoChambre(RoomModel chambre) {
  const simple = 'assets/images/room_1p.jpg';
  const double = 'assets/images/room_2p.jpg';
  const triple = 'assets/images/room_3p2.jpg';
  const famille = 'assets/images/room_fm.jpg';
  const luxe = 'assets/images/room_luxe2.jpg';
  final type = chambre.type.trim().toLowerCase();
  if (type.contains('luxe') ||
      type.contains('suite') ||
      type.contains('luxury')) {
    return luxe;
  }
  if (type.contains('famil')) return famille;
  if (type.contains('triple')) return triple;
  if (type.contains('double') || type.contains('twin')) return double;
  if (type.contains('simple') ||
      type.contains('single') ||
      type.contains('individuelle')) {
    return simple;
  }
  return switch (chambre.capacite) {
    1 => simple,
    2 => double,
    3 => triple,
    _ => famille,
  };
}

class PhotoBox extends StatelessWidget {
  final String? path;
  final String asset;
  final double? width;
  final double? height;
  final double radius;
  final String label;

  const PhotoBox({
    super.key,
    this.path,
    required this.asset,
    this.width,
    this.height,
    this.radius = 8,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(path?.trim() ?? '');
    final remote = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    final local = Image.asset(
      asset,
      // Les lits occupent la partie basse des cinq photos verticales.
      alignment: radius == 0 ? Alignment.center : const Alignment(0, 0.34),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return Semantics(
      label: label,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: remote
              ? Image.network(
                  uri.toString(),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  frameBuilder: (_, child, frame, _) =>
                      frame == null ? local : child,
                  errorBuilder: (_, _, _) => local,
                )
              : local,
        ),
      ),
    );
  }
}
