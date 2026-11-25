import 'package:flutter/material.dart';

BoxDecoration cardDecoration({
  Color color = Colors.white,
  double radius = 28,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: const [
    BoxShadow(color: Color(0x0D1F2638), blurRadius: 22, offset: Offset(0, 8)),
  ],
);
