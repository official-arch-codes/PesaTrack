import 'package:material_ui/material_ui.dart';

import '../models/mpesa_transaction.dart';
import '../services/mpesa_parser.dart';
import '../services/transaction_store.dart';
import '../utils/format.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final TransactionStore store;

  Future<void> _import(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (text == null || text.trim().isEmpty) return;

    final parsed = MpesaParser.parseAll(text);
    final added = await store.addAll(parsed);
    if (!context.mounted) return;

    final message = parsed.isEmpty
        ? "Couldn't recognise any M-Pesa messages."
        : 'Imported $added new of ${parsed.length} transactions.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PesaTrack')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.items;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No transactions yet.\nTap + and paste your M-Pesa messages.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            itemCount: items.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _SummaryCard(store: store);
              final tx = items[index - 1];
              return Dismissible(
                key: ValueKey(tx.code),
                background: Container(color: Colors.red.shade100),
                onDismissed: (_) => store.remove(tx.code),
                child: _TransactionTile(tx: tx),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _import(context),
        icon: const Icon(Icons.add),
        label: const Text('Import'),
      ),
    );
  }
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import M-Pesa messages'),
      content: TextField(
        controller: _controller,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Paste one or more M-Pesa messages here',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Import'),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final TransactionStore store;

  @override
  Widget build(BuildContext context) {
    final categories = store.spendingByCategoryThisMonth.take(5).toList();
    final maxValue = categories.isEmpty ? 1.0 : categories.first.value;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This month', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                _Stat(
                  label: 'Spent',
                  value: store.spentThisMonth,
                  color: Colors.red.shade700,
                ),
                _Stat(
                  label: 'Received',
                  value: store.receivedThisMonth,
                  color: Colors.green.shade700,
                ),
              ],
            ),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (final entry in categories)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key),
                          Text(formatKsh(entry.value)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(value: entry.value / maxValue),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(
            formatKsh(value),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final MpesaTransaction tx;

  static IconData _icon(TxType type) {
    switch (type) {
      case TxType.sent:
        return Icons.north_east;
      case TxType.received:
        return Icons.south_west;
      case TxType.paybill:
        return Icons.receipt_long;
      case TxType.buyGoods:
        return Icons.storefront;
      case TxType.withdraw:
        return Icons.atm;
      case TxType.airtime:
        return Icons.phone_android;
      case TxType.give:
        return Icons.add;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = tx.isIncome ? Colors.green.shade700 : Colors.red.shade700;
    return ListTile(
      leading: CircleAvatar(child: Icon(_icon(tx.type))),
      title: Text(tx.counterparty),
      subtitle: Text('${tx.category} • ${formatDate(tx.date)}'),
      trailing: Text(
        '${tx.isIncome ? '+' : '-'}${formatKsh(tx.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
