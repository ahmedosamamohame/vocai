import 'package:flutter/material.dart';

class TitledAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TitledAppBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: Colors.transparent,
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    actions: actions,
  );
}
