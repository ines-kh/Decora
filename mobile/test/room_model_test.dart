import 'package:decora/models/room.dart';
import 'package:flutter_test/flutter_test.dart';

Room _room(double widthCm, double lengthCm) => Room(
  id: 'r',
  name: 'Test',
  type: RoomType.salon,
  widthCm: widthCm,
  lengthCm: lengthCm,
  budget: 1000,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('les dimensions sont affichées en mètres avec la virgule française', () {
    expect(_room(400, 500).dimensionsLabel, '4 × 5 m');
    expect(_room(450, 380).dimensionsLabel, '4,5 × 3,8 m');
    expect(_room(1000, 250).dimensionsLabel, '10 × 2,5 m');
    expect(_room(320, 380).dimensionsLabel, '3,2 × 3,8 m');
  });

  test('la surface se calcule à partir des centimètres', () {
    expect(_room(400, 500).areaM2, 20);
    expect(_room(4, 5).areaM2, closeTo(0.002, 0.0001), reason: 'le cas des cm tapés comme des mètres');
  });
}
