import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';

import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:45.
class BudgetForm extends StatefulWidget {
  final Budget? budget; // If editing
  const BudgetForm({this.budget, super.key});

  @override
  State<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends BaseState<BudgetForm, BudgetViewModel> {
  final formKey = GlobalKey<FormBuilderState>();
  String amountInWords = '';

  Future<void> _save(Map<String, dynamic> form) async {
    final isUpdate = widget.budget != null;
    await model.save.execute((existing: widget.budget, form: form));
    if (!mounted) return;
    if (model.save.completed) {
      showToast(isUpdate ? "✅ Budget Updated" : "✅ New Budget Added");
      context.pop();
    } else if (model.save.error) {
      showToast("❌ Failed to save budget");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'Create Budget' : 'Update Budget'),
      ),
      body: KeypadHost(
        child: FormBuilder(
          key: formKey,
          initialValue:
              widget.budget == null
                  ? {}
                  : {
                    'title': widget.budget!.title,
                    'period': widget.budget!.period,
                    'planned': widget.budget!.planned.toInput,
                    'alert': widget.budget!.alert / 100,
                  },
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldBuilder(
                  label: 'Budget Title',
                  child: FormBuilderTextField(
                    name: 'title',
                    autofocus: true,
                    decoration: const InputDecoration(hintText: 'Budget Title'),
                    inputFormatters: [LengthLimitingTextInputFormatter(30)],
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                ).phv(16, 0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldBuilder(
                      label: 'Budget Amount',
                      child: KeypadTarget(
                        mode: KeypadMode.money,
                        formatters: [MoneyInputFormatter()],
                        child: FormBuilderTextField(
                          name: 'planned',
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Budget Amount',
                            prefixIcon: Icon(Icons.currency_rupee),
                            prefixIconConstraints: BoxConstraints(
                              minHeight: 48,
                              minWidth: 36,
                              maxHeight: 48,
                              maxWidth: 36,
                            ),
                          ),
                          inputFormatters: [MoneyInputFormatter()],
                          onChanged: (s) {
                            setState(() {
                              amountInWords = s ?? '';
                            });
                          },
                          keyboardType: TextInputType.none,
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(),
                          ]),
                        ),
                      ),
                    ),
                    amountInWords.isNotEmpty
                        ? Text(getCurrencyInWords(amountInWords)).pt(8)
                        : SizedBox.shrink(),
                  ],
                ).phv(16, 0),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Period').pb(4).phv(16, 0),
                    FormBuilderField<String?>(
                      name: 'period',
                      builder: (FormFieldState field) {
                        // Get the current form value if it exists
                        String formValue = field.value ?? 'monthly';

                        return Container(
                          decoration: BoxDecoration(
                            color: context.colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: RadioGroup<String>(
                            groupValue: formValue,
                            onChanged: (s) {
                              FocusManager.instance.primaryFocus?.unfocus();
                              if (s != null) field.didChange(s);
                            },
                            child: Column(
                              children: periodList
                                  .map(
                                    (a) => InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        // model.period = a.value;
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                        field.didChange(a.value);
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color:
                                              context.colors.secondaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  a.icon,
                                                  style:
                                                      context
                                                          .textTheme
                                                          .titleLarge,
                                                ),
                                                Text(
                                                  a.name,
                                                  style:
                                                      context
                                                          .textTheme
                                                          .bodyLarge,
                                                ),
                                              ].divide(Spacing.horizontal(8)),
                                            ).pl(16),
                                            Radio(value: a.value),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList()
                                  .divide(Divider(height: 1)),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Alert').pb(4).phv(16, 0),
                    Container(
                      decoration: BoxDecoration(
                        color: context.colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: FormBuilderField<double>(
                        name: 'alert',
                        builder: (FormFieldState field) {
                          return Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: field.value ?? 0.5,
                                  onChanged: (double value) {
                                    field.didChange(value);
                                  },
                                ),
                              ),
                              Text(
                                "${((field.value ?? 0.5) * 100).round().toString()}%",
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ).pr(16),
                            ],
                          );
                        },
                      ),
                    ),
                    Text(
                      'Receive alert when it reaches a certain limit',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurface.withValues(alpha: 0.5),
                      ),
                    ).phv(16, 0).pt(4),
                  ],
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState?.saveAndValidate() ?? false) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      var formVal = formKey.currentState!.value;
                      AppLog.debug('budget', formVal);

                      await _save(formVal);
                    } else {
                      AppLog.debug('budget', formKey.currentState?.value);
                      AppLog.warn('budget', 'validation failed');
                    }
                  },
                  child: Text(
                    widget.budget == null ? 'Create Budget' : 'Update Budget',
                  ),
                ).phv(16, 0).pb(16),
              ].divide(Spacing.vertical(16)),
            ),
          ),
        ),
      ),
    );
  }
}
