import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/dialogs/confirm_dialog.dart';
import '../../../../core/widgets/layout/empty_message.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../../../entities/data/entities_repository.dart';
import '../../data/team_repository.dart';
import '../../models/team_member.dart';
import '../dialogs/add_manager_dialog.dart';
import '../dialogs/edit_access_dialog.dart';
import '../widgets/team_member_card.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  List<TeamMember> _members = [];
  List<EntityItem> _entities = [];
  bool _loading = true;
  ApiException? _error;

  TeamRepository get _teamRepo => context.read<TeamRepository>();
  EntitiesRepository get _entitiesRepo => context.read<EntitiesRepository>();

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
      final members = await _teamRepo.list();
      final entityItems = await _entitiesRepo.list();
      if (mounted) {
        setState(() {
          _members = members;
          _entities = entityItems;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _perform(Future<void> Function() action) async {
    try {
      await action();
      await _load();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
  }

  Future<void> _add() async {
    final draft = await showAddManagerDialog(context, entities: _entities);
    if (draft == null) return;
    await _perform(
      () => _teamRepo.add(
        email: draft.email,
        password: draft.password,
        entityIds: draft.entityIds,
      ),
    );
  }

  Future<void> _editAccess(TeamMember member) async {
    final entityIds = await showEditAccessDialog(
      context,
      member: member,
      entities: _entities,
    );
    if (entityIds == null) return;
    await _perform(() => _teamRepo.setAccess(member.id, entityIds));
  }

  Future<void> _remove(TeamMember member) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('x_remove_manager'),
      message: member.email,
      confirmLabelKey: 'x_remove',
    );
    if (!confirmed) return;
    await _perform(() => _teamRepo.remove(member.id));
  }

  String _accessLabel(TeamMember member) {
    final names = [
      for (final e in _entities)
        if (member.entityIds.contains(e.id)) e.name,
    ];
    return names.isEmpty ? context.tr('x_no_access') : names.join('، ');
  }

  Widget _body() {
    if (_loading && _members.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _members.isEmpty) {
      return ErrorBox(error: _error, onRetry: _load);
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Text(
            context.tr('x_team_hint'),
            style: const TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 14),
          if (_members.isEmpty) EmptyMessage(context.tr('x_no_team')),
          for (final member in _members)
            TeamMemberCard(
              member: member,
              accessLabel: _accessLabel(member),
              onTap: () => _editAccess(member),
              onDelete: () => _remove(member),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(title: context.tr('x_team')),
    floatingActionButton: FloatingActionButton(
      onPressed: _add,
      backgroundColor: AppColors.dark,
      foregroundColor: Colors.white,
      child: const Icon(Icons.person_add_alt_1_rounded),
    ),
    body: _body(),
  );
}
