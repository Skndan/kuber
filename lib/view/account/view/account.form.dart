import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/column_spacing_widget.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/service/currency.service.dart';
import 'package:kuber/view/account/account.viewmodel.dart';

import '../../../product/db/db.dart';
import '../account.model.dart';

/// Created by Balaji Malathi on 4/24/2025 at 14:58.
class AccountForm extends StatefulWidget {
  final Account? account;

  const AccountForm({super.key, this.account});

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  String amountInWords = "";

  @override
  Widget build(BuildContext context) {
    return BaseView<AccountViewModel>(
      onModelReady: (AccountViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
            appBar: AppBar(title: Text('Add Account')),
            body: FormBuilder(
              key: model.formKey,

              initialValue:
                  widget.account == null
                      ? {}
                      : {
                        ...widget.account?.toJson() ?? {},
                        "balance": widget.account?.balance.toString(),
                        "type": accountList.firstWhere(
                          (e) => e.id == widget.account?.type.toString(),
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
                    child: FormBuilderTextField(
                      name: "accountNumber",
                      keyboardType: TextInputType.number,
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
                  FieldBuilder(
                    label: "Current Balance",
                    child: FormBuilderTextField(
                      name: "balance",
                      keyboardType: TextInputType.number,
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
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                    ),
                  ),
                  amountInWords.isNotEmpty
                      ? Text(getCurrencyInWords(amountInWords))
                      : SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: () async {
                      if (model.formKey.currentState?.saveAndValidate() ??
                          false) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        var formVal = model.formKey.currentState!.value;

                        debugPrint(formVal.toString());

                        AccountTypeList accountType =
                            formVal["type"] as AccountTypeList;

                        var form = {
                          ...formVal,
                          "icon": accountType.icon,
                          "type": accountType.id,
                          "accountType": accountType.name,
                        };

                        print(form);
                        print(widget.account?.toJson());

                        await model.submit(widget.account?.toJson(), form);
                      } else {
                        debugPrint(
                          model.formKey.currentState?.value.toString(),
                        );
                        debugPrint('validation failed');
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
