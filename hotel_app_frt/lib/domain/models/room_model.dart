class RoomModel {
  final String id;
  final String numero;
  final String type;
  final double prix;
  final int capacite;
  final String description;
  final String imageUrl;
  final bool active;

  RoomModel({
    required this.id,
    required this.numero,
    required this.type,
    required this.prix,
    required this.capacite,
    required this.description,
    required this.imageUrl,
    required this.active,
  });

  Map<String, dynamic> toMap() {
    return {
      'numero': numero,
      'type': type,
      'prix': prix,
      'capacite': capacite,
      'description': description,
      'imageUrl': imageUrl,
      'active': active,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map, String id) {
    for (final champ in ['numero', 'type', 'description']) {
      if (map[champ] is! String) {
        throw Exception('Erreur dans $id : champ $champ absent ou incorrect');
      }
    }

    return RoomModel(
      id: id,
      numero: map['numero'],
      type: map['type'],
      prix: (map['prix'] as num).toDouble(),
      capacite: map['capacite'],
      description: map['description'],
      imageUrl: map['imageUrl'] as String? ?? '',
      active: map['active'],
    );
  }
}

extension AffichageChambre on RoomModel {
  String get nom => 'Chambre $numero';
}
