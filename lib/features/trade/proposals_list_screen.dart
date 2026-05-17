import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/trade_proposal.dart';
import '../../services/trade_proposal_service.dart';

final _proposalsProvider = StreamProvider<List<TradeProposal>>(
  (_) => TradeProposalService().getAll(),
);

Color _statusColor(TradeProposalStatus status) {
  switch (status) {
    case TradeProposalStatus.accepted:
      return Colors.green;
    case TradeProposalStatus.declined:
      return Colors.red;
    case TradeProposalStatus.counterOffered:
      return Colors.blue;
    case TradeProposalStatus.pending:
      return Colors.amber;
  }
}

String _statusLabel(TradeProposalStatus status) {
  switch (status) {
    case TradeProposalStatus.accepted:
      return 'Принято';
    case TradeProposalStatus.declined:
      return 'Отклонено';
    case TradeProposalStatus.counterOffered:
      return 'Встречное';
    case TradeProposalStatus.pending:
      return 'Ожидает';
  }
}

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
              if (!p.readByAdmin) {
                ref
                    .read(tradeProposalServiceProvider)
                    .markRead(p.id)
                    .ignore();
              }
              return ListTile(
                title: Text(p.targetTeaBagName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.fromUserName} • ${_formatDate(p.createdAt)}'),
                    if (p.message != null) Text(p.message!),
                    if (p.adminReply != null)
                      Text(
                        'Ответ: ${p.adminReply}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(p.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _statusLabel(p.status),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showUpdateDialog(context, ref, p),
                      tooltip: 'Обновить статус',
                    ),
                  ],
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';

  void _showUpdateDialog(
    BuildContext context,
    WidgetRef ref,
    TradeProposal proposal,
  ) {
    TradeProposalStatus selectedStatus = proposal.status;
    final replyCtrl = TextEditingController(text: proposal.adminReply);

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Обновить: ${proposal.targetTeaBagName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<TradeProposalStatus>(
                isExpanded: true,
                value: selectedStatus,
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedStatus = v);
                },
                items: TradeProposalStatus.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(_statusLabel(s)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: replyCtrl,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ответ администратора',
                  border: OutlineInputBorder(),
                  hintText: 'Введите ответ…',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () async {
                await ref.read(tradeProposalServiceProvider).updateStatus(
                      proposal.id,
                      selectedStatus,
                      adminReply: replyCtrl.text.trim().isEmpty
                          ? null
                          : replyCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Статус предложения обновлён'),
                    ),
                  );
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
