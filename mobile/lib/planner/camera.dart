import 'dart:math' as math;

import 'vec3.dart';

/// Un point de l'espace projeté à l'écran.
class ScreenPoint {
  final double x;
  final double y;

  /// Distance devant la caméra (sert à trier les faces).
  final double depth;
  const ScreenPoint(this.x, this.y, this.depth);
}

class Ray {
  final Vec3 origin;
  final Vec3 direction;
  const Ray(this.origin, this.direction);

  /// Point où le rayon coupe le plan horizontal y = [height], ou null s'il ne le coupe pas.
  Vec3? hitHorizontalPlane(double height) {
    if (direction.y.abs() < 1e-9) return null;
    final t = (height - origin.y) / direction.y;
    if (t < 0) return null;
    return origin + direction * t;
  }
}

/// Caméra qui tourne autour de la pièce : 360° horizontalement, inclinaison et zoom limités.
class OrbitCamera {
  double yaw;
  double pitch;
  double distance;
  Vec3 target;

  /// Recul maximal : s'adapte à la taille de la pièce pour qu'une grande pièce tienne à l'écran.
  double farLimit;
  final double fovY;

  static const minPitch = 0.22;
  static const maxPitch = 1.45;
  static const minDistance = 220.0;
  static const maxDistance = 1800.0;

  OrbitCamera({
    this.yaw = 0.55,
    this.pitch = 0.8,
    this.distance = 700,
    this.farLimit = maxDistance,
    this.target = const Vec3(0, 90, 0),
    this.fovY = 0.9,
  });

  /// Cadre une pièce de [width] × [length] cm, au centre de l'écran.
  factory OrbitCamera.framing(double width, double length) {
    final cam = OrbitCamera(target: Vec3(width / 2, 70, length / 2));
    final framed = math.max(width, length) * 1.55 + 220;
    cam.farLimit = math.max(maxDistance, framed * 1.8);
    cam.distance = framed.clamp(minDistance, cam.farLimit);
    return cam;
  }

  Vec3 get position =>
      target + Vec3(math.cos(pitch) * math.sin(yaw), math.sin(pitch), math.cos(pitch) * math.cos(yaw)) * distance;

  Vec3 get forward => (target - position).normalized();
  Vec3 get right => forward.cross(const Vec3(0, 1, 0)).normalized();
  Vec3 get up => right.cross(forward);

  /// Tourne de [dx] / [dy] pixels de glissement. Le tour horizontal n'a aucune limite (360°).
  void orbit(double dx, double dy) {
    yaw = (yaw - dx * 0.008) % (2 * math.pi);
    pitch = (pitch + dy * 0.006).clamp(minPitch, maxPitch);
  }

  void zoom(double factor) {
    distance = (distance / factor).clamp(minDistance, farLimit);
  }

  double _focal(double viewHeight) => (viewHeight / 2) / math.tan(fovY / 2);

  /// Projette un point de l'espace ; null s'il est derrière la caméra.
  ScreenPoint? project(Vec3 p, double viewWidth, double viewHeight) {
    final v = p - position;
    final zc = v.dot(forward);
    if (zc < 10) return null;
    final f = _focal(viewHeight);
    return ScreenPoint(viewWidth / 2 + f * v.dot(right) / zc, viewHeight / 2 - f * v.dot(up) / zc, zc);
  }

  /// Rayon qui part de la caméra et traverse le point d'écran ([sx], [sy]).
  Ray rayThrough(double sx, double sy, double viewWidth, double viewHeight) {
    final f = _focal(viewHeight);
    final dir = (forward + right * ((sx - viewWidth / 2) / f) - up * ((sy - viewHeight / 2) / f)).normalized();
    return Ray(position, dir);
  }
}
