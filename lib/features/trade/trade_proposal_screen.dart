import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../models/trade_proposal.dart';
import '../../services/trade_proposal_service.dart';
import '../collection/collection_providers.dart';

String _statusLabel(TradeProposalStatus s) {
  switch (s) {
    case TradeProposalStatus.accepted:
      return 'Принято';
    case TradeProposalStatus.declined:
      return 'Отклонено';
    case TradeProposalStatus.counterOffered:
      return 'Встречное предложение';
    case TradeProposalStatus.pending:
      return 'Ожидает ответа';
  }
}

Color _statusColor(TradeProposalStatus s) {
  switch (s) {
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

class TradeProposalScreen extends ConsumerStatefulWidget {
  const TradeProposalScreen({super.key, required this.teaBagId});

  final String teaBagId;

  @override
  ConsumerState<TradeProposalScreen> createState() =>
      _TradeProposalScreenState();
}

class _TradeProposalScreenState extends ConsumerState<TradeProposalScreen> {
  final _msgCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    final teaBag =
        await ref.read(teaBagServiceProvider).getById(widget.teaBagId);
    if (teaBag == null || !mounted) return;

    setState(() => _submitting = true);
    try {
      final proposal = TradeProposal(
        id: '',
        fromUserId: user.uid,
        fromUserName: user.displayName ?? user.email ?? user.uid,
        targetTeaBagId: widget.teaBagId,
        targetTeaBagName: teaBag.name,
        message: _msgCtrl.text.trim().isEmpty ? null : _msgCtrl.text.trim(),
        status: TradeProposalStatus.pending,
        readByAdmin: false,
        createdAt: DateTime.now(),
      );
      await TradeProposalService().submit(proposal);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Предложение отправлено')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Предложить обмен')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Пакетик: ${widget.teaBagId}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),

            // Show viewer's sent proposals for this tea bag
            if (user != null)
              StreamBuilder<List<TradeProposal>>(
                stream: ref
                    .read(tradeProposalServiceProvider)
                    .getForUser(user.uid),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Text(
                      'Ошибка: ${snap.error}',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    );
                  }
                  final myProposals = (snap.data ?? [])
                      .where((p) => p.targetTeaBagId == widget.teaBagId)
                      .toList();
                  if (myProposals.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ваши предложения',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      ...myProposals.map(
                        (p) => Card(
                          child: ListTile(
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(p.status),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _statusLabel(p.status),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: p.adminReply != null
                                ? Text('Ответ: ${p.adminReply}')
                                : null,
                          ),
                        ),
                      ),
                      const Divider(),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),

            TextField(
              controller: _msgCtrl,
              maxLength: 500,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Сообщение (необязательно)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Отправить предложение'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
