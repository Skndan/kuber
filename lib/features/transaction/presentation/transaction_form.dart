import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:solar_icons/solar_icons.dart';

import 'package:kuber/product/components/ui/callout.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart'
    show Transaction;

/// Created by Balaji Malathi on 4/24/2025 at 21:11.
class TransactionForm extends StatefulWidget {
  final Transaction? transaction;

  /// Offers only income categories for a new entry.
  final bool income;

  const TransactionForm({super.key, this.transaction, this.income = false});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState
    extends BaseState<TransactionForm, TransactionViewModel> {
  Color dynamicColor(Color color, bool isDarkMode, [double amount = 0.2]) {
    if (isDarkMode) {
      return Color.lerp(color, Colors.black, amount)!;
    }

    return Color.lerp(color, Colors.white, amount)!;
  }

  final formKey = GlobalKey<FormBuilderState>();

  /// What was typed before opening the category picker during an edit.
  Map<String, dynamic> _pendingEdit = {};

  bool get _editing => widget.transaction != null;

  void _pickCategory() {
    _pendingEdit = {...?formKey.currentState?.instantValue};
    model.step = 0;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await model.initForm.execute(widget.transaction);
    if (widget.transaction != null && model.initForm.completed) _patchForm();
  }

  /// The form is only built once [TransactionViewModel.step] is 1.
  void _patchForm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) formKey.currentState?.patchValue(model.currentEntry);
    });
  }

  void _goToStep(int step) {
    model.currentStep = step;
    _patchForm();
  }

  Future<void> _save() async {
    if (model.save.running) return;
    await model.save.execute(widget.transaction);
    if (!mounted) return;
    if (model.save.completed) {
      final updated = model.save.result.valueOrNull;
      if (updated != null) {
        context.pushReplacement(Routes.transactionDetail, extra: updated);
      } else {
        context.pop();
      }
    } else if (model.save.error) {
      showToast('❌ Failed to save transaction');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          (model.selectedCategories.isEmpty || (model.step == 0))
              ? null
              : dynamicColor(
                Color(model.selectedCategories[model.currentStep].color),
                context.isDarkMode,
                0.4,
              ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title:
            model.step == 0
                ? Text(
                  _editing
                      ? "Change category"
                      : widget.income
                      ? "Where did it come from?"
                      : "Select categories you spent",
                )
                : model.selectedCategories.isNotEmpty
                ? Text(
                  "${model.selectedCategories[model.currentStep].icon} ${model.selectedCategories[model.currentStep].name}",
                )
                : null,
        actions: [
          if (_editing && model.step == 1)
            IconButton(
              tooltip: 'Change category',
              onPressed: _pickCategory,
              icon: const Icon(Icons.swap_horiz),
            ),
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
                      _goToStep(model.currentStep - 1);
                    }
                  },
                  child: Text('Back'),
                ),
              )
              : SizedBox.shrink(),
        ],
      ),
      body: KeypadHost(
        child:
            model.step == 0
                ? _buildCategorySelection(model, context.isDarkMode)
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
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Column(
                            children: [
                              KeypadTarget(
                                mode: KeypadMode.money,
                                formatters: [
                                  CurrencyPrefixInputFormatter(
                                    prefix: "".toAmount,
                                  ),
                                ],
                                child: FormBuilderTextField(
                                  name: 'amount',
                                  autofocus: true,
                                  keyboardType: TextInputType.none,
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
                                    FormBuilderValidators.required(
                                      errorText: "",
                                    ),
                                    FormBuilderValidators.minLength(
                                      2,
                                      errorText: "",
                                    ),
                                    (value) =>
                                        (Money.tryParse(value ?? '') ??
                                                    Money.zero) >
                                                Money.zero
                                            ? null
                                            : '',
                                  ]),
                                  inputFormatters: [
                                    CurrencyPrefixInputFormatter(
                                      prefix: "".toAmount,
                                    ),
                                  ],
                                ),
                              ),
                              amountInWords.isNotEmpty
                                  ? Text(
                                    getCurrencyInWords(amountInWords),
                                    style: context.textTheme.bodyMedium
                                        ?.copyWith(
                                          color: context.colors.onSurface
                                              .withValues(alpha: 0.5),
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
                                    context.push(Routes.accountForm).then((
                                      value,
                                    ) async {
                                      await _init();
                                    });
                                  },
                                  title: 'No Accounts',
                                  subtitle: 'Please add an account to continue',
                                )
                                : RadioGroup<String>(
                                  groupValue: model.accountId,
                                  onChanged: (s) {
                                    model.accountId = s;
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: context.colors.secondaryContainer,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: model.accountList
                                          .map(
                                            (a) => InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(16),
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
                                                    Radio(value: a.id),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList()
                                          .divide(Divider(height: 1)),
                                    ),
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
                      collapsedBackgroundColor:
                          context.colors.secondaryContainer,
                      backgroundColor: context.colors.secondaryContainer,
                      maintainState: true,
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
                                    formKey.currentState?.reset();
                                    _goToStep(model.currentStep + 1);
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
                                (formKey.currentState?.saveAndValidate() ??
                                        false)
                                    ? () {
                                      model.accountError = '';

                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      var formVal = formKey.currentState!.value;

                                      AppLog.debug('transaction', formVal);

                                      var form = {
                                        ...formVal,
                                        "account": model.accountId,
                                      };

                                      // AppLog.debug('transaction', form);

                                      if (form['account'] == null) {
                                        model.accountError =
                                            'Please select the account';
                                        return;
                                      }

                                      model.storeCurrentEntry(form);

                                      if (model.currentStep <
                                          model.selectedCategories.length - 1) {
                                        formKey.currentState?.reset();
                                        _goToStep(model.currentStep + 1);
                                      } else {
                                        _save();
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

  Widget _buildCategorySelection(TransactionViewModel model, bool isDarkMode) {
    final categories =
        widget.income && !_editing
            ? [
              for (final c in model.categoryList)
                if (c.type == CategoryType.credit) c,
            ]
            : model.categoryList;
    if (widget.income && categories.isEmpty && model.initForm.completed) {
      return Center(
        child: EmptyStateWidget(
          asset: 'assets/image/empty-document.png',
          title: 'No income categories yet',
          message: 'Add one, such as Salary',
          action: ElevatedButton(
            onPressed: () async {
              await context.push(Routes.categoryForm);
              if (mounted) await _init();
            },
            child: const Text('Add a category'),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_editing && !widget.income)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.push(Routes.transferForm),
              child: const Text('Transfer between accounts'),
            ),
          ).phv(16, 8),
        Expanded(
          child: GridView.builder(
            itemCount: categories.length,
            padding: EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (BuildContext context, int index) {
              Category c = categories[index];
              final selected =
                  _editing
                      ? model.selectedCategories.any((s) => s.id == c.id)
                      : model.selectedCategories.contains(c);
              return InkWell(
                onTap: () {
                  if (_editing) {
                    model.changeCategory(c, _pendingEdit);
                    _patchForm();
                  } else {
                    model.selectCategory(c);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(c.color).withValues(alpha: 0.2),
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
                          inOut(c, context.isDarkMode),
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
        if (!_editing)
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

  Widget inOut(Category c, bool isDarkMode) {
    Color color = Colors.blueGrey;
    var icons = SolarIconsBold.roundDoubleAltArrowDown;

    switch (c.type) {
      case CategoryType.credit:
      case CategoryType.savings:
      case CategoryType.investment:
        color = dynamicColor(Colors.green, isDarkMode);
        icons = SolarIconsBold.roundDoubleAltArrowUp;
        break;
      case CategoryType.debit:
      case CategoryType.debt:
        color = dynamicColor(Colors.red, isDarkMode);
        icons = SolarIconsBold.roundDoubleAltArrowDown;
        break;
      default:
        color = dynamicColor(Colors.blue, isDarkMode);
        icons = SolarIconsBold.doubleAltArrowDown;
        break;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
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
