import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/trade_proposal.dart';
import '../../services/trade_proposal_service.dart';

final _proposalsProvider = StreamProvider<List<TradeProposal>>((_) {
  return TradeProposalService().getAll();
});

class ProposalsListScreen extends ConsumerWidget {
  const ProposalsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposals = ref.watch(_proposalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Предложения обмена')),
      body: proposals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Нет предложений'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final p = items[index];
              return ListTile(
                title: Text(p.targetTeaBagName),
                subtitle: Text(
                  '${p.fromUserName} • ${_formatDate(p.createdAt)}',
                ),
                trailing: Chip(label: Text(p.status)),
                isThreeLine: p.message != null,
                onTap: p.message == null
                    ? null
                    : () => _showMessage(context, p),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';

  void _showMessage(BuildContext context, TradeProposal p) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.fromUserName),
        content: Text(p.message ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }
}
