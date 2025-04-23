import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart'
    show FormBuilderValidators;
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/style/button.dart';
import 'package:kuber/product/components/ui/color_picker/material_picker.dart';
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
  String iconPicked = '😀';
  Color iconPickedColor = Colors.amber;

  @override
  void initState() {
    iconPickedColor = Color(widget.initialValue?["color"] ?? 0xFFFFB300);
    iconPicked = widget.initialValue?["icon"] ?? '😀';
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
      builder:
          (context, model, child) => Scaffold(
            appBar: AppBar(title: Text('Add Category')),
            body: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Color").pb(4),
                        BlockPicker(
                          pickerColor: iconPickedColor,
                          onColorChanged: (Color color) {
                            setState(() => iconPickedColor = color);
                          },
                        ).pb(16),
                        Text("Icon").pb(4),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (var icon in smiling)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    iconPicked = icon;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: iconPickedColor.withOpacity(0.2),
                                    border:
                                        iconPicked == icon
                                            ? Border.all(color: iconPickedColor)
                                            : null,
                                  ),
                                  child: Text(
                                    icon,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ).pa(8),
                                ),
                              ),
                          ],
                        ).pb(16),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: iconPickedColor.withOpacity(0.2),
                                border: Border.all(color: iconPickedColor),
                              ),
                              child: Text(
                                iconPicked,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(fontSize: 24),
                              ).phv(6, 16),
                            ).pr(8),
                            Expanded(
                              child: FormBuilder(
                                key: widget.formKey,
                                initialValue: widget.initialValue ?? {},
                                child: FieldBuilder(
                                  label: "Category Name",
                                  child: FormBuilderTextField(
                                    name: "name",
                                    decoration: InputDecoration(
                                      hintText: 'Enter category name',
                                    ),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(),
                                    ]),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          style: TextButton.styleFrom(
                            elevation: 0,
                            backgroundColor: context.colors.primaryContainer,
                            foregroundColor: context.colors.onPrimaryContainer,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                            minimumSize: Size(context.width - 32, 48),
                          ),
                          onPressed: () async {
                            if (widget.formKey.currentState
                                    ?.saveAndValidate() ??
                                false) {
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
                              debugPrint(
                                widget.formKey.currentState?.value.toString(),
                              );
                              debugPrint('validation failed');
                            }
                          },
                          child: Text(
                            "Save",
                            style: context.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.colors.onPrimaryContainer,
                            ),
                          ),
                        ).phv(0, 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class IconPicker extends StatefulWidget {
  const IconPicker({super.key});

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  Color pickerColor = const Color(0xffffc100);
  String icon = '😀';
  var smiling = [
    '😀',
    '😃',
    '😄',
    '😁',
    '😆',
    '😅',
    '🤣',
    '😂',
    '🙂',
    '😉',
    '😊',
    '😇',
    '🥰',
    '😍',
    '🤩',
    '😘',
    '😗',
    '☺️',
    '😚',
    '😙',
    '🥲',
    '😏',
  ];

  // List<IconData> icons = [
  //   Icons.restaurant,
  //   Icons.shopping_cart,
  //   Icons.local_cafe,
  //   Icons.home,
  //   Icons.flight,
  //   Icons.event,
  //   Icons.account_balance,
  //   Icons.lightbulb,
  //   Icons.folder,
  //   Icons.spa,
  //   Icons.restaurant_menu,
  //   Icons.apple,
  //   Icons.local_drink,
  // ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF79747E),
                  borderRadius: BorderRadius.circular(2),
                ),
              ).pa(16),
            ],
          ),
          Row(
            children: [
              const Text(
                'Pick an icon',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ).phv(16, 8),
            ],
          ),
          BlockPicker(
            pickerColor: pickerColor,
            onColorChanged: (Color color) {
              setState(() => pickerColor = color);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var icon in smiling)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        this.icon = icon;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: pickerColor.withOpacity(0.2),
                        border:
                            this.icon == icon
                                ? Border.all(color: pickerColor)
                                : null,
                      ),
                      child: Text(
                        icon,
                        style: Theme.of(context).textTheme.titleMedium,
                      ).pa(8),
                    ),
                  ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                "icon": icon,
                "color": pickerColor.value,
              });
            },
            style: ShadcnStyle.outline(context),
            child: Text("Save"),
          ).pa(16),
        ],
      ),
    );
  }
}

var smiling = [
  '😀',
  '😃',
  '😄',
  '😁',
  '😆',
  '😅',
  '🤣',
  '😂',
  '🙂',
  '😉',
  '😊',
  '😇',
  '🥰',
  '😍',
  '🤩',
  '😘',
  '😗',
  '☺️',
  '😚',
  '😙',
  '🥲',
  '😏',
];
// Tongues, Hands & Accessories😋
// 😛
// 😜
// 🤪
// 😝
// 🤑
// 🤗
// 🤭
// 🫢
// 🫣
// 🤫
// 🤔
// 🫡
// 🤤
// 🤠
// 🥳
// 🥸
// 😎
// 🤓
// 🧐
// Neutral & Skeptical🙃
// 🫠
// 🤐
// 🤨
// 😐
// 😑
// 😶
// 🫥
// 😶‍🌫️
// 😒
// 🙄
// 😬
// 😮‍💨
// 🤥
// 🫨
// 🙂‍
// ↔
// ️
// 🙂
// ‍
// ↕
// ️
// Sleepy & Unwell😌
// 😔
// 😪
// 😴
// 🫩
// 😷
// 🤒
// 🤕
// 🤢
// 🤮
// 🤧
// 🥵
// 🥶
// 🥴
// 😵
// 😵
// ‍
// 💫
// 🤯
// 🥱
// Concerned & Negative😕
// 🫤
// 😟
// 🙁
// ☹️
// 😮
// 😯
// 😲
// 😳
// 🥺
// 🥹
// 😦
// 😧
// 😨
// 😰
// 😥
// 😢
// 😭
// 😱
// 😖
// 😣
// 😞
// 😓
// 😩
// 😫
// 😤
// 😡
// 😠
// 🤬
// 👿
// Costume, Creature & Animal
//
// var emo = [
//   '😈',
//   '👿',
//   '💀',
//   '☠️',
//   '💩',
//   '🤡',
//   '👹',
//   '👺',
//   '👻',
//   '👽',
//   '👾',
//   '🤖',
//   '😺',
//   '😸',
//   '😹',
//   '😻',
//   '😼',
//   '😽',
//   '🙀',
//   '😿',
//   '😾',
//   '🙈',
//   '🙉',
//   '🙊'];
