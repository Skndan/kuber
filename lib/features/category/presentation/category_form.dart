import 'package:go_router/go_router.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart'
    show FormBuilderValidators;
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';

import 'package:kuber/features/category/presentation/category_types.dart';
import 'package:kuber/features/category/presentation/widgets/emoji_picker_section.dart';

/// Created by Balaji Malathi on 4/23/2025 at 15:59.
class CategoryFormWidget extends StatefulWidget {
  final Category? existing;

  const CategoryFormWidget({super.key, this.existing});

  @override
  State<CategoryFormWidget> createState() => _CategoryFormWidgetState();
}

class _CategoryFormWidgetState
    extends BaseState<CategoryFormWidget, CategoryViewModel> {
  final formKey = GlobalKey<FormBuilderState>();
  late final Map<String, dynamic>? initialValue = switch (widget.existing) {
    null => null,
    final c => {
      'name': c.name,
      'icon': c.icon,
      'color': c.color,
      'type': c.type,
    },
  };

  Future<void> _save(Map<String, dynamic> form) async {
    final isUpdate = widget.existing != null;
    await model.save.execute((existing: widget.existing, form: form));
    if (!mounted) return;
    if (model.save.completed) {
      showToast(isUpdate ? "✅ Category Updated" : "✅ New Category Added");
      context.pop();
    } else if (model.save.error) {
      showToast("❌ Failed to save category");
    }
  }

  String iconPicked = '💡';
  Color iconPickedColor = Colors.amber;
  String category = '';
  CategoryType type = CategoryType.debit;

  @override
  void initState() {
    super.initState();
    iconPickedColor = Color(initialValue?["color"] ?? 0xFFFFB300);
    iconPicked = initialValue?["icon"] ?? '💡';
    category = initialValue?["name"] ?? '';
    type = initialValue?["type"] ?? CategoryType.debit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(initialValue == null ? 'Add Category' : 'Edit Category'),
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                FormBuilder(
                  key: formKey,
                  initialValue: initialValue ?? {},
                  child: Column(
                    children: [
                      FieldBuilder(
                        label: "Category Name",
                        child: FormBuilderTextField(
                          name: "name",
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Enter category name',
                          ),
                          onChanged: (s) {
                            setState(() {
                              category = s ?? '';
                            });
                          },
                          textCapitalization: TextCapitalization.words,
                          keyboardType: TextInputType.name,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(),
                          ]),
                        ),
                      ).pb(16),
                      FieldBuilder(
                        label: "Category Type",
                        child: FormBuilderDropdown(
                          name: 'type',
                          decoration: const InputDecoration(
                            hintText: 'Category Type',
                          ),
                          hint: const Text(
                            "👀  Select Category Type",
                            overflow: TextOverflow.ellipsis,
                          ),
                          items:
                              typeList
                                  .map(
                                    (pm) => DropdownMenuItem(
                                      value: pm.value,
                                      child: Row(
                                        children: [
                                          Text("${pm.icon}  ${pm.name}"),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    ],
                  ),
                ).phv(16, 0).toSliver,
                Text("Choose category color").phv(16, 16).toSliver,
                FlexibleColorPicker(
                  pickerColor: iconPickedColor,
                  availableColors: [
                    Colors.red,
                    Colors.pink,
                    Colors.deepOrange,
                    Colors.orange,
                    Colors.amber,
                    Colors.yellow,
                    Colors.lime,
                    Colors.lightGreen,
                    Colors.green,
                    Colors.teal,
                    Colors.cyan,
                    Colors.lightBlue,
                    Colors.blue,
                    Colors.indigo,
                    Colors.deepPurple,
                    Colors.purple,
                  ],
                  onColorChanged: (Color color) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    setState(() => iconPickedColor = color);
                  },
                  colorsPerRow: 8,
                ).toSliver,
                EmojiPickerSection(
                  selected: iconPicked,
                  color: iconPickedColor,
                  categoryName: category,
                  onSelected: (emoji) => setState(() => iconPicked = emoji),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: TextButton.styleFrom(
              elevation: 0,
              backgroundColor: context.colors.primaryContainer,
              foregroundColor: context.colors.onPrimaryContainer,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              minimumSize: Size(context.width - 32, 48),
            ),
            onPressed: () async {
              if (formKey.currentState?.saveAndValidate() ?? false) {
                FocusManager.instance.primaryFocus?.unfocus();

                var formVal = formKey.currentState!.value;
                var form = {
                  ...formVal,
                  "icon": iconPicked,
                  "color": iconPickedColor.toARGB32(),
                };

                AppLog.debug('category', form);

                await _save(form);
              } else {
                AppLog.debug('category', formKey.currentState?.value);
                AppLog.warn('category', 'validation failed');
              }
            },
            child: Text("Save"),
          ).pa(16),
        ],
      ),
    );
  }
}

class FlexibleColorPicker extends StatelessWidget {
  final Color pickerColor;
  final List<Color> availableColors;
  final ValueChanged<Color> onColorChanged;
  final double colorItemSize;
  final double spacing;
  final int colorsPerRow;

  const FlexibleColorPicker({
    super.key,
    required this.pickerColor,
    required this.availableColors,
    required this.onColorChanged,
    this.colorItemSize = 40.0,
    this.spacing = 8.0,
    this.colorsPerRow = 6,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: colorsPerRow,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      padding: EdgeInsets.symmetric(horizontal: 16),
      children:
          availableColors.map((color) {
            return GestureDetector(
              onTap: () => onColorChanged(color),
              child: Container(
                width: colorItemSize,
                height: colorItemSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
                child:
                    pickerColor == color
                        ? Icon(
                          Icons.check,
                          color: context.colors.surface,
                          size: 20, // Adjust size as needed
                        )
                        : null,
              ),
            );
          }).toList(),
    );
  }
}
