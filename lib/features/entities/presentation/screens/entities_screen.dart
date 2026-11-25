import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/layout/empty_message.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../data/entities_repository.dart';
import '../dialogs/add_entity_dialog.dart';
import '../dialogs/entity_link_dialog.dart';
import '../widgets/entity_card.dart';

class EntitiesScreen extends StatefulWidget {
  const EntitiesScreen({super.key});

  @override
  State<EntitiesScreen> createState() => _EntitiesScreenState();
}

class _EntitiesScreenState extends State<EntitiesScreen> {
  List<EntityItem> _items = [];
  bool _loading = true;
  ApiException? _error;

  EntitiesRepository get _repo => context.read<EntitiesRepository>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _repo.list();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _loading = false);
  }

  String _linkFor(EntityItem entity) {
    final base = context.read<SettingsCubit>().state.normalizedBaseUrl;
    return '$base${entity.formPath}';
  }

  Future<void> _toggleActive(EntityItem entity, bool active) async {
    try {
      await _repo.setActive(entity.id, active);
      await _load();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
  }

  Future<void> _add() async {
    final draft = await showAddEntityDialog(context);
    if (draft == null) return;
    try {
      await _repo.add(type: draft.type, name: draft.name);
      await _load();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
  }

  Widget _body() {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return ErrorBox(error: _error, onRetry: _load);
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Text(
            context.tr('x_entities_hint'),
            style: const TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 14),
          if (_items.isEmpty) EmptyMessage(context.tr('x_no_entities')),
          for (final entity in _items)
            EntityCard(
              entity: entity,
              onTap: () => showEntityLinkDialog(
                context,
                name: entity.name,
                link: _linkFor(entity),
              ),
              onToggleActive: (active) => _toggleActive(entity, active),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(title: context.tr('x_entities')),
    floatingActionButton: FloatingActionButton(
      onPressed: _add,
      backgroundColor: AppColors.dark,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add_rounded),
    ),
    body: _body(),
  );
}
