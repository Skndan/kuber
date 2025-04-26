import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart'
    show FormBuilderValidators;
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/view/category/category.viewmodel.dart';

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

  @override
  void initState() {
    iconPickedColor = Color(widget.initialValue?["color"] ?? 0xFFFFB300);
    iconPicked = widget.initialValue?["icon"] ?? '💡';
    super.initState();
  }

  // Future<void> _showIconPickerDialog() async {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //
  //     builder: (context) {
  //       return IconPicker();
  //     },
  //   ).then((iconPicked) {
  //     setState(() {
  //       this.iconPicked = iconPicked["icon"];
  //       iconPickedColor = Color(iconPicked["color"]);
  //     });
  //   });
  // }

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
          '🏠', '🍽️', '🍲', '💧', '🍗',
          '🥩', '🐟', '🥚', '🥛', '🛒',
          '☕', '🎛️', '🥦',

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
          appBar: AppBar(title: Text('Add Category')),
          body: CustomScrollView(
            slivers: [
              Text("Choose your best color").phv(16, 16).toSliver,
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
                  setState(() => iconPickedColor = color);
                },
                // Optional: Customize size
                colorsPerRow: 8, // Optional: Change number of colors per row
              ).toSliver,
              Text("Choose your icon").phv(16, 16).toSliver,
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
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
                              color: Colors.white,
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
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              category,
                              style: const TextStyle(
                                color: Colors.white,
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

              FormBuilder(
                key: widget.formKey,
                initialValue: widget.initialValue ?? {},
                child: FieldBuilder(
                  label: "Category Name",
                  child: FormBuilderTextField(
                    name: "name",
                    decoration: InputDecoration(
                      hintText: 'Enter category name',
                    ),
                    onChanged: (s) {
                      setState(() {
                        category = s ?? '';
                      });
                    },
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                    ]),
                  ),
                ),
              ).phv(16, 16).toSliver,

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
                      "name": formVal["name"],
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
              ).phv(16, 0).toSliver,
            ],

            // child: Column(
            //   mainAxisSize: MainAxisSize.min,
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     Padding(
            //       padding: const EdgeInsets.symmetric(horizontal: 16.0),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //
            //           BlockPicker(
            //             pickerColor: iconPickedColor,
            //             availableColors: [Colors.red],
            //             onColorChanged: (Color color) {
            //               setState(() => iconPickedColor = color);
            //             },
            //           ).pb(16),
            //
            //           Expanded(
            //             child: GridView.count(
            //               // spacing: 4,
            //               // runSpacing: 4,
            //               crossAxisCount: 8,
            //
            //               children: [
            //                 for (var icon in smiling)
            //                   GestureDetector(
            //                     onTap: () {
            //                       setState(() {
            //                         iconPicked = icon;
            //                       });
            //                     },
            //                     child: Container(
            //                       decoration: BoxDecoration(
            //                         borderRadius: BorderRadius.circular(6),
            //                         border:
            //                             iconPicked == icon
            //                                 ? Border.all(
            //                                   color: iconPickedColor,
            //                                   width: 2,
            //                                 )
            //                                 : null,
            //                       ),
            //                       child: Text(
            //                         icon,
            //                         style:
            //                             Theme.of(context).textTheme.titleMedium,
            //                       ).pa(8),
            //                     ),
            //                   ),
            //               ],
            //             ).pb(16),
            //           ),
            //           Row(
            //             children: [
            //               Container(
            //                 decoration: BoxDecoration(
            //                   borderRadius: BorderRadius.circular(8),
            //                   color: iconPickedColor.withOpacity(0.2),
            //                   border: Border.all(color: iconPickedColor),
            //                 ),
            //                 child: Text(
            //                   iconPicked,
            //                   style: Theme.of(
            //                     context,
            //                   ).textTheme.titleLarge?.copyWith(fontSize: 24),
            //                 ).phv(6, 16),
            //               ).pr(8),
            //               Expanded(
            //                 child: FormBuilder(
            //                   key: widget.formKey,
            //                   initialValue: widget.initialValue ?? {},
            //                   child: FieldBuilder(
            //                     label: "Category Name",
            //                     child: FormBuilderTextField(
            //                       name: "name",
            //                       decoration: InputDecoration(
            //                         hintText: 'Enter category name',
            //                       ),
            //                       validator: FormBuilderValidators.compose([
            //                         FormBuilderValidators.required(),
            //                       ]),
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ],
            //           ),
            //           ElevatedButton(
            //             style: TextButton.styleFrom(
            //               elevation: 0,
            //               backgroundColor: context.colors.primaryContainer,
            //               foregroundColor: context.colors.onPrimaryContainer,
            //               shape: const RoundedRectangleBorder(
            //                 borderRadius: BorderRadius.all(Radius.circular(8)),
            //               ),
            //               minimumSize: Size(context.width - 32, 48),
            //             ),
            //             onPressed: () async {
            //               if (widget.formKey.currentState?.saveAndValidate() ??
            //                   false) {
            //                 FocusManager.instance.primaryFocus?.unfocus();
            //
            //                 var formVal = widget.formKey.currentState!.value;
            //                 var form = {
            //                   "name": formVal["name"],
            //                   "icon": iconPicked,
            //                   "color": iconPickedColor.value,
            //                 };
            //
            //                 debugPrint(form.toString());
            //
            //                 await model.submit(widget.initialValue, form);
            //               } else {
            //                 debugPrint(
            //                   widget.formKey.currentState?.value.toString(),
            //                 );
            //                 debugPrint('validation failed');
            //               }
            //             },
            //             child: Text("Save"),
            //           ).phv(0, 16),
            //         ],
            //       ),
            //     ),
            //   ],
            // ),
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

