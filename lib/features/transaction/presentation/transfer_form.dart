import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/service/currency.service.dart';

class TransferForm extends StatefulWidget {
  const TransferForm({super.key, this.transaction});

  final Transaction? transaction;

  @override
  State<TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends BaseState<TransferForm, TransactionViewModel> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _fromId;
  String? _toId;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    if (tx != null) {
      _amount.text = tx.amount.toInput;
      _note.text = tx.description ?? '';
      _fromId = tx.account?.id;
      _toId = tx.toAccount?.id;
      _date = tx.createdAt;
    }
    model.initForm.execute(tx);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _canSave {
    final amount = Money.tryParse(_amount.text);
    return amount != null &&
        amount > Money.zero &&
        _fromId != null &&
        _toId != null &&
        _fromId != _toId;
  }

  Future<void> _save() async {
    if (!_canSave || model.saveTransfer.running) return;
    await model.saveTransfer.execute((
      existing: widget.transaction,
      amount: Money.parse(_amount.text),
      fromId: _fromId!,
      toId: _toId!,
      date: _date,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    ));
    if (!mounted) return;
    if (model.saveTransfer.completed) {
      context.pop();
    } else if (model.saveTransfer.error) {
      showToast('❌ Failed to save transfer');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = model.accountList;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer between accounts')),
      body: KeypadHost(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KeypadField(
              mode: KeypadMode.money,
              controller: _amount,
              autofocus: true,
              textAlign: TextAlign.center,
              formatters: [MoneyInputFormatter()],
              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: '0'.toAmount,
                hintStyle: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                ),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_amount.text.isNotEmpty)
              Text(
                getCurrencyInWords(_amount.text),
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurface.withValues(alpha: 0.5),
                ),
              ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              key: const Key('transfer-from'),
              initialValue: _fromId,
              decoration: const InputDecoration(labelText: 'From'),
              items: [
                for (final account in accounts)
                  DropdownMenuItem(
                    value: account.id,
                    child: Text(account.name ?? 'Account'),
                  ),
              ],
              onChanged: (value) => setState(() => _fromId = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const Key('transfer-to'),
              initialValue: _toId,
              decoration: const InputDecoration(labelText: 'To'),
              items: [
                for (final account in accounts)
                  DropdownMenuItem(
                    value: account.id,
                    child: Text(account.name ?? 'Account'),
                  ),
              ],
              onChanged: (value) => setState(() => _toId = value),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(
                '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _canSave ? _save : null,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

String transferLabel(Transaction tx) {
  final from = tx.account?.name ?? 'Account';
  final to = tx.toAccount?.name ?? 'Account';
  return '$from → $to';
}

Account? accountNamed(List<Account> accounts, String id) {
  for (final account in accounts) {
    if (account.id == id) return account;
  }
  return null;
}
