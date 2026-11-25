import 'package:flutter/material.dart';

import '../../../../core/models/feedback_item.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import 'detail_meta_row.dart';

class FeedbackMetaCard extends StatelessWidget {
  const FeedbackMetaCard({super.key, required this.item});

  final FeedbackItem item;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: cardDecoration(),
    child: Column(
      children: [
        DetailMetaRow(labelKey: 'type', value: item.type),
        DetailMetaRow(labelKey: 'category', value: item.category),
        DetailMetaRow(labelKey: 'channel', value: item.channel),
        DetailMetaRow(
          labelKey: 'score',
          value: item.score == null ? '' : '${item.score}',
        ),
        DetailMetaRow(labelKey: 'date', value: item.date),
        DetailMetaRow(labelKey: 'cust_name', value: item.customerName),
        DetailMetaRow(labelKey: 'cust_phone', value: item.customerPhone),
        DetailMetaRow(labelKey: 'product', value: item.product),
        DetailMetaRow(labelKey: 'x_entity', value: item.entityName),
        DetailMetaRow(
          labelKey: 'x_rating',
          value: item.rating == null ? '' : '★' * item.rating!,
        ),
      ],
    ),
  );
}
