import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';

class PublicQrCode extends StatelessWidget {
  const PublicQrCode({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bg, width: 2),
      ),
      child: QrImageView(data: data, size: 180, backgroundColor: Colors.white),
    ),
  );
}
