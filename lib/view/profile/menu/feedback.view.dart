import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/column_spacing_widget.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';

import '../../../product/data/feedback.dart';

/// Created by Balaji Malathi on 5/3/2025 at 20:48.
class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView> {


  final formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Feedback')),
      body: ColumnSpacing(
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          FieldBuilder(
            label: "Feedback Type",
            child: FormBuilderDropdown(
              name: "type",
              hint: Row(
                children: [
                  Text("👀"),
                  Text("Select Account Type"),
                ].divide(Spacing.horizontal(8)),
              ),
              items: [
                ...feedbackList.map(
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
            label: "Email",
            message: "We'll only use this to follow up on your feedback",
            child: FormBuilderTextField(
              name: "email",
              decoration: InputDecoration(
                hintText: "Your Email (Optional)",
              ),
              keyboardType: TextInputType.emailAddress,
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(),
              ]),
              inputFormatters: [LengthLimitingTextInputFormatter(40)],
            ),
          ),
          FieldBuilder(
            label: "Your feedback",
            child: FormBuilderTextField(
              name: "feedback",
              maxLines: 3,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText:
                "Tell us what you think...",
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.saveAndValidate() ??
                  false) {
                FocusManager.instance.primaryFocus?.unfocus();
                var formVal = formKey.currentState!.value;

                debugPrint(formVal.toString());


              } else {
                debugPrint(
                  formKey.currentState?.value.toString(),
                );

                debugPrint('validation failed');
              }
            },
            child: Text("Send Feedback"),
          ),
        ],
      ),
    );
  }
}
