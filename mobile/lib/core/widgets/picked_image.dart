import 'dart:io' show File;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Affiche une image locale : un fichier sur téléphone, une adresse « blob » dans un navigateur.
Widget imageFromPath(String path, {BoxFit? fit, double? width, double? height}) {
  return kIsWeb
      ? Image.network(path, fit: fit, width: width, height: height)
      : Image.file(File(path), fit: fit, width: width, height: height);
}

/// Aperçu d'une image choisie par l'utilisateur (compatible téléphone et navigateur).
class PickedImage extends StatelessWidget {
  final XFile file;
  final BoxFit? fit;
  final double? width;
  final double? height;

  const PickedImage(this.file, {super.key, this.fit, this.width, this.height});

  @override
  Widget build(BuildContext context) => imageFromPath(file.path, fit: fit, width: width, height: height);
}
