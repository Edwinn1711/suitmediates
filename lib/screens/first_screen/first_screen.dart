import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/message_dialog.dart';

class FirstScreen extends StatefulWidget {
  const FirstScreen({super.key});

  @override
  State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _sentenceController;

  @override
  void initState() {
    super.initState();
    final appProvider = context.read<AppProvider>();
    _nameController = TextEditingController(text: appProvider.name);
    _sentenceController = TextEditingController(text: appProvider.sentence);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sentenceController.dispose();
    super.dispose();
  }

  void _checkPalindrome() {
    FocusManager.instance.primaryFocus?.unfocus();
    final (title, message) = switch (context
        .read<AppProvider>()
        .checkPalindrome()) {
      PalindromeResult.emptyInput => (
        AppStrings.validationTitle,
        AppStrings.emptySentence,
      ),
      PalindromeResult.palindrome => (
        AppStrings.palindromeTitle,
        AppStrings.isPalindrome,
      ),
      PalindromeResult.notPalindrome => (
        AppStrings.palindromeTitle,
        AppStrings.notPalindrome,
      ),
    };
    showMessageDialog(context, title: title, message: message);
  }

  void _goNext() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!context.read<AppProvider>().hasName) {
      showMessageDialog(
        context,
        title: AppStrings.validationTitle,
        message: AppStrings.emptyName,
      );
      return;
    }
    AppRouter.openSecondScreen(context);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.read<AppProvider>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Outside the Scaffold so that the keyboard does not resize it.
          const GradientBackground(),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  32,
                  MediaQuery.sizeOf(context).height * 0.175,
                  32,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Column(
                      children: [
                        const _ProfileIcon(),
                        const SizedBox(height: 58),
                        CustomTextField(
                          controller: _nameController,
                          hintText: AppStrings.nameHint,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.words,
                          onChanged: appProvider.updateName,
                        ),
                        const SizedBox(height: 22),
                        CustomTextField(
                          controller: _sentenceController,
                          hintText: AppStrings.palindromeHint,
                          textInputAction: TextInputAction.done,
                          onChanged: appProvider.updateSentence,
                          onSubmitted: (_) => _checkPalindrome(),
                        ),
                        const SizedBox(height: 41),
                        CustomButton(
                          label: AppStrings.check,
                          onPressed: _checkPalindrome,
                        ),
                        const SizedBox(height: 8),
                        CustomButton(
                          label: AppStrings.next,
                          onPressed: _goNext,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative icon from the wireframe; the specification gives it no action.
class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 116,
    height: 116,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.45),
    ),
    child: const Icon(Icons.person_add_alt_1, size: 32, color: Colors.white),
  );
}
