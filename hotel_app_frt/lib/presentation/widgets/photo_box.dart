import 'package:flutter/material.dart';

class PhotoBox extends StatelessWidget {
  final String? path; // chemin de la photo (null = pas encore de photo)
  final double? width;
  final double? height;
  final double radius;
  final String label;

  const PhotoBox({
    super.key,
    this.path,
    this.width,
    this.height,
    this.radius = 8,
    this.label = 'Photo à ajouter',
  });

  // Le cadre vide affiché quand il n'y a pas de photo
  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_camera_outlined, color: scheme.primary, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.primary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: path == null
          ? _placeholder(context)
          : Image.asset(
              path!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              // Si le fichier est introuvable : on garde le cadre vide
              errorBuilder: (ctx, err, stack) => _placeholder(ctx),
            ),
    );
  }
}