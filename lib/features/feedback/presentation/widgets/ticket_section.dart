import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/ticket_event.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../../../../core/widgets/layout/inline_loader.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../data/ticket_repository.dart';
import 'ticket_event_tile.dart';
import 'ticket_track_card.dart';

class TicketSection extends StatefulWidget {
  const TicketSection({super.key, required this.id, required this.trackCode});

  final String id, trackCode;

  @override
  State<TicketSection> createState() => _TicketSectionState();
}

class _TicketSectionState extends State<TicketSection> {
  final _note = TextEditingController();
  List<TicketEvent> _events = [];
  bool _loading = true;
  bool _sending = false;
  bool _public = false;

  TicketRepository get _repo => context.read<TicketRepository>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final events = await _repo.events(widget.id);
      if (mounted) setState(() => _events = events);
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _addNote() async {
    final text = _note.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await _repo.addNote(widget.id, text, isPublic: _public);
      _note.clear();
      await _load();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
    if (mounted) setState(() => _sending = false);
  }

  String get _trackingLink {
    if (widget.trackCode.isEmpty) return '';
    final base = context.read<SettingsCubit>().state.normalizedBaseUrl;
    return '$base/t/${widget.trackCode}';
  }

  Widget _eventsCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: cardDecoration(),
    child: _loading
        ? const InlineLoader(padding: 12)
        : _events.isEmpty
        ? Text(
            context.tr('x_no_events'),
            style: const TextStyle(color: AppColors.muted),
          )
        : Column(
            children: [
              for (final event in _events.reversed)
                TicketEventTile(event: event),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) {
    final link = _trackingLink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.tr('x_ticket_log')),
        if (link.isNotEmpty)
          TicketTrackCard(trackCode: widget.trackCode, link: link),
        _eventsCard(),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          minLines: 1,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(hintText: context.tr('x_note_hint')),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _public,
          onChanged: (v) => setState(() => _public = v),
          title: Text(context.tr('x_public_note')),
          subtitle: Text(
            context.tr('x_public_note_sub'),
            style: const TextStyle(fontSize: 12),
          ),
        ),
        PrimaryButton(
          label: context.tr('x_add_note'),
          loading: _sending,
          onTap: _addNote,
        ),
      ],
    );
  }
}
