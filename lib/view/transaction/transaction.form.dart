import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/view/account/view/account.form.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../product/components/ui/callout.dart';
import '../../product/db/schema/transaction.schema.dart' show Transaction;

/// Created by Balaji Malathi on 4/24/2025 at 21:11.
class TransactionForm extends StatefulWidget {
  final Transaction? transaction;

  const TransactionForm({super.key, this.transaction});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  Color dynamicColor(Color color, AppThemes theme, [double amount = 0.2]) {
    if (theme == AppThemes.dark) {
      return Color.lerp(color, Colors.black, amount)!;
    }

    return Color.lerp(color, Colors.white, amount)!;
  }

  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;

    return BaseView<TransactionViewModel>(
      onModelReady: (TransactionViewModel model) {
        model.setContext(context);
        model.init();
        model.formInit(widget.transaction);
      },
      builder:
          (context, model, child) => Scaffold(
            backgroundColor:
                (model.selectedCategories.isEmpty || (model.step == 0))
                    ? null
                    : dynamicColor(
                      Color(model.selectedCategories[model.currentStep].color),
                      theme,
                      0.4,
                    ),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title:
                  model.step == 0
                      ? null
                      : model.selectedCategories.isNotEmpty
                      ? Text(
                        "${model.selectedCategories[model.currentStep].icon} ${model.selectedCategories[model.currentStep].name}",
                      )
                      : null,
              actions: [
                (model.step == 1)
                    ? SizedBox(
                      width: 56,
                      child: TextButton(
                        onPressed: () {
                          if (widget.transaction != null) {
                            Navigator.of(context).pop();
                            return;
                          }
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
                    ? _buildCategorySelection(model, theme)
                    : _buildTransactionForm(model),
          ),
    );
  }

  String amountInWords = '';

  Widget _buildTransactionForm(TransactionViewModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Column(
                            children: [
                              FormBuilderTextField(
                                name: 'amount',
                                autofocus: true,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  hintText: "0".toAmount,
                                  hintStyle: const TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                ),
                                onChanged: (s) {
                                  setState(() {
                                    amountInWords = s ?? '';
                                  });
                                },
                                validator: FormBuilderValidators.compose([
                                  FormBuilderValidators.required(errorText: ""),
                                  FormBuilderValidators.minLength(
                                    2,
                                    errorText: "",
                                  ),
                                ]),
                                inputFormatters: [
                                  CurrencyPrefixInputFormatter(
                                    prefix: "".toAmount,
                                  ),
                                ],
                              ),
                              amountInWords.isNotEmpty
                                  ? Text(
                                    getCurrencyInWords(amountInWords),
                                    style: context.textTheme.bodyMedium
                                        ?.copyWith(
                                          color: context.colors.onSurface
                                              .withOpacity(0.5),
                                        ),
                                  ).pt(8)
                                  : SizedBox.shrink(),
                            ],
                          ),
                        ).pt(16),
                        FormBuilderField<DateTime?>(
                          name: 'createdAt',
                          builder: (FormFieldState field) {
                            // Get the current form value if it exists
                            final formValue = field.value;

                            // Set focusedDate based on form value or fallback to a default
                            final initialDate =
                                formValue ??
                                DateTime.now(); // Or your static value

                            return EasyDateTimeLinePicker(
                              headerOptions: HeaderOptions(
                                headerType: HeaderType.none,
                              ),
                              itemExtent: 56,
                              timelineOptions: TimelineOptions(height: 72),
                              firstDate: DateTime(2024, 3, 18),
                              lastDate: DateTime.now(),
                              focusedDate: initialDate,
                              onDateChange: (selectedDate) {
                                field.didChange(selectedDate);
                              },
                            );
                          },
                        ),

                        // FieldBuilder(
                        //   label: "Amount",
                        //   child: Column(
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     children: [
                        //       FormBuilderTextField(
                        //         name: 'amount',
                        //         autofocus: true,
                        //         textAlign: TextAlign.center,
                        //         decoration: const InputDecoration(
                        //           hintText: 'Amount',
                        //           // prefix: Icon(Icons.currency_rupee),
                        //           // prefixIconConstraints: BoxConstraints(
                        //           //   minHeight: 48,
                        //           //   minWidth: 36,
                        //           //   maxHeight: 48,
                        //           //   maxWidth: 36,
                        //           // ),
                        //         ),
                        //         inputFormatters: [
                        //           FilteringTextInputFormatter.digitsOnly,
                        //           LengthLimitingTextInputFormatter(6),
                        //         ],
                        //         onChanged: (s) {
                        //           setState(() {
                        //             amountInWords = s ?? '';
                        //           });
                        //         },
                        //         keyboardType: TextInputType.number,
                        //         validator: FormBuilderValidators.compose([
                        //           FormBuilderValidators.required(),
                        //         ]),
                        //       ),
                        //       amountInWords.isNotEmpty
                        //           ? Text(
                        //             getCurrencyInWords(amountInWords),
                        //           ).pt(8)
                        //           : SizedBox.shrink(),
                        //     ],
                        //   ),
                        // ).phv(16, 0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Account').pb(4).phv(16, 0),

                            model.accountList.isEmpty
                                ? CalloutBox(
                                  onTap: () {
                                    Navigator.of(context)
                                        .push(
                                          MaterialPageRoute<void>(
                                            builder: (BuildContext context) {
                                              return AccountForm(account: null);
                                            },
                                            fullscreenDialog: true,
                                          ),
                                        )
                                        .then((value) async {
                                          await model.formInit(
                                            widget.transaction,
                                          );
                                        });
                                  },
                                  title: 'No Accounts',
                                  subtitle: 'Please add an account to continue',
                                )
                                : Container(
                                  decoration: BoxDecoration(
                                    color: context.colors.secondaryContainer,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: model.accountList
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
                                                        .secondaryContainer,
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
                                                        a.accountType?.icon ??
                                                            '',
                                                        style:
                                                            context
                                                                .textTheme
                                                                .titleLarge,
                                                      ),
                                                      Text(
                                                        a.name ?? '',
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
                                        .toList()
                                        .divide(Divider(height: 1)),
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
                      collapsedBackgroundColor: context.colors.secondaryContainer,
                      backgroundColor: context.colors.secondaryContainer,
                      controller: model.controller,
                      initiallyExpanded:
                          widget.transaction == null ? false : true,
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
                                                Text(
                                                  "${pm['emoji']} ${pm['name']}",
                                                ),
                                              ],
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
                            style: categoryButtonStyle(
                              model.selectedCategories[model.currentStep],
                            ),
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

                                      debugPrint(
                                        "formVal.toString() => $formVal",
                                      );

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

                                      if (model.currentStep <
                                          model.selectedCategories.length - 1) {
                                        model.currentStep++;
                                        model.formKey.currentState?.reset();

                                        Category category =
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
                                        model.saveTransaction(
                                          widget.transaction,
                                        );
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

  Widget _buildCategorySelection(TransactionViewModel model, AppThemes theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select categories you spent 🧐",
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
              Category c = model.categoryList[index];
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(c.icon, style: context.textTheme.titleLarge),
                          inOut(c, theme),
                        ],
                      ),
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

  Widget inOut(Category c, AppThemes theme) {
    Color color = Colors.blueGrey;
    String content = "IN";
    var icons = SolarIconsBold.roundDoubleAltArrowDown;

    switch (c.type) {
      case CategoryType.credit:
      case CategoryType.savings:
      case CategoryType.investment:
        color = dynamicColor(Colors.green, theme);
        content = "IN";
        icons = SolarIconsBold.roundDoubleAltArrowUp;
        break;
      case CategoryType.debit:
      case CategoryType.debt:
        color = dynamicColor(Colors.red, theme);
        content = "OUT";
        icons = SolarIconsBold.roundDoubleAltArrowDown;
        break;
      default:
        color = dynamicColor(Colors.blue, theme);
        content = "TRANSFER";
        icons = SolarIconsBold.doubleAltArrowDown;
        break;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Text(
          //   content,
          //   style: context.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
          // ),
          Icon(icons, size: 16, color: color),
        ],
      ),
    );
  }

  ButtonStyle categoryButtonStyle(Category c) {
    Color color = Colors.blueGrey;

    switch (c.type) {
      case CategoryType.credit:
      case CategoryType.savings:
      case CategoryType.investment:
        color = Colors.green;
        break;
      case CategoryType.debit:
      case CategoryType.debt:
        color = Colors.red;
        break;
      default:
        color = Colors.blue;
        break;
    }

    return ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
    );
  }
}

class CurrencyPrefixInputFormatter extends TextInputFormatter {
  final String prefix;

  CurrencyPrefixInputFormatter({this.prefix = '₹'});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String raw = newValue.text;

    // Strip prefix
    if (raw.startsWith(prefix)) {
      raw = raw.substring(prefix.length);
    }

    // Remove non-digit and non-dot
    raw = raw.replaceAll(RegExp(r'[^\d.]'), '');

    // Only one dot allowed
    if ('.'.allMatches(raw).length > 1) return oldValue;

    // Enforce 2 decimal precision
    if (raw.contains('.')) {
      final parts = raw.split('.');
      if (parts.length > 2 || parts[1].length > 2) return oldValue;
    }

    // Prevent leading 0 unless it's 0. or just 0
    if (raw.length > 1 && raw.startsWith('0') && !raw.startsWith('0.')) {
      return oldValue;
    }

    final formatted = '$prefix$raw';

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
