import 'package:flutter/material.dart';

import '../../product/db/db.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:45.


class AddEditBudgetScreen extends StatefulWidget {
  final Budget? budget; // If editing
  const AddEditBudgetScreen({this.budget, super.key});

  @override
  State<AddEditBudgetScreen> createState() => _AddEditBudgetScreenState();
}

class _AddEditBudgetScreenState extends State<AddEditBudgetScreen> {
  final _plannedController = TextEditingController();
  DateTimeRange? _dateRange;
  bool _isRecurring = false;

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      _plannedController.text = widget.budget!.planned.toString();
      _dateRange = DateTimeRange(start: widget.budget!.startDate, end: widget.budget!.endDate);
      _isRecurring = widget.budget!.isRecurring;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'Add Budget' : 'Edit Budget'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _plannedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Planned Budget Amount',
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(_dateRange == null
                  ? 'Select Date Range'
                  : '${_dateRange!.start.toLocal()} - ${_dateRange!.end.toLocal()}'),
              trailing: const Icon(Icons.date_range),
              onTap: () async {
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (range != null) {
                  setState(() => _dateRange = range);
                }
              },
            ),
            SwitchListTile(
              title: const Text('Recurring Monthly'),
              value: _isRecurring,
              onChanged: (val) {
                setState(() => _isRecurring = val);
              },
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _saveBudget,
              child: Text(widget.budget == null ? 'Create Budget' : 'Update Budget'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveBudget() {

  }
}
