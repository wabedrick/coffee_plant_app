import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final icon = img.Image(width: size, height: size);

  const topColor = [24, 78, 27];
  const bottomColor = [67, 160, 71];

  for (int y = 0; y < size; y++) {
    final t = y / (size - 1);
    final r = (topColor[0] + (bottomColor[0] - topColor[0]) * t).round();
    final g = (topColor[1] + (bottomColor[1] - topColor[1]) * t).round();
    final b = (topColor[2] + (bottomColor[2] - topColor[2]) * t).round();

    for (int x = 0; x < size; x++) {
      icon.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  void drawCircle(int cx, int cy, int radius, int r, int g, int b, int a) {
    final radiusSq = radius * radius;
    final minX = max(0, cx - radius);
    final maxX = min(size - 1, cx + radius);
    final minY = max(0, cy - radius);
    final maxY = min(size - 1, cy + radius);

    for (int y = minY; y <= maxY; y++) {
      for (int x = minX; x <= maxX; x++) {
        final dx = x - cx;
        final dy = y - cy;
        if (dx * dx + dy * dy <= radiusSq) {
          icon.setPixelRgba(x, y, r, g, b, a);
        }
      }
    }
  }

  const petalColor = [255, 255, 255];
  final cx = size ~/ 2;
  final cy = size ~/ 2;

  drawCircle(
    cx,
    cy - 200,
    200,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    235,
  );
  drawCircle(
    cx,
    cy + 200,
    200,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    235,
  );
  drawCircle(
    cx - 200,
    cy,
    200,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    235,
  );
  drawCircle(
    cx + 200,
    cy,
    200,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    235,
  );

  drawCircle(
    cx - 140,
    cy - 140,
    170,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    220,
  );
  drawCircle(
    cx + 140,
    cy - 140,
    170,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    220,
  );
  drawCircle(
    cx - 140,
    cy + 140,
    170,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    220,
  );
  drawCircle(
    cx + 140,
    cy + 140,
    170,
    petalColor[0],
    petalColor[1],
    petalColor[2],
    220,
  );

  drawCircle(cx, cy, 220, petalColor[0], petalColor[1], petalColor[2], 255);

  for (int y = cy + 150; y < cy + 320; y++) {
    for (int x = cx - 35; x <= cx + 35; x++) {
      icon.setPixelRgba(x, y, 236, 255, 238, 255);
    }
  }

  final leafColor = [200, 255, 210];
  for (int y = cy + 220; y <= cy + 350; y++) {
    final progress = (y - (cy + 220)) / 130;
    final halfWidth = (80 * (1 - progress)).round() + 10;
    for (int x = cx - halfWidth; x <= cx + halfWidth; x++) {
      icon.setPixelRgba(x, y, leafColor[0], leafColor[1], leafColor[2], 255);
    }
  }

  final output = File('assets/icons/app_icon.png');
  output.createSync(recursive: true);
  output.writeAsBytesSync(img.encodePng(icon));
  print('Generated assets/icons/app_icon.png');
}
