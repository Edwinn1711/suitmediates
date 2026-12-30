import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Full-bleed mesh gradient of the first screen.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: _MeshGradientPainter(), size: Size.infinite),
  );
}

class _MeshGradientPainter extends CustomPainter {
  const _MeshGradientPainter();

  /// Column and row positions as fractions of the canvas size.
  static const _columns = [0.0, 0.196, 0.395, 0.594, 0.865, 1.0];
  static const _rows = [0.0, 0.16, 0.4, 0.506, 0.599, 0.684, 0.839, 0.919, 1.0];

  static const _colors = [
    [0xFF4E91AD, 0xFF4DA1AD, 0xFF57A7A9, 0xFF5CA8A7, 0xFF7EB3A7, 0xFF8DBBA8],
    [0xFF3D88A7, 0xFF3F98A9, 0xFF48A1AC, 0xFF55A6A7, 0xFF7CB2A7, 0xFF8EBCA9],
    [0xFF447EA2, 0xFF498AA6, 0xFF5292A8, 0xFF5E99AC, 0xFF70A6A7, 0xFF7DAFA7],
    [0xFF5B81A6, 0xFF6A8BAA, 0xFF6C91AD, 0xFF7097A9, 0xFF729FA4, 0xFF76A7A4],
    [0xFF788BAA, 0xFF8196AD, 0xFF7C96AA, 0xFF7695A7, 0xFF6E98A2, 0xFF6E9EA2],
    [0xFF8A94AD, 0xFF8E98AA, 0xFF7E95A6, 0xFF6C92A2, 0xFF61909E, 0xFF5E929D],
    [0xFF7780A1, 0xFF7087A3, 0xFF60859B, 0xFF4F8097, 0xFF467E92, 0xFF457F92],
    [0xFF526991, 0xFF496E96, 0xFF3E7096, 0xFF396E91, 0xFF386E8C, 0xFF39718C],
    [0xFF335082, 0xFF2C5386, 0xFF285989, 0xFF275E8B, 0xFF2C6488, 0xFF2D6688],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final columnCount = _columns.length;
    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      [
        for (final row in _rows)
          for (final column in _columns)
            Offset(column * size.width, row * size.height),
      ],
      colors: [
        for (final row in _colors)
          for (final color in row) Color(color),
      ],
      indices: [
        for (var row = 0; row < _rows.length - 1; row++)
          for (var column = 0; column < columnCount - 1; column++)
            ..._cellIndices(row * columnCount + column, columnCount),
      ],
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }

  static List<int> _cellIndices(int topLeft, int columnCount) {
    final bottomLeft = topLeft + columnCount;
    return [
      topLeft,
      topLeft + 1,
      bottomLeft,
      topLeft + 1,
      bottomLeft + 1,
      bottomLeft,
    ];
  }

  @override
  bool shouldRepaint(_MeshGradientPainter oldDelegate) => false;
}
