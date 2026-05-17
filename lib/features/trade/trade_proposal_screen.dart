import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../models/trade_proposal.dart';
import '../../services/trade_proposal_service.dart';
import '../collection/collection_providers.dart';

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

    final teaBag = await ref.read(teaBagServiceProvider).getById(widget.teaBagId);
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
        status: 'pending',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Предложить обмен')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Пакетик: ${widget.teaBagId}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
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
