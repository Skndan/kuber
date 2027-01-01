import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/column_spacing_widget.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/features/account/presentation/account_viewmodel.dart';

import 'package:kuber/features/account/presentation/account_types.dart';

/// Created by Balaji Malathi on 4/24/2025 at 14:58.
class AccountForm extends StatefulWidget {
  final Account? account;

  const AccountForm({super.key, this.account});

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends BaseState<AccountForm, AccountViewModel> {
  final formKey = GlobalKey<FormBuilderState>();
  String amountInWords = "";

  Future<void> _save(Map<String, dynamic> form) async {
    final isUpdate = widget.account != null;
    await model.save.execute((existing: widget.account, form: form));
    if (!mounted) return;
    if (model.save.completed) {
      showToast(isUpdate ? "✅ Account Updated" : "✅ New Account Added");
      context.pop();
    } else if (model.save.error) {
      showToast("❌ Failed to save account");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Account')),
      body: KeypadHost(
        child: FormBuilder(
          key: formKey,

          initialValue:
              widget.account == null
                  ? {}
                  : {
                    "name": widget.account!.name,
                    "accountNumber": widget.account!.accountNumber,
                    "balance": widget.account!.balance.toInput,
                    "type": accountList.firstWhere(
                      (e) => e.id == widget.account?.accountType?.id,
                    ),
                  },

          child: ColumnSpacing(
            padding: EdgeInsets.symmetric(horizontal: 16),
            children: [
              FieldBuilder(
                label: "Account Type",
                child: FormBuilderDropdown(
                  name: "type",
                  hint: Row(
                    children: [
                      Text("👀"),
                      Text("Select Account Type"),
                    ].divide(Spacing.horizontal(8)),
                  ),
                  items: [
                    ...accountList.map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Row(
                          children: [
                            Text(e.icon),
                            Text(e.name),
                          ].divide(Spacing.horizontal(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              FieldBuilder(
                label: "Account Name",
                child: FormBuilderTextField(
                  name: "name",
                  decoration: InputDecoration(
                    hintText: "e.g., Cash on Hand, Bank, Card",
                  ),
                  inputFormatters: [LengthLimitingTextInputFormatter(30)],
                ),
              ),
              FieldBuilder(
                label: "Account Number (Optional)",
                child: KeypadTarget(
                  mode: KeypadMode.digits,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  child: FormBuilderTextField(
                    name: "accountNumber",
                    keyboardType: TextInputType.none,
                    decoration: InputDecoration(
                      hintText:
                          "Last 4 digits of Account Number or Card Number",
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                  ),
                ),
              ),
              FieldBuilder(
                label: "Current Balance",
                child: KeypadTarget(
                  mode: KeypadMode.signedMoney,
                  formatters: [MoneyInputFormatter(allowNegative: true)],
                  child: FormBuilderTextField(
                    name: "balance",
                    keyboardType: TextInputType.none,
                    decoration: InputDecoration(
                      hintText: "Current Balance",
                      prefixIcon: Icon(Icons.currency_rupee),
                      prefixIconConstraints: BoxConstraints(
                        minHeight: 48,
                        minWidth: 36,
                        maxHeight: 48,
                        maxWidth: 36,
                      ),
                    ),
                    onChanged: (s) {
                      setState(() {
                        amountInWords = s ?? '';
                      });
                    },
                    inputFormatters: [MoneyInputFormatter(allowNegative: true)],
                  ),
                ),
              ),
              amountInWords.isNotEmpty
                  ? Text(getCurrencyInWords(amountInWords))
                  : SizedBox.shrink(),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState?.saveAndValidate() ?? false) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    var formVal = formKey.currentState!.value;

                    AppLog.debug('account', formVal);

                    final accountType = formVal["type"];
                    if (accountType is! AccountTypeList) {
                      AppLog.warn('account', 'validation failed');
                      return;
                    }

                    var form = {
                      ...formVal,
                      "icon": accountType.icon,
                      "type": accountType.id,
                      "accountType": accountType.name,
                    };

                    await _save(form);
                  } else {
                    AppLog.debug('account', formKey.currentState?.value);
                    AppLog.warn('account', 'validation failed');
                  }
                },
                child: Text("Save Account"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
