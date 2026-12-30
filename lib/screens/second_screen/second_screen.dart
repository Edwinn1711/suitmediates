import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/screen_header.dart';

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  Future<void> _chooseUser(BuildContext context) async {
    final appProvider = context.read<AppProvider>();
    final user = await AppRouter.openUserPicker(context);
    if (user != null) appProvider.selectUser(user);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select<AppProvider, String>((app) => app.name);
    final selectedUserName = context.select<AppProvider, String?>(
      (app) => app.selectedUser?.fullName,
    );

    return Scaffold(
      appBar: const ScreenHeader(title: AppStrings.secondScreenTitle),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.welcome,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              // Slightly above the middle of the free space, which is the
              // middle of the whole screen.
              child: Align(
                alignment: const Alignment(0, -0.125),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    selectedUserName ?? AppStrings.selectedUserPlaceholder,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                32,
                16,
                32,
                math.max(28, MediaQuery.paddingOf(context).bottom + 8),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: CustomButton(
                    label: AppStrings.chooseUser,
                    onPressed: () => _chooseUser(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
