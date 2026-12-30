import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Circular, disk-cached avatar with a placeholder that doubles as fallback.
class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.url, this.size = 49, super.key});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: url.isEmpty
          ? const _AvatarFallback()
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 200),
              fadeOutDuration: const Duration(milliseconds: 200),
              placeholder: (_, _) => const _AvatarFallback(),
              errorWidget: (_, _, _) => const _AvatarFallback(),
            ),
    ),
  );
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.divider,
    child: Icon(Icons.person, color: AppColors.textSecondary),
  );
}
