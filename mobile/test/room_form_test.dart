import 'package:decora/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dimensions d\'une pièce saisies en mètres', () {
    String? check(String? v) => Validators.roomDimensionMeters(v, field: 'La largeur');

    test('des valeurs normales sont acceptées (virgule ou point)', () {
      expect(check('4'), isNull);
      expect(check('4,5'), isNull);
      expect(check('3.8'), isNull);
      expect(check('0,5'), isNull);
      expect(check('50'), isNull);
    });

    test('un champ vide ou illisible est refusé', () {
      expect(check(''), contains('obligatoire'));
      expect(check(null), contains('obligatoire'));
      expect(check('abc'), contains('nombre'));
    });

    test('une dimension trop petite est refusée avec une aide', () {
      expect(check('0'), contains('au moins 0,5 m'));
      expect(check('0,2'), contains('mètres'));
    });

    test('des centimètres tapés par erreur sont repérés', () {
      final msg = check('400');
      expect(msg, contains('trop grande'));
      expect(msg, contains('en mètres'));
    });
  });
}
