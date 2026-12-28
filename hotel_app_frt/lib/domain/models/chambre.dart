class Chambre {
  final int id;
  final String nom;
  final String type;
  final double prixNuit;
  final int capacite;
  final String description;
  final bool disponible;
  final String? image;

  const Chambre({
    required this.id,
    required this.nom,
    required this.type,
    required this.prixNuit,
    required this.capacite,
    required this.description,
    required this.disponible,
    this.image,
  });
}