import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';

import '../../../product/components/ui/spacing.dart';
import '../../../product/db/schema/budget.schema.dart';
import '../budget.model.dart';

/// Created by Balaji Malathi on 4/26/2025 at 19:45.
class BudgetForm extends StatefulWidget {
  final Budget? budget; // If editing
  const BudgetForm({this.budget, super.key});

  @override
  State<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<BudgetForm> {
  String amountInWords = '';
  double _currentSliderPrimaryValue = 0.2;
  double _currentSliderSecondaryValue = 0.5;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<BudgetViewModel>(
      onModelReady: (BudgetViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
            appBar: AppBar(
              title: Text(
                widget.budget == null ? 'Create Budget' : 'Update Budget',
              ),
            ),
            body: FormBuilder(
              key: model.formKey,
              initialValue:
                  widget.budget == null
                      ? {}
                      : {
                        ...widget.budget!.toJson(),
                        'planned': widget.budget?.planned.toString() ?? 0,
                        'alert': widget.budget?.alert.toDouble() ?? 0.5,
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
                        decoration: const InputDecoration(
                          hintText: 'Budget Title',
                        ),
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
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (s) {
                              setState(() {
                                amountInWords = s ?? '';
                              });
                            },
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                            ]),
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
                                              Radio(
                                                value: a.value,
                                                groupValue: formValue,
                                                onChanged: (s) {
                                                  // model.period = s ?? 'Monthly';
                                                  FocusManager
                                                      .instance
                                                      .primaryFocus
                                                      ?.unfocus();
                                                  field.didChange(a.value);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList()
                                    .divide(Divider(height: 1)),
                              ),
                            );
                          },
                        ),
                        model.accountError.isEmpty
                            ? SizedBox.shrink()
                            : Text(
                              model.accountError,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.error,
                              ),
                            ).phv(16, 4),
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
                                  Text("${((field.value ?? 0.5) * 100).round().toString()}%", style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)).pr(16),
                                ],
                              );
                            },
                          ),
                        ),
                        Text(
                          'Receive alert when it reaches a certain limit',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurface.withOpacity(0.5),
                          ),
                        ).phv(16, 0).pt(4),
                      ],
                    ),

                    ElevatedButton(
                      onPressed: () async {
                        if (model.formKey.currentState?.saveAndValidate() ??
                            false) {
                          FocusManager.instance.primaryFocus?.unfocus();
                          var formVal = model.formKey.currentState!.value;
                          debugPrint(formVal.toString());

                          await model.submit(widget.budget, formVal);
                        } else {
                          debugPrint(
                            model.formKey.currentState?.value.toString(),
                          );
                          debugPrint('validation failed');
                        }
                      },
                      child: Text(
                        widget.budget == null
                            ? 'Create Budget'
                            : 'Update Budget',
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
