import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Ouvre un choix Caméra / Galerie et retourne le fichier choisi.
Future<File?> pickImage(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Prendre une photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choisir dans la galerie'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  final picked = await ImagePicker().pickImage(source: source, imageQuality: 75, maxWidth: 1600);
  return picked == null ? null : File(picked.path);
}

/// Zone d'image cliquable pour les formulaires.
class PhotoPickerBox extends StatelessWidget {
  final File? file;
  final String? url;
  final ValueChanged<File> onPicked;
  final double height;

  const PhotoPickerBox({super.key, this.file, this.url, required this.onPicked, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final hasImage = file != null || (url != null && url!.isNotEmpty);
    return GestureDetector(
      onTap: () async {
        final f = await pickImage(context);
        if (f != null) onPicked(f);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (file != null)
                Image.file(file!, fit: BoxFit.cover)
              else if (hasImage)
                NetImage(url)
              else
                Container(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined, size: 40, color: AppColors.primary),
                      SizedBox(height: 8),
                      Text('Ajouter une photo', style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                ),
              if (hasImage)
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.edit, color: AppColors.primary, size: 20),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
