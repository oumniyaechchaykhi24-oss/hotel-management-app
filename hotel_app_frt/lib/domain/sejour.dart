DateTime jour(DateTime valeur) =>
    DateTime.utc(valeur.year, valeur.month, valeur.day);

DateTime aujourdhui() => jour(DateTime.now().toUtc());

String dateCourte(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String montant(num prix) =>
    '${prix.toStringAsFixed(prix % 1 == 0 ? 0 : 2)} MAD';

int nuits(DateTime debut, DateTime fin) =>
    jour(fin).difference(jour(debut)).inDays;

String? erreurSejour(DateTime debut, DateTime fin, {DateTime? aujourdHui}) {
  if (jour(debut).isBefore(jour(aujourdHui ?? aujourdhui()))) {
    return 'La date d’arrivée est passée.';
  }
  final duree = nuits(debut, fin);
  if (duree < 1 || duree > 7) return 'Choisissez entre 1 et 7 nuits.';
  return null;
}
