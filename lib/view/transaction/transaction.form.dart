import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';

import '../../product/db/db.dart';

/// Created by Balaji Malathi on 4/24/2025 at 21:11.
class TransactionForm extends StatefulWidget {
  final Transaction? transaction;

  const TransactionForm({super.key, this.transaction});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  @override
  Widget build(BuildContext context) {
    return BaseView<TransactionViewModel>(
      onModelReady: (TransactionViewModel model) {
        model.setContext(context);
        model.init();
        model.formInit();
      },
      builder:
          (context, model, child) => Scaffold(
            backgroundColor:
                (model.selectedCategories.isEmpty || (model.step == 0))
                    ? null
                    : Color(model.selectedCategories[model.currentStep].color),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(
                widget.transaction == null
                    ? 'Add Transaction'
                    : 'Edit Transaction',
              ),
              actions: [
                (model.step == 1)
                    ? SizedBox(
                      width: 56,
                      child: TextButton(
                        onPressed: () {
                          if (model.currentStep == 0) {
                            model.step = 0;
                          } else {
                            model.currentStep -= 1;
                          }
                        },
                        child: Text('Back'),
                      ),
                    )
                    : SizedBox.shrink(),
              ],
            ),
            body:
                model.step == 0
                    ? _buildCategorySelection(model)
                    : _buildTransactionForm(model),
          ),
    );
  }

  String amountInWords = '';
  final ExpansionTileController controller = ExpansionTileController();

  Widget _buildTransactionForm(TransactionViewModel model) {
    CategoryData category = model.selectedCategories[model.currentStep];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "${category.icon} ${category.name}",
              style: Theme.of(context).textTheme.titleLarge,
            ).pa(16),
          ],
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SingleChildScrollView(
              child: FormBuilder(
                key: model.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormBuilderField<DateTime?>(
                          name: 'createdAt',
                          builder: (FormFieldState field) {
                            // Get the current form value if it exists
                            final formValue = field.value;

                            // Set focusedDate based on form value or fallback to a default
                            final initialDate = formValue ?? DateTime.now(); // Or your static value

                            return EasyDateTimeLinePicker(
                              headerOptions: HeaderOptions(
                                headerType: HeaderType.none,
                              ),
                              firstDate: DateTime(2024, 3, 18),
                              lastDate: DateTime.now(),
                              focusedDate: initialDate,
                              onDateChange: (selectedDate) {
                                field.didChange(selectedDate);
                              },
                            );
                          },
                        ).pt(16),
                        FieldBuilder(
                          label: "Amount",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FormBuilderTextField(
                                name: 'amount',
                                autofocus: true,
                                decoration: const InputDecoration(
                                  hintText: 'Amount',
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
                                  LengthLimitingTextInputFormatter(6),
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
                              amountInWords.isNotEmpty
                                  ? Text(
                                    getCurrencyInWords(amountInWords),
                                  ).pt(8)
                                  : SizedBox.shrink(),
                            ],
                          ),
                        ).phv(16, 0),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Account').pb(4).phv(16, 0),
                            Container(
                              decoration: BoxDecoration(
                                color: context.colors.onPrimaryFixed,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children:
                                    model.accountList
                                        .map(
                                          (a) => InkWell(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            onTap: () {
                                              model.accountId = a.id;
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color:
                                                    context
                                                        .colors
                                                        .onPrimaryFixed,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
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
                                                    ].divide(
                                                      Spacing.horizontal(8),
                                                    ),
                                                  ).pl(16),
                                                  Radio(
                                                    value: a.id,
                                                    groupValue: model.accountId,
                                                    onChanged: (s) {
                                                      model.accountId = s ?? 0;
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                              ),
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
                      ].divide(Spacing.vertical(16)),
                    ),

                    ExpansionTile(
                      controller: controller,
                      collapsedBackgroundColor: context.colors.onPrimaryFixed,
                      backgroundColor: context.colors.onPrimaryFixed,
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: const Text('More'),
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FieldBuilder(
                              label: "Payment Mode",
                              child: FormBuilderDropdown(
                                name: 'paymentMode',
                                decoration: const InputDecoration(
                                  hintText: 'Payment Mode',
                                ),
                                hint: Row(
                                  children: [
                                    Text("👀"),
                                    Text("Select Payment Mode"),
                                  ].divide(Spacing.horizontal(8)),
                                ),
                                items:
                                    [
                                          {'emoji': '💰', 'name': 'Cash'},
                                          {'emoji': '📱', 'name': 'UPI'},
                                          {'emoji': '💳', 'name': 'Card'},
                                          {
                                            'emoji': '🏦',
                                            'name': 'Bank Transfer',
                                          },
                                        ]
                                        .map(
                                          (pm) => DropdownMenuItem(
                                            value: pm['name'],
                                            child: Row(
                                              children: [
                                                Text(pm['emoji'] ?? ''),
                                                Text(pm['name'] ?? ''),
                                              ].divide(Spacing.horizontal(8)),
                                            ),
                                          ),
                                        )
                                        .toList(),
                              ),
                            ),
                            FieldBuilder(
                              label: 'Merchant',
                              child: FormBuilderTextField(
                                name: 'merchant',
                                decoration: const InputDecoration(
                                  hintText: 'Merchant',
                                ),
                              ),
                            ),
                            FieldBuilder(
                              label: 'Description',
                              child: FormBuilderTextField(
                                name: 'description',
                                decoration: const InputDecoration(
                                  hintText: 'Description',
                                ),
                              ),
                            ).pb(24),
                          ].divide(Spacing.vertical(16)),
                        ).phv(16, 0),
                      ],
                    ),
                    Row(
                      children: [
                        model.currentStep == model.selectedCategories.length - 1
                            ? SizedBox.shrink()
                            : Expanded(
                              child: TextButton(
                                onPressed: () {
                                  if (model.currentStep <
                                      model.selectedCategories.length - 1) {
                                    model.currentStep++;
                                    model.formKey.currentState?.reset();
                                  } else {
                                    // showConfetti();
                                  }
                                },
                                child: const Text("Skip"),
                              ).pr(16),
                            ),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                (model.formKey.currentState
                                            ?.saveAndValidate() ??
                                        false)
                                    ? () {
                                      model.accountError = '';

                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      var formVal =
                                          model.formKey.currentState!.value;

                                      // debugPrint("formVal.toString()$formVal");

                                      var form = {
                                        ...formVal,
                                        "account":
                                            model.accountId == 0
                                                ? null
                                                : model.accountId,
                                      };

                                      // debugPrint(form.toString());

                                      if (form['account'] == null) {
                                        model.accountError =
                                            'Please select the account';
                                        return;
                                      }

                                      model.transactions.removeWhere(
                                        (transaction) =>
                                            transaction['category'] ==
                                            model
                                                .selectedCategories[model
                                                    .currentStep]
                                                .id,
                                      );

                                      model.transactions.add({
                                        ...form,
                                        'category':
                                            model
                                                .selectedCategories[model
                                                    .currentStep]
                                                .id,
                                      });



                                      print(model.transactions);

                                      if (model.currentStep <
                                          model.selectedCategories.length - 1) {
                                        model.currentStep++;
                                        model.formKey.currentState?.reset();

                                        CategoryData category =
                                            model.selectedCategories[model
                                                .currentStep];

                                        var transaction = model.transactions
                                            .firstWhere(
                                              (t) =>
                                                  t["category"] == category.id,
                                            );

                                        model.formKey.currentState?.patchValue({
                                          "amount": transaction["amount"],
                                          "account": transaction["account"],
                                          "createdAt": transaction["createdAt"],

                                          "category": transaction["category"],
                                          "merchant": transaction["merchant"],
                                          "paymentMode":
                                              transaction["paymentMode"],
                                        });
                                      } else {
                                        // _showConfetti();
                                        model.saveTransaction();
                                      }
                                    }
                                    : null,
                            child: Text(
                              model.currentStep ==
                                      model.selectedCategories.length - 1
                                  ? "Finish"
                                  : "Next",
                            ),
                          ),
                        ),
                      ],
                    ).phv(16, 8),
                  ].divide(Spacing.vertical(16)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelection(TransactionViewModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select Categories You Spent Today",
          style: Theme.of(context).textTheme.titleLarge,
        ).phv(16, 16),
        Expanded(
          child: GridView.builder(
            itemCount: model.categoryList.length,
            padding: EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (BuildContext context, int index) {
              CategoryData c = model.categoryList[index];
              final selected = model.selectedCategories.contains(c);
              return InkWell(
                onTap: () {
                  model.selectCategory(c);
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(c.color).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        selected
                            ? Border.all(color: Color(c.color), width: 2)
                            : null,
                  ),
                  duration: 200.ms,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(c.icon, style: context.textTheme.titleLarge),
                      Text(
                        c.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed:
              model.selectedCategories.isNotEmpty
                  ? () {
                    model.setDefaultTransactions();
                    model.step = 1;
                  }
                  : null,
          child: const Text("Next"),
        ).pa(16),
      ],
    );
  }
}

/*

        // Wrap(
        //   spacing: 10,
        //   children:
        //       model.categoryList.map((c) {
        //         final selected = model.selectedCategories.contains(c);
        //         return InkWell(
        //           onTap: () {
        //             model.selectCategory(c);
        //           },
        //           borderRadius: BorderRadius.circular(12),
        //           child: AnimatedContainer(
        //             padding: const EdgeInsets.all(8),
        //             decoration: BoxDecoration(
        //               color:
        //                   selected
        //                       ? Color(c.color)
        //                       : Color(c.color).withOpacity(0.2),
        //               borderRadius: BorderRadius.circular(12),
        //             ),
        //             duration: 200.ms,
        //             child: Column(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //               children: [
        //                 Text(c.icon, style: context.textTheme.titleLarge),
        //                 Text(
        //                   c.name,
        //                   maxLines: 2,
        //                   overflow: TextOverflow.ellipsis,
        //                   style: context.textTheme.titleMedium?.copyWith(
        //                     color: Theme.of(context).colorScheme.onSurface,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ),
        //         );
        //
        //         //   ChoiceChip(
        //         //   label: Text(c.name),
        //         //   selected: selected,
        //         //   onSelected: (_) => model.selectCategory(c),
        //         // );
        //       }).toList(),
        // ),






 FormBuilder(
              key: model.formKey,
              initialValue:
                  widget.transaction == null
                      ? {}
                      : {
                        'amount': widget.transaction?.amount,
                        'description': widget.transaction?.description,
                        'account': widget.transaction?.account,
                        'category_id': widget.transaction?.categoryId,
                        'payment_mode': widget.transaction?.paymentMode,
                        'bank': widget.transaction?.bank,
                        'merchant': widget.transaction?.merchant,
                        'source': widget.transaction?.source,
                        'transaction_mode':
                            widget.transaction?.transactionMode,
                        'transaction_type':
                            widget.transaction?.transactionType,
                        'is_ai_categorized':
                            widget.transaction?.isAiCategorized ?? false,
                      },
              child: ColumnSpacing(
                padding: EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FieldBuilder(
                    label: "Amount",
                    child: FormBuilderTextField(
                      name: 'amount',
                      decoration: InputDecoration(hintText: 'Amount'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  FieldBuilder(
                    label: "Account",
                    child: FormBuilderTextField(
                      name: 'account',
                      decoration: InputDecoration(hintText: 'Account'),
                    ),
                  ),
                  FieldBuilder(
                    label: "Category",
                    child: FormBuilderDropdown(
                      name: 'category_id',
                      decoration: InputDecoration(hintText: 'Category'),
                      items:
                          ['Food', 'Travel', 'Shopping']
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                    ),
                  ),

                  FieldBuilder(
                    label: "Description",
                    child: FormBuilderTextField(
                      name: 'description',
                      decoration: InputDecoration(hintText: 'Description'),
                    ),
                  ),

                  FieldBuilder(
                    label: "Payment Mode",
                    child: FormBuilderDropdown(
                      name: 'payment_mode',
                      decoration: InputDecoration(hintText: 'Payment Mode'),
                      items:
                          ['UPI', 'Cash', 'Card']
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m),
                                ),
                              )
                              .toList(),
                    ),
                  ),


                  FieldBuilder(
                    label: "Merchant",
                    child: FormBuilderTextField(
                      name: 'merchant',
                      decoration: InputDecoration(hintText: 'Merchant'),
                    ),
                  ),

                  FieldBuilder(
                    label: "Transaction Mode",
                    child: FormBuilderDropdown(
                      name: 'transaction_mode',
                      decoration: InputDecoration(
                        hintText: 'Transaction Mode',
                      ),
                      items:
                          ['upi', 'neft', 'rtgs']
                              .map(
                                (mode) => DropdownMenuItem(
                                  value: mode,
                                  child: Text(mode),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                  FieldBuilder(
                    label: "Transaction Type",
                    child: FormBuilderDropdown(
                      name: 'transaction_type',
                      decoration: InputDecoration(
                        hintText: 'Transaction Type',
                      ),
                      items:
                          ['credit', 'debit']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (model.formKey.currentState?.saveAndValidate() ??
                          false) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        var formVal = model.formKey.currentState!.value;
                        debugPrint(formVal.toString());
                      } else {
                        debugPrint(
                          model.formKey.currentState?.value.toString(),
                        );
                        debugPrint('validation failed');
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            )
*
* */
