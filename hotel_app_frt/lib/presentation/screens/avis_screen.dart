import '../widgets/retour.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/services/avis_service.dart';
import '../../domain/models/room_model.dart';
import '../widgets/messages.dart';

class AvisScreen extends StatefulWidget {
  final RoomModel chambre;
  const AvisScreen({super.key, required this.chambre});
  @override
  State<AvisScreen> createState() => _AvisScreenState();
}

class _AvisScreenState extends State<AvisScreen> {
  final _auteurCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  late final service = AvisService(widget.chambre.id);
  late Future<List<Avis>> _liste = service.lire();
  int _note = 0;
  bool _busy = false;

  @override
  void dispose() {
    _auteurCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _publier() async {
    if (_busy) return;
    if (_auteurCtrl.text.trim().isEmpty || _note == 0) {
      informer(context, 'Entrez votre nom et une note.');
      return;
    }
    setState(() => _busy = true);
    try {
      await service.publier(_auteurCtrl.text, _note, _commentCtrl.text);
      if (!mounted) return;
      _commentCtrl.clear();
      _auteurCtrl.clear();
      setState(() {
        _note = 0;
        _liste = service.lire();
      });
      informer(context, 'Avis publié.');
    } catch (error) {
      if (mounted) informer(context, messageErreur(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _etoiles(int note) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) => Icon(
      i < note ? Icons.star : Icons.star_border, color: Colors.amber, size: 20,
    )),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const Retour(), title: Text('Avis · ${widget.chambre.nom}')),
    body: FutureBuilder<List<Avis>>(
      future: _liste,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          final error = snap.error!;
          return Echec(
            error is FirebaseException && error.code == 'permission-denied'
              ? Exception('Les avis ne sont pas activés sur ce projet Firebase.')
              : error,
            () => setState(() { _liste = service.lire(); }),
          );
        }
        final avis = snap.data!;
        final moyenne = avis.isEmpty ? 0.0 :
            avis.fold<int>(0, (s, a) => s + a.note) / avis.length;
        return Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${moyenne.toStringAsFixed(1)} / 5',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  _etoiles(moyenne.round()),
                  Text('(${avis.length} avis)'),
                ],
              ),
              const Divider(height: 32),
              if (avis.isEmpty) const Text('Aucun avis pour le moment.'),
              for (final a in avis)
                Card(child: ListTile(
                  title: Wrap(spacing: 8, children: [
                    Text(a.auteur, style: const TextStyle(fontWeight: FontWeight.bold)),
                    _etoiles(a.note),
                  ]),
                  subtitle: Text(a.commentaire),
                )),
              const Divider(height: 32),
              const Text('Votre avis', style: TextStyle(fontSize: 18,
                  fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: _auteurCtrl, maxLength: 60,
                decoration: const InputDecoration(labelText: 'Nom affiché ou pseudo',
                  border: OutlineInputBorder())),
              Wrap(children: List.generate(5, (i) => IconButton(
                tooltip: '${i+1} / 5',
                icon: Icon(i < _note ? Icons.star : Icons.star_border,
                    color: Colors.amber),
                onPressed: _busy ? null : () => setState(() => _note = i + 1),
              ))),
              TextField(controller: _commentCtrl, maxLines: 3, maxLength: 1000,
                decoration: const InputDecoration(labelText: 'Commentaire',
                  border: OutlineInputBorder())),
              ElevatedButton(onPressed: _busy ? null : _publier,
                  child: Text(_busy ? 'Publication…' : 'Publier l’avis')),
            ],
          ),
        ));
      },
    ),
  );
}
