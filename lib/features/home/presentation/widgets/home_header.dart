import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons/circle_button.dart';
import '../../../../core/widgets/layout/screen_title.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.name});

  final String name;

  String get _initial =>
      name.isEmpty ? '؟' : name.characters.first.toUpperCase();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          CircleButton(
            icon: Icons.translate_rounded,
            onTap: () => context.read<SettingsCubit>().toggleLang(),
          ),
          const Spacer(),
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.lavenderCard,
            child: Text(
              _initial,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 22),
      ScreenTitle('${context.tr('hello')}${name.isEmpty ? '' : '، $name'}'),
      const SizedBox(height: 4),
      Text(
        context.tr('home_sub'),
        style: const TextStyle(color: AppColors.muted),
      ),
    ],
  );
}
