import 'package:decora/core/constants/env.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dans un navigateur, l\'adresse de l\'émulateur devient localhost', () {
    expect(Env.forPlatform('http://10.0.2.2:3000', web: true), 'http://localhost:3000');
  });

  test('sur téléphone ou émulateur, l\'adresse est conservée', () {
    expect(Env.forPlatform('http://10.0.2.2:3000', web: false), 'http://10.0.2.2:3000');
    expect(Env.forPlatform('http://192.168.0.8:3000', web: false), 'http://192.168.0.8:3000');
  });

  test('une autre adresse n\'est pas modifiée dans un navigateur', () {
    expect(Env.forPlatform('http://192.168.0.8:3000', web: true), 'http://192.168.0.8:3000');
    expect(Env.forPlatform('https://api.exemple.test', web: true), 'https://api.exemple.test');
  });
}
