import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/session.dart';
import '../../domain/models/reservation_client.dart';
import '../../domain/models/utilisateur.dart';

class InscriptionScreen extends StatefulWidget {
  final ReservationClient reservation;

  const InscriptionScreen({super.key, required this.reservation});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mdpCtrl = TextEditingController();
  bool _cacher = true;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telCtrl.dispose();
    _emailCtrl.dispose();
    _mdpCtrl.dispose();
    super.dispose();
  }

  void _connexion() {
    if (!_formKey.currentState!.validate()) return;

    final r = widget.reservation;

    // On mémorise l'utilisateur et sa réservation
    Session.utilisateur = Utilisateur(
      nom: _nomCtrl.text.trim(),
      prenom: _prenomCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
    );
    Session.reservations.add(r);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Réservation confirmée'),
        content: Text(
          'Bienvenue ${_prenomCtrl.text.trim()} ${_nomCtrl.text.trim()} !\n'
          'Un email de confirmation a été envoyé à ${_emailCtrl.text.trim()}\n\n'
          '${r.chambre.nom}\n'
          '${r.nuits} nuit(s) · ${r.total.toStringAsFixed(0)} MAD',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/chambres');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _motDePasseOublie() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mot de passe oublié'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Votre numéro de téléphone',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Un code de réinitialisation a été envoyé'),
                ),
              );
            },
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;

    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bed),
                  title: Text(r.chambre.nom),
                  subtitle: Text('${r.nuits} nuit(s)'),
                  trailing: Text(
                    '${r.total.toStringAsFixed(0)} MAD',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Créez votre compte pour finaliser la réservation',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),

              // Nom
              TextFormField(
                controller: _nomCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Entrez votre nom' : null,
              ),
              const SizedBox(height: 12),

              // Prénom
              TextFormField(
                controller: _prenomCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Prénom',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Entrez votre prénom'
                    : null,
              ),
              const SizedBox(height: 12),

              // Téléphone
              TextFormField(
                controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final tel = (v ?? '').replaceAll(' ', '');
                  if (tel.length < 10) return 'Numéro invalide (10 chiffres min.)';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final email = (v ?? '').trim();
                  final valide = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!valide.hasMatch(email)) return 'Email invalide';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Mot de passe
              TextFormField(
                controller: _mdpCtrl,
                obscureText: _cacher,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _cacher ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _cacher = !_cacher),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? '6 caractères minimum'
                    : null,
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _motDePasseOublie,
                  child: const Text('Mot de passe oublié ?'),
                ),
              ),
              const SizedBox(height: 8),

              // Bouton Connexion
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _connexion,
                  child: const Text(
                    'Connexion',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}