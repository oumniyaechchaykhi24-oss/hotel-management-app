import '../domain/models/chambre.dart';

class _TypeChambre {
  final String type;
  final double prix;
  final int capacite;
  final String description;
  final String image;

  const _TypeChambre(
    this.type,
    this.prix,
    this.capacite,
    this.description,
    this.image,
  );
}

const List<_TypeChambre> _types = [
  _TypeChambre('Simple', 300, 1,
      'Chambre simple pour 1 personne, calme et confortable.',
      'assets/images/room_1p.jpg'),
  _TypeChambre('Double', 500, 2,
      'Chambre double avec grand lit, idéale pour un couple.',
      'assets/images/room_2p.jpg'),
  _TypeChambre('Triple', 700, 3,
      'Chambre spacieuse avec 3 lits pour 3 personnes.',
      'assets/images/room_3p2.jpg'),
  _TypeChambre('Familiale', 900, 4,
      'Grande chambre familiale, parfaite pour 4 personnes.',
      'assets/images/room_fm.jpg'),
  _TypeChambre('Luxe', 1200, 2,
      'Suite de luxe avec salon privé et finitions haut de gamme.',
      'assets/images/room_luxe2.jpg'),
];

List<Chambre> _genererChambres() {
  final liste = <Chambre>[];
  var id = 1;

  for (final t in _types) {
    for (var n = 1; n <= 4; n++) {
      liste.add(Chambre(
        id: id,
        nom: 'Chambre ${t.type} $n',
        type: t.type,
        prixNuit: t.prix,
        capacite: t.capacite,
        description: t.description,
        disponible: true,
        image: t.image,
      ));
      id++;
    }
  }
  return liste;
}

final List<Chambre> chambresData = _genererChambres();