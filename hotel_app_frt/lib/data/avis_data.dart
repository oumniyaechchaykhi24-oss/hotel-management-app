import '../domain/models/avis.dart';

// Pas "const" : on doit pouvoir ajouter des avis avec add()
final List<Avis> avisData = [
  const Avis(
    id: 1,
    chambreId: 1,
    auteur: 'Sara',
    note: 5,
    commentaire: 'Très calme, accueil parfait.',
  ),
  const Avis(
    id: 2,
    chambreId: 1,
    auteur: 'Youssef',
    note: 4,
    commentaire: 'Propre, bon rapport qualité/prix.',
  ),
  const Avis(
    id: 3,
    chambreId: 2,
    auteur: 'Imane',
    note: 5,
    commentaire: 'Décor magnifique, lit très confortable.',
  ),
];