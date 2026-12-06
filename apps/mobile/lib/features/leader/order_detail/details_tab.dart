import 'package:flutter/material.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/order_summary_card.dart';
import 'package:kuralvi_mobile/features/leader/order_detail/progress_math.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

/// Details tab: read-only commercial facts, origin of the order and the
/// completion footer. Editing happens from the header overflow menu.
class DetailsTab extends StatelessWidget {
  const DetailsTab({
    required this.order,
    required this.percentDone,
    required this.busy,
    required this.onComplete,
    super.key,
  });

  final Order order;
  final int percentDone;
  final bool busy;
  final VoidCallback onComplete;

  Widget _row(String label, String value, String key) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KuralviSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: KuralviTypography.caption),
          ),
          Expanded(
            child: Text(
              value,
              key: Key(key),
              textAlign: TextAlign.end,
              style: KuralviTypography.body,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = order.unit.endsWith('s')
        ? order.unit.substring(0, order.unit.length - 1)
        : order.unit;
    final margin = order.buyerRevenue - order.totalMemberPayout;
    final via = switch (order.createdVia) {
      OrderSource.voice => ' · by voice',
      OrderSource.manual => ' · typed',
      null => '',
    };
    final transcript = order.transcript?.trim() ?? '';
    final notes = order.notes?.trim() ?? '';
    final isCompleted = order.status == KuralviOrderStatus.completed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          key: const Key('od_details_card'),
          child: Column(
            children: [
              _row(
                'Buyer',
                order.buyerName.isEmpty ? '—' : order.buyerName,
                'od_buyer',
              ),
              _row(
                'Buyer price',
                '${formatRupees(order.buyerPricePerUnit)}/$unit → order value '
                    '${formatRupees(order.buyerRevenue)}',
                'od_buyer_price',
              ),
              _row(
                'Member rate',
                '${formatRupees(order.ratePerUnit)}/$unit → payout '
                    '${formatRupees(order.totalMemberPayout)}',
                'od_member_rate',
              ),
              _row('Group margin', formatRupees(margin), 'od_margin'),
              const Divider(height: 1, color: KuralviColors.border),
              _row(
                'Created',
                '${formatShortDate(order.createdAt)}$via',
                'od_created',
              ),
              _row('Deadline', formatShortDate(order.deadline), 'od_deadline'),
              _row('Notes', notes.isEmpty ? '—' : notes, 'od_notes'),
            ],
          ),
        ),
        const SizedBox(height: KuralviSpacing.s12),
        const Text('Original request', style: KuralviTypography.subtitle),
        const SizedBox(height: KuralviSpacing.s8),
        // Note (audio): add a play button once orders keep their recording.
        TranscriptBubble(
          text: transcript,
          placeholder: 'No recording saved for this order.',
        ),
        const SizedBox(height: KuralviSpacing.s16),
        PrimaryButton(
          key: const Key('od_complete_btn'),
          icon: Icons.verified_rounded,
          label: isCompleted ? 'Order completed' : 'Mark order completed',
          isLoading: busy,
          onPressed: busy || isCompleted || percentDone < 100
              ? null
              : onComplete,
        ),
      ],
    );
  }
}

/// Values entered in the edit sheet.
final class EditedOrderDetails {
  const EditedOrderDetails({
    required this.buyerName,
    required this.buyerPricePerUnit,
    required this.ratePerUnit,
    required this.notes,
  });

  final String buyerName;
  final int? buyerPricePerUnit;
  final int? ratePerUnit;
  final String notes;
}

/// Opens the edit sheet for [order] and returns the edited values, or `null`
/// when dismissed.
Future<EditedOrderDetails?> showEditOrderSheet(
  BuildContext context,
  Order order,
) {
  return showModalBottomSheet<EditedOrderDetails>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: KuralviColors.surface,
    builder: (_) => _EditOrderSheet(order: order),
  );
}

class _EditOrderSheet extends StatefulWidget {
  const _EditOrderSheet({required this.order});

  final Order order;

  @override
  State<_EditOrderSheet> createState() => _EditOrderSheetState();
}

class _EditOrderSheetState extends State<_EditOrderSheet> {
  late final TextEditingController _buyer = TextEditingController(
    text: widget.order.buyerName,
  );
  late final TextEditingController _buyerPrice = TextEditingController(
    text: '${widget.order.buyerPricePerUnit}',
  );
  late final TextEditingController _rate = TextEditingController(
    text: '${widget.order.ratePerUnit}',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.order.notes ?? '',
  );

  @override
  void dispose() {
    _buyer.dispose();
    _buyerPrice.dispose();
    _rate.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      EditedOrderDetails(
        buyerName: _buyer.text.trim(),
        buyerPricePerUnit: int.tryParse(_buyerPrice.text.trim()),
        ratePerUnit: int.tryParse(_rate.text.trim()),
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        KuralviSpacing.screenPadding,
        KuralviSpacing.s16,
        KuralviSpacing.screenPadding,
        MediaQuery.viewInsetsOf(context).bottom + KuralviSpacing.s24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Edit order', style: KuralviTypography.title),
            const SizedBox(height: KuralviSpacing.s16),
            TextField(
              key: const Key('od_edit_buyer'),
              controller: _buyer,
              decoration: const InputDecoration(labelText: 'Buyer'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('od_edit_buyer_price'),
              controller: _buyerPrice,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Buyer price (₹)'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('od_edit_rate'),
              controller: _rate,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Member rate (₹)'),
            ),
            const SizedBox(height: KuralviSpacing.s12),
            TextField(
              key: const Key('od_edit_notes'),
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: KuralviSpacing.s16),
            PrimaryButton(
              key: const Key('od_edit_save'),
              label: 'Save changes',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
