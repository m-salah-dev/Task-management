import 'package:flutter/material.dart';
import 'package:user_directory/screens/task_FlowApp.dart';

void main() => runApp(const TaskFlowApp());

class AppBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  const AppBackButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
    );
  }
}
