import 'package:flutter/material.dart';
import '../../data/avis_data.dart';
import '../../domain/models/avis.dart';
import '../../domain/models/chambre.dart';

class AvisScreen extends StatefulWidget {
  final Chambre chambre;
  const AvisScreen({super.key, required this.chambre});

  @override
  State<AvisScreen> createState() => _AvisScreenState();
}

class _AvisScreenState extends State<AvisScreen> {
  final _auteurCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  int _note = 0;

  // Avis de CETTE chambre seulement
  List<Avis> get _avis =>
      avisData.where((a) => a.chambreId == widget.chambre.id).toList();

  double get _moyenne {
    if (_avis.isEmpty) return 0;
    final somme = _avis.fold<int>(0, (s, a) => s + a.note);
    return somme / _avis.length;
  }

  @override
  void dispose() {
    _auteurCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _publier() {
    if (_auteurCtrl.text.trim().isEmpty || _note == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrez votre nom et une note')),
      );
      return;
    }
    setState(() {
      avisData.add(Avis(
        id: avisData.length + 1,
        chambreId: widget.chambre.id,
        auteur: _auteurCtrl.text.trim(),
        note: _note,
        commentaire: _commentCtrl.text.trim(),
      ));
      _auteurCtrl.clear();
      _commentCtrl.clear();
      _note = 0;
    });
  }

  // Dessine 5 étoiles (pleines ou vides)
  Widget _etoiles(int note) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          5,
          (i) => Icon(
            i < note ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 20,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final avis = _avis;

    return Scaffold(
      appBar: AppBar(title: Text('Avis : ${widget.chambre.nom}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Note moyenne
          Row(
            children: [
              Text(
                _moyenne.toStringAsFixed(1),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const Text(' / 5   '),
              _etoiles(_moyenne.round()),
              Text('   (${avis.length} avis)'),
            ],
          ),
          const Divider(height: 32),

          // 2. Liste des avis
          if (avis.isEmpty)
            const Text(
              'Aucun avis pour le moment.',
              style: TextStyle(color: Colors.grey),
            ),
          ...avis.map(
            (a) => Card(
              child: ListTile(
                title: Row(
                  children: [
                    Text(
                      a.auteur,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    _etoiles(a.note),
                  ],
                ),
                subtitle: Text(a.commentaire),
              ),
            ),
          ),
          const Divider(height: 32),

          // 3. Formulaire d'ajout
          const Text(
            'Votre avis',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _auteurCtrl,
            decoration: const InputDecoration(
              labelText: 'Votre nom',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Note : '),
              ...List.generate(
                5,
                (i) => IconButton(
                  icon: Icon(
                    i < _note ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () => setState(() => _note = i + 1),
                ),
              ),
            ],
          ),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Commentaire',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _publier,
            child: const Text("Publier l'avis"),
          ),
        ],
      ),
    );
  }
}