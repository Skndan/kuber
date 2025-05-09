import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/column_spacing_widget.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:toastification/toastification.dart';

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

                  debugPrint(formVal.toString());

                  await submitFeedback(
                    type: formVal["type"],
                    email: formVal["email"],
                    feedback: formVal["feedback"],
                  );
                } else {
                  debugPrint(formKey.currentState?.value.toString());

                  debugPrint('validation failed');
                }
              },
              child: Text("Send Feedback"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitFeedback({
    required int type,
    required String feedback,
    String? email,
  }) async {
    await supabase.from('feedback').insert({
      'type': type,
      'feedback': feedback,
      'email': email,
      'created_at': DateTime.now().toIso8601String(),
    });

    toastification.show(
      style: ToastificationStyle.simple,
      title: Text("🙏 Thanks for your feedback"),
      autoCloseDuration: const Duration(seconds: 3),
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }
}
