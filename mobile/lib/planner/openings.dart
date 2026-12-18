import 'layout.dart';
import 'vec3.dart';

enum WallSide { north, south, west, east }

/// Une porte ou une fenêtre dans un mur. Nord : z = 0, sud : z = longueur, ouest : x = 0, est : x = largeur.
class RoomOpening {
  final WallSide wall;

  /// Position du centre le long du mur (en cm depuis l'angle gauche, vu de l'intérieur).
  final double center;
  final double width;
  final double height;

  /// Hauteur du bas de l'ouverture (0 pour une porte).
  final double bottom;
  final bool isDoor;

  const RoomOpening({
    required this.wall,
    required this.center,
    required this.width,
    required this.height,
    this.bottom = 0,
    this.isDoor = false,
  });

  const RoomOpening.door(this.wall, this.center, {this.width = 90, this.height = 205}) : bottom = 0, isDoor = true;

  const RoomOpening.window(this.wall, this.center, {this.width = 120, this.height = 120, this.bottom = 90})
    : isDoor = false;

  /// Vecteur qui pointe vers l'intérieur de la pièce.
  Vec3 get inward => switch (wall) {
    WallSide.north => const Vec3(0, 0, 1),
    WallSide.south => const Vec3(0, 0, -1),
    WallSide.west => const Vec3(1, 0, 0),
    WallSide.east => const Vec3(-1, 0, 0),
  };

  /// Point au sol, sur le mur, à la position [along] (en cm le long du mur).
  Vec3 pointOnWall(RoomSpace room, double along, double y, [double inset = 0]) => switch (wall) {
    WallSide.north => Vec3(along, y, inset),
    WallSide.south => Vec3(room.width - along, y, room.length - inset),
    WallSide.west => Vec3(inset, y, room.length - along),
    WallSide.east => Vec3(room.width - inset, y, along),
  };

  /// Zone qui doit rester libre devant une porte : (x0, z0, x1, z1) en cm.
  ({double x0, double z0, double x1, double z1}) clearance(RoomSpace room, {double depth = 90}) {
    final a = pointOnWall(room, center - width / 2 - 5, 0);
    final b = pointOnWall(room, center + width / 2 + 5, 0, depth);
    return (x0: a.x < b.x ? a.x : b.x, z0: a.z < b.z ? a.z : b.z, x1: a.x < b.x ? b.x : a.x, z1: a.z < b.z ? b.z : a.z);
  }
}
