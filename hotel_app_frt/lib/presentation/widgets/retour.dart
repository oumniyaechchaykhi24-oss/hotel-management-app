import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Une URL ouverte directement dans Chrome n'a pas toujours de page précédente.
class Retour extends StatelessWidget {
  const Retour({super.key});

  @override
  Widget build(BuildContext context) => BackButton(
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/chambres');
      }
    },
  );
}
