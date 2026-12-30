import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';

/// White header with a back button, a centered title and a bottom divider.
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const ScreenHeader({required this.title, super.key});

  static const double _toolbarHeight = 50;

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight + 1);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: _toolbarHeight,
    leadingWidth: 64,
    leading: Center(
      child: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        tooltip: AppStrings.back,
        icon: const CustomPaint(size: Size(8, 15), painter: _ChevronPainter()),
      ),
    ),
    title: Text(title),
    bottom: const PreferredSize(
      preferredSize: Size.fromHeight(1),
      child: Divider(),
    ),
  );
}

/// Thin back chevron from the design.
class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.backIcon
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => false;
}
