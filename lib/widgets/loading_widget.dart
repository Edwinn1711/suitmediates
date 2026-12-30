import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({this.size = 36, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: size,
      child: const CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 3,
        semanticsLabel: AppStrings.loading,
      ),
    ),
  );
}
