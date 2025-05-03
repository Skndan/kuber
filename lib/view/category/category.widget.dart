import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart'
    show FormBuilderValidators;
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/view/category/category.viewmodel.dart';

import 'category.model.dart';

/// Created by Balaji Malathi on 4/23/2025 at 15:59.
class CategoryFormWidget extends StatefulWidget {
  final GlobalKey<FormBuilderState> formKey;
  final Map<String, dynamic>? initialValue;

  const CategoryFormWidget({
    super.key,
    required this.formKey,
    this.initialValue,
  });

  @override
  State<CategoryFormWidget> createState() => _CategoryFormWidgetState();
}

class _CategoryFormWidgetState extends State<CategoryFormWidget> {
  String iconPicked = '💡';
  Color iconPickedColor = Colors.amber;
  String category = '';
  CategoryType type = CategoryType.debit;

  @override
  void initState() {
    iconPickedColor = Color(widget.initialValue?["color"] ?? 0xFFFFB300);
    iconPicked = widget.initialValue?["icon"] ?? '💡';
    category = widget.initialValue?["name"] ?? '';
    type = widget.initialValue?["type"] ?? CategoryType.debit;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<CategoryViewModel>(
      onModelReady: (CategoryViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder: (context, model, child) {
        var smiling = [
          // Essentials
          '🏠', '🍽️', '🍲', '💧', '🥦',
          '🥕', '🍎', '🍌', '🍗', '🛒',
          '🥩', '🐟', '🥚', '🥛', '🎛️',
          '☕',

          // Health
          '🏥', '🧘', '💨',

          // Work & Education
          '✏️', '💼', '🎓', '🖥️',

          // Transportation
          '⛽', '🛵', '🚗', '🛺', '🚌',
          '✈️',

          // Family & Pets
          '👨‍👩‍👧‍', '🐶', '🐱',

          // Lifestyle
          '💡', '📱', '🎮', '🛍️', '💅',
          '🍷', '🍺', '🍾', '🍕', '🎉',
          '🎬',

          // Nature
          '💐', '🌿', '🌱', '🌳',

          // Miscellaneous
          '👕', '👗',
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.initialValue == null ? 'Add Category' : 'Edit Category',
            ),
          ),
          body: CustomScrollView(
            slivers: [
              FormBuilder(
                key: widget.formKey,
                initialValue: widget.initialValue ?? {},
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
                        inputFormatters: [LengthLimitingTextInputFormatter(20)],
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
                        hint: Row(
                          children: [
                            Text("👀"),
                            Text("Select Category Type"),
                          ].divide(Spacing.horizontal(8)),
                        ),
                        items:
                            typeList
                                .map(
                                  (pm) => DropdownMenuItem(
                                    value: pm.value,
                                    child: Row(
                                      children: [Text("${pm.icon}  ${pm.name}")],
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
                  // Reds (warm colors first)
                  Colors.red,
                  Colors.pink,
                  Colors.deepOrange,
                  Colors.orange,
                  Colors.amber,

                  // Yellows (transition to greens)
                  Colors.yellow,
                  Colors.lime,

                  // Greens (cool colors)
                  Colors.lightGreen,
                  Colors.green,
                  Colors.teal,

                  // Blues (cool to neutral)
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
                // Optional: Customize size
                colorsPerRow: 8, // Optional: Change number of colors per row
              ).toSliver,
              Text("Choose category icon").phv(16, 16).toSliver,
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8, // Number of columns
                    crossAxisSpacing: 8.0, // Horizontal spacing between items
                    mainAxisSpacing: 8.0, // Vertical spacing between items
                    childAspectRatio: 1.0, // Ratio of width to height
                  ),
                  itemCount: smiling.length,
                  itemBuilder: (BuildContext context, int index) {
                    var icon = smiling[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          iconPicked = icon;
                        });
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border:
                              iconPicked == icon
                                  ? Border.all(color: iconPickedColor, width: 2)
                                  : null,
                        ),
                        child: Center(
                          child: Text(
                            smiling[index],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (category.isNotEmpty)
                SliverPersistentHeader(
                  pinned: true, // Makes it stick when scrolling
                  delegate: _StickyHeaderDelegate(
                    minHeight: 100,
                    maxHeight: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            AnimatedContainer(
                              duration: 200.ms,
                              height: 100,
                              width: 100,
                              margin: EdgeInsets.only(top: 16),
                              decoration: BoxDecoration(
                                color: iconPickedColor.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: context.paddingHighAll,
                              child: Center(
                                child: Text(
                                  iconPicked,
                                  style: const TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              category,
                              style: TextStyle(
                                color: context.colors.onSurface,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
                  if (widget.formKey.currentState?.saveAndValidate() ?? false) {
                    FocusManager.instance.primaryFocus?.unfocus();

                    var formVal = widget.formKey.currentState!.value;
                    var form = {
                      ...formVal,
                      "icon": iconPicked,
                      "color": iconPickedColor.value,
                    };

                    debugPrint(form.toString());

                    await model.submit(widget.initialValue, form);
                  } else {
                    debugPrint(widget.formKey.currentState?.value.toString());
                    debugPrint('validation failed');
                  }
                },
                child: Text("Save"),
              ).pa(16).toSliver,
            ],
          ),
        );
      },
    );
  }
}

// Delegate class for the sticky header
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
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
