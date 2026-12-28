class Avis {
  final int id;
  final int chambreId;
  final String auteur;
  final int note; // de 1 à 5
  final String commentaire;

  const Avis({
    required this.id,
    required this.chambreId,
    required this.auteur,
    required this.note,
    required this.commentaire,
  });
}