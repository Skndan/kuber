import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/features/profile/presentation/feedback_viewmodel.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/column_spacing_widget.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';

import 'package:kuber/product/data/feedback.dart';

/// Created by Balaji Malathi on 5/3/2025 at 20:48.
class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends BaseState<FeedbackView, FeedbackViewModel> {
  final formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Feedback')),
      body: FormBuilder(
        key: formKey,
        child: ColumnSpacing(
          padding: EdgeInsets.symmetric(horizontal: 16),
          children: [
            FieldBuilder(
              label: "Feedback Type",
              child: FormBuilderDropdown(
                name: "type",
                hint: Row(
                  children: [
                    Text("👀"),
                    Text("Select Feedback Type"),
                  ].divide(Spacing.horizontal(8)),
                ),
                items: [
                  ...feedbackList.map(
                    (e) => DropdownMenuItem(
                      value: e.id,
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
                decoration: InputDecoration(hintText: "Your Email (Optional)"),
                keyboardType: TextInputType.emailAddress,
                inputFormatters: [LengthLimitingTextInputFormatter(40)],
              ),
            ),
            FieldBuilder(
              label: "Your feedback",
              child: FormBuilderTextField(
                name: "feedback",
                maxLines: 3,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  hintText: "Tell us what you think...",
                ),
                maxLength: 250,
                inputFormatters: [LengthLimitingTextInputFormatter(250)],
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.saveAndValidate() ?? false) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  var formVal = formKey.currentState!.value;

                  await model.send.execute(formVal);
                  if (!context.mounted) return;
                  if (model.send.completed) {
                    showToast("🙏 Thanks for your feedback");
                    context.pop();
                  } else if (model.send.error) {
                    showToast("❌ Failed to send feedback");
                  }
                } else {
                  AppLog.debug('feedback', formKey.currentState?.value);
                  AppLog.warn('feedback', 'validation failed');
                }
              },
              child: Text("Send Feedback"),
            ),
          ],
        ),
      ),
    );
  }
}
