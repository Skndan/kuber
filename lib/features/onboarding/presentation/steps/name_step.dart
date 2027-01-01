import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/features/onboarding/presentation/widgets/step_intro.dart';

/// Ask what to call the user. The keyboard can suggest a given name;
/// the app never reads contacts.
class NameStep extends StatefulWidget {
  const NameStep({super.key, required this.name, required this.onChanged});

  final String? name;
  final ValueChanged<String> onChanged;

  @override
  State<NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<NameStep> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name ?? '');
  }

  @override
  void didUpdateWidget(covariant NameStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.name ?? '';
    if (next != _controller.text) {
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StepIntro(
            title: 'How would you want us to call you?',
            body: 'This is the name Kuber will use when it talks to you.',
          ),
          const SizedBox(height: 24),
          AutofillGroup(
            child: TextField(
              controller: _controller,
              autofocus: true,
              autofillHints: const [AutofillHints.givenName],
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              inputFormatters: [LengthLimitingTextInputFormatter(40)],
              decoration: const InputDecoration(hintText: 'Your name'),
              onChanged: widget.onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
