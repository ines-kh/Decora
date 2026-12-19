import 'dart:convert';

import 'package:decora/core/constants/env.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Bundle extends CachingAssetBundle {
  final String? text;
  _Bundle(this.text);

  @override
  Future<ByteData> load(String key) async {
    if (text == null) throw Exception('absent');
    return ByteData.sublistView(utf8.encode(text!));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sans --dart-define, Cloudinary est lu dans le fichier local', () async {
    await Env.loadLocal(_Bundle('{"CLOUDINARY_CLOUD_NAME": "nuage", "CLOUDINARY_UPLOAD_PRESET": "preset"}'));
    expect(Env.cloudinaryCloudName, 'nuage');
    expect(Env.cloudinaryUploadPreset, 'preset');
  });

  test('sans fichier local, l\'application démarre quand même', () async {
    await Env.loadLocal(_Bundle(null));
    expect(Env.cloudinaryCloudName, '');
  });
}
