import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/action_model.dart';
import '../../models/component_model.dart';
import '../actions/action_dispatcher.dart' show SDUIActionDispatcher;
import '../providers.dart';

typedef ComponentBuilder = Widget Function(
    ComponentModel component, BuildContext context, WidgetRef ref);

class ComponentRegistry {
  static final Map<String, ComponentBuilder> _registry = {
    'header': _buildHeader,
    'balance_card': _buildBalanceCard,
    'shortcut_grid': _buildShortcutGrid,
    'transaction_list': _buildTransactionList,
    'contact_selector': _buildContactSelector,
    'amount_input': _buildAmountInput,
    'info_row': _buildInfoRow,
    'primary_button': _buildPrimaryButton,
    'secondary_button': _buildSecondaryButton,
    'success_header': _buildSuccessHeader,
    'error_banner': _buildErrorBanner,
    'spacer': _buildSpacer,
    'text': _buildText,
  };

  static ComponentBuilder? get(String type) => _registry[type];

  static Widget _buildHeader(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.props['title'] as String? ?? '',
              style: Theme.of(ctx)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          if (c.props['subtitle'] != null)
            Text(c.props['subtitle'] as String,
                style: Theme.of(ctx)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey)),
        ],
      ),
    );
  }

  static Widget _buildBalanceCard(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        color: Theme.of(ctx).colorScheme.primary,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.props['label'] as String? ?? '',
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                '${c.props['currency'] ?? 'R\$'} ${c.props['amount'] ?? '0,00'}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildShortcutGrid(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final items = (c.props['items'] as List<dynamic>?) ?? [];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: items.map<Widget>((item) {
          final label = item['label'] as String? ?? '';
          final actionJson = item['action'] as Map<String, dynamic>?;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: OutlinedButton(
                onPressed: actionJson != null
                    ? () {
                        final action = ActionModel.fromJson(actionJson);
                        SDUIActionDispatcher.dispatch(action, ctx, ref);
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(label),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static Widget _buildTransactionList(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final items = (c.props['items'] as List<dynamic>?) ?? [];
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final item = items[i] as Map<String, dynamic>;
        final isDebit = item['type'] == 'debit';
        return ListTile(
          title: Text(item['description'] as String? ?? ''),
          subtitle: Text(item['date'] as String? ?? ''),
          trailing: Text(
            '${isDebit ? '-' : '+'} R\$ ${item['amount']}',
            style: TextStyle(
              color: isDebit ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }

  static Widget _buildContactSelector(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final contacts = (c.props['contacts'] as List<dynamic>?) ?? [];
    final selectedId = ref.watch(transferFormProvider).selectedContactId;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: contacts.length,
      itemBuilder: (_, i) {
        final contact = contacts[i] as Map<String, dynamic>;
        final id = contact['id'] as String;
        final name = contact['name'] as String;
        final isSelected = selectedId == id;
        return ListTile(
          leading: CircleAvatar(child: Text(name[0])),
          title: Text(name),
          trailing:
              isSelected ? const Icon(Icons.check, color: Colors.green) : null,
          selected: isSelected,
          onTap: () =>
              ref.read(transferFormProvider.notifier).selectContact(id),
        );
      },
    );
  }

  static Widget _buildAmountInput(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: c.props['label'] as String? ?? 'Valor',
          hintText: c.props['placeholder'] as String? ?? '0,00',
          prefixText: 'R\$ ',
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => ref.read(transferFormProvider.notifier).setAmount(v),
      ),
    );
  }

  static Widget _buildInfoRow(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(c.props['label'] as String? ?? '',
              style: const TextStyle(color: Colors.grey)),
          Text(c.props['value'] as String? ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  static Widget _buildPrimaryButton(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final action = c.actions.isNotEmpty ? c.actions.first : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: action != null
              ? () => SDUIActionDispatcher.dispatch(action, ctx, ref)
              : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(c.props['label'] as String? ?? ''),
        ),
      ),
    );
  }

  static Widget _buildSecondaryButton(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final action = c.actions.isNotEmpty ? c.actions.first : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: action != null
              ? () => SDUIActionDispatcher.dispatch(action, ctx, ref)
              : null,
          child: Text(c.props['label'] as String? ?? ''),
        ),
      ),
    );
  }

  static Widget _buildSuccessHeader(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 72),
          const SizedBox(height: 16),
          Text(
            c.props['title'] as String? ?? '',
            style: Theme.of(ctx)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          if (c.props['subtitle'] != null) ...[
            const SizedBox(height: 8),
            Text(c.props['subtitle'] as String,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }

  static Widget _buildErrorBanner(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(c.props['message'] as String? ?? '',
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  static Widget _buildSpacer(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final height = (c.props['height'] as num?)?.toDouble() ?? 16;
    return SizedBox(height: height);
  }

  static Widget _buildText(
      ComponentModel c, BuildContext ctx, WidgetRef ref) {
    final style = c.props['style'] as String?;
    TextStyle? textStyle;
    switch (style) {
      case 'title':
        textStyle = Theme.of(ctx).textTheme.titleLarge;
      case 'caption':
        textStyle = Theme.of(ctx).textTheme.bodySmall;
      default:
        textStyle = Theme.of(ctx).textTheme.bodyMedium;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(c.props['value'] as String? ?? '', style: textStyle),
    );
  }
}
