import '../widgets/retour.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/user_service.dart';
import '../widgets/messages.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilState();
}

class _ProfilState extends State<ProfilScreen> {
  final service = UserService();
  final auth = AuthService();
  final form = GlobalKey<FormState>();
  final nom = TextEditingController();
  final prenom = TextEditingController();
  final tel = TextEditingController();
  bool busy = false;
  late Future<UserModel?> profil = _charger();

  Future<UserModel?> _charger() async {
    final client = await service.getUser(auth.currentUser!.uid);
    if (mounted) {
      nom.text = client?.nom ?? '';
      prenom.text = client?.prenom ?? '';
      tel.text = client?.telephone ?? '';
    }
    return client;
  }

  @override
  void dispose() {
    nom.dispose();
    prenom.dispose();
    tel.dispose();
    super.dispose();
  }

  Future<void> _save(bool nouveau) async {
    if (!form.currentState!.validate() || busy) return;
    final user = auth.currentUser;
    if (user == null) return;
    final client = UserModel(uid: user.uid, email: user.email!,
        nom: nom.text.trim(), prenom: prenom.text.trim(), telephone: tel.text.trim());
    setState(() => busy = true);
    try {
      if (nouveau) {
        await service.addUser(client);
      } else {
        await service.updateUser(client);
      }
      if (!mounted) return;
      setState(() { profil = Future.value(client); });
      informer(context, 'Profil enregistré.');
    } catch (e) {
      if (mounted) informer(context, messageErreur(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _champ(String titre, IconData icon, TextEditingController ctrl) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: ctrl,
          enabled: !busy,
          keyboardType: ctrl == tel ? TextInputType.phone : TextInputType.name,
          decoration: InputDecoration(labelText: titre, prefixIcon: Icon(icon),
              border: const OutlineInputBorder()),
          validator: (v) {
            final value = v?.trim() ?? '';
            if (value.isEmpty) return 'Champ obligatoire';
            if (ctrl == tel && !RegExp(r'^\+?[0-9]{10,15}$')
                .hasMatch(value.replaceAll(' ', ''))) { return 'Numéro invalide'; }
            return null;
          },
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const Retour(), title: const Text('Mon profil')),
    body: FutureBuilder<UserModel?>(
      future: profil,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) { return Echec(snap.error!, () =>
            setState(() { profil = _charger(); })); }
        final u = snap.data;
        final initiales = [u?.prenom, u?.nom].whereType<String>()
            .where((s) => s.isNotEmpty).map((s) => String.fromCharCode(s.runes.first))
            .join().toUpperCase();
        return Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(key: form, child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(child: CircleAvatar(radius: 48, child: initiales.isEmpty
                  ? const Icon(Icons.person)
                  : Text(initiales, style: const TextStyle(fontSize: 32)))),
              const SizedBox(height: 16),
              Center(child: Text(auth.currentUser?.email ?? '')),
              const SizedBox(height: 24),
              _champ('Nom', Icons.person, nom),
              _champ('Prénom', Icons.person_outline, prenom),
              _champ('Téléphone', Icons.phone, tel),
              ElevatedButton(onPressed: busy ? null : () => _save(u == null),
                child: Text(busy ? 'Enregistrement…' : 'Enregistrer')),
            ],
          )),
        ));
      },
    ),
  );
}
