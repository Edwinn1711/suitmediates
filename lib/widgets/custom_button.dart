import 'package:material_ui/material_ui.dart';

/// Full-width primary button.
class CustomButton extends StatelessWidget {
  const CustomButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(onPressed: onPressed, child: Text(label)),
  );
}