//
// class IconPicker extends StatefulWidget {
//   const IconPicker({super.key});
//
//   @override
//   State<IconPicker> createState() => _IconPickerState();
// }
//
// class _IconPickerState extends State<IconPicker> {
//   Color pickerColor = const Color(0xffffc100);
//   String icon = '😀';
//   // var smiling = [
//   //   '🍽️',
//   //   '🚗',
//   //   '🛒',
//   //   '💡',
//   //   '🛍️',
//   //   '🏠',
//   //   '🏥',
//   //   '🎮',
//   //   '✈️',
//   //   '💅',
//   // ];
//
//   // List<IconData> icons = [
//   //   Icons.restaurant,
//   //   Icons.shopping_cart,
//   //   Icons.local_cafe,
//   //   Icons.home,
//   //   Icons.flight,
//   //   Icons.event,
//   //   Icons.account_balance,
//   //   Icons.lightbulb,
//   //   Icons.folder,
//   //   Icons.spa,
//   //   Icons.restaurant_menu,
//   //   Icons.apple,
//   //   Icons.local_drink,
//   // ];
//
//   @override
//   Widget build(BuildContext context) {
//     var smiling = [
//       '🍽️',
//       '🚗',
//       '🛒',
//       '💡',
//       '🛍️',
//       '🏠',
//       '🏥',
//       '🎮',
//       '✈️',
//       '💅',
//     ];
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 32,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF79747E),
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ).pa(16),
//             ],
//           ),
//           Row(
//             children: [
//               const Text(
//                 'Pick an icon',
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ).phv(16, 8),
//             ],
//           ),
//           BlockPicker(
//             pickerColor: pickerColor,
//             onColorChanged: (Color color) {
//               setState(() => pickerColor = color);
//             },
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16.0),
//             child: Wrap(
//               spacing: 4,
//               runSpacing: 4,
//               children: [
//                 for (var icon in smiling)
//                   GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         this.icon = icon;
//                       });
//                     },
//                     child: Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: pickerColor.withOpacity(0.2),
//                         border:
//                             this.icon == icon
//                                 ? Border.all(color: pickerColor)
//                                 : null,
//                       ),
//                       child: Text(
//                         icon,
//                         style: Theme.of(context).textTheme.titleMedium,
//                       ).pa(8),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context, {
//                 "icon": icon,
//                 "color": pickerColor.value,
//               });
//             },
//             style: ShadcnStyle.outline(context),
//             child: Text("Save"),
//           ).pa(16),
//         ],
//       ),
//     );
//   }
// }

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
