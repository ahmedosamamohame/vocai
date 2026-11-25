import 'package:flutter/material.dart';

class InlineLoader extends StatelessWidget {
  const InlineLoader({super.key, this.padding = 40});

  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(padding),
    child: const Center(child: CircularProgressIndicator()),
  );
}
