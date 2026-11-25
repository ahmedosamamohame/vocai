import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/l10n/localization_context.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/dialogs/confirm_dialog.dart';
import '../../../../core/widgets/layout/screen_title.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../entities/presentation/screens/entities_screen.dart';
import '../../../feedback/presentation/screens/customer_form_screen.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../team/presentation/screens/team_screen.dart';
import '../../data/tenant_repository.dart';
import '../actions/import_feedback.dart';
import '../actions/send_digest.dart';
import '../widgets/business_card.dart';
import '../widgets/connection_card.dart';
import '../widgets/integration_card.dart';
import '../widgets/menu_tile.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _url = TextEditingController();
  final _name = TextEditingController();
  final _industry = TextEditingController();
  final _categories = TextEditingController();
  final _telegram = TextEditingController();
  String _publicKey = '';
  String _apiKey = '';
  bool _apiKeyRevealed = false;
  bool? _connected;
  bool _busy = false;

  TenantRepository get _repo => context.read<TenantRepository>();

  String get _formLink =>
      _publicKey.isEmpty ? '' : '${_url.text.trim()}/f/$_publicKey';

  @override
  void initState() {
    super.initState();
    _url.text = context.read<SettingsCubit>().state.baseUrl;
    _loadTenant();
  }

  @override
  void dispose() {
    for (final controller in [_url, _name, _industry, _categories, _telegram]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _fill(dynamic tenant) {
    if (tenant is! Map) return;
    _name.text = '${tenant['name'] ?? ''}';
    _industry.text = '${tenant['industry'] ?? ''}';
    final categories = tenant['categories'];
    _categories.text = categories is List
        ? categories.join(', ')
        : '${categories ?? ''}';
    _telegram.text = '${tenant['telegram_chat_id'] ?? ''}';
    _publicKey = '${tenant['public_key'] ?? ''}';
    _apiKey = '${tenant['api_key'] ?? ''}';
  }

  Future<void> _loadTenant() async {
    try {
      final tenant = await _repo.fetch();
      if (mounted) setState(() => _fill(tenant));
    } catch (_) {}
  }

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _save() => _guard(() async {
    final tenant = await _repo.update(
      name: _name.text.trim(),
      industry: _industry.text.trim(),
      categories: _categories.text.trim(),
      telegramChatId: _telegram.text.trim(),
    );
    _fill(tenant);
    if (mounted) showToast(context, context.tr('saved'));
  });

  Future<void> _suggestCategories() => _guard(() async {
    final response = await _repo.suggestCategories(
      industry: _industry.text.trim(),
      language: context.isAr ? 'ar' : 'en',
    );
    final categories = response is Map ? response['categories'] : null;
    if (categories is List) _categories.text = categories.join(', ');
  });

  Future<void> _rotatePublicKey() => _guard(() async {
    _fill(await _repo.rotatePublicKey());
  });

  Future<void> _rotateApiKey() async {
    final confirmed = await showConfirmDialog(
      context,
      message: context.tr('rotate_api_confirm'),
      confirmLabelKey: 'continue',
    );
    if (!confirmed || !mounted) return;
    await _guard(() async {
      _fill(await _repo.rotateApiKey());
    });
  }

  Future<void> _checkConnection() async {
    final url = _url.text.trim();
    context.read<SettingsCubit>().setBaseUrl(url);
    _repo.setBaseUrl(url);
    setState(() => _busy = true);
    try {
      await _repo.checkHealth();
      _connected = true;
      _loadTenant();
    } catch (_) {
      _connected = false;
    }
    if (mounted) setState(() => _busy = false);
  }

  void _push(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
      children: [
        ScreenTitle(context.tr('connect')),
        const SizedBox(height: 16),
        BusinessCard(
          name: _name,
          industry: _industry,
          categories: _categories,
          telegram: _telegram,
          busy: _busy,
          onSuggest: _suggestCategories,
          onSave: _save,
        ),
        IntegrationCard(
          publicKey: _publicKey,
          apiKey: _apiKey,
          formLink: _formLink,
          apiKeyRevealed: _apiKeyRevealed,
          busy: _busy,
          onToggleApiKey: () =>
              setState(() => _apiKeyRevealed = !_apiKeyRevealed),
          onRotatePublicKey: _rotatePublicKey,
          onRotateApiKey: _rotateApiKey,
        ),
        if (kDebugMode || ApiConfig.envUrl.isEmpty)
          ConnectionCard(
            url: _url,
            connected: _connected,
            busy: _busy,
            onCheck: _checkConnection,
          ),
        MenuTile(
          icon: Icons.store_mall_directory_rounded,
          label: context.tr('x_entities'),
          onTap: () => _push(const EntitiesScreen()),
        ),
        MenuTile(
          icon: Icons.groups_rounded,
          label: context.tr('x_team'),
          onTap: () => _push(const TeamScreen()),
        ),
        MenuTile(
          icon: Icons.summarize_rounded,
          label: context.tr('x_digest'),
          onTap: () => sendDigest(context),
        ),
        MenuTile(
          icon: Icons.upload_file_rounded,
          label: context.tr('x_import_csv'),
          onTap: () => importFeedback(context),
        ),
        MenuTile(
          icon: Icons.add_comment_rounded,
          label: context.tr('add_customer'),
          onTap: () => _push(const CustomerFormScreen()),
        ),
        MenuTile(
          icon: Icons.translate_rounded,
          label: context.tr('language'),
          onTap: () => context.read<SettingsCubit>().toggleLang(),
        ),
        MenuTile(
          icon: Icons.logout_rounded,
          label: context.tr('logout'),
          onTap: () => context.read<AuthCubit>().logout(),
        ),
      ],
    ),
  );
}
