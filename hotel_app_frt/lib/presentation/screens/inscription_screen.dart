import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/auth_service.dart';
import '../widgets/messages.dart';

class InscriptionScreen extends StatefulWidget {
  final String suite;
  const InscriptionScreen({super.key, required this.suite});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  bool _creation = false;
  bool _busy = false;
  final _auth = AuthService();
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

  Future<void> _connexion() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final avant = _auth.currentUser?.uid;
    setState(() => _busy = true);
    try {
      if (_creation) {
        await _auth.register(_emailCtrl.text, _mdpCtrl.text,
            _nomCtrl.text, _prenomCtrl.text, _telCtrl.text);
      } else {
        await _auth.login(_emailCtrl.text, _mdpCtrl.text);
      }
      if (mounted) context.go(widget.suite);
    } catch (e) {
      if (!mounted) return;
      if (_creation && _auth.currentUser != null && _auth.currentUser!.uid != avant) {
        informer(context, 'Compte créé. Complétez votre profil pour continuer.');
        context.go('/profil');
      } else {
        informer(context, messageErreur(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      informer(context, 'Entrez d’abord votre adresse e-mail.');
      return;
    }
    setState(() => _busy = true);
    try {
      await _auth.resetPassword(email);
      if (mounted) informer(context, 'Si un compte existe, un lien sera envoyé par e-mail.');
    } catch (e) {
      if (mounted) informer(context, messageErreur(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_creation ? 'Inscription' : 'Connexion'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _busy ? null : () => context.go('/'),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Hotel Elbahia',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(_creation
                      ? 'Créez votre compte pour réserver une chambre.'
                      : 'Connectez-vous pour voir les chambres et vos séjours.'),
                  const SizedBox(height: 20),
                  if (_creation) ...[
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
                        if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(tel)) return 'Numéro invalide (10 chiffres min.)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                  ],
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
                    validator: (v) => (v == null || (_creation ? v.length < 6 : v.isEmpty))
                        ? (_creation ? '6 caractères minimum' : 'Saisissez le mot de passe')
                        : null,
                  ),

                  if (!_creation)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _busy ? null : _reset,
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _busy ? null : _connexion,
                      child: Text(_busy ? 'Veuillez patienter…' :
                          (_creation ? 'Créer mon compte' : 'Connexion')),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () {
                      _formKey.currentState?.reset();
                      _mdpCtrl.clear();
                      setState(() => _creation = !_creation);
                    },
                    child: Text(_creation ? 'J’ai déjà un compte' : 'Créer un compte'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
