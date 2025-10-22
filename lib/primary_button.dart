import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onClick;

  const PrimaryButton({super.key, required this.text, this.onClick});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        minimumSize: Size(120, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      onPressed: onClick,
      child: Text(text, style: TextStyle(fontSize: 22, color: Colors.white)),
    );
  }
}
