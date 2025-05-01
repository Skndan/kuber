import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/category/category.viewmodel.dart';

import '../../product/db/schema/category.schema.dart';
import 'category.model.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:29.
class CategoryView extends StatefulWidget {
  const CategoryView({super.key});

  @override
  State<CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends State<CategoryView> {
  List<CategoryModel> data = [
    CategoryModel(id: 1, color: 4294913811, icon: '📚', name: 'Category1'),
    CategoryModel(id: 2, color: 4294913811, icon: '🍟', name: 'Category2'),
    CategoryModel(id: 3, color: 4294913811, icon: '☕', name: 'Category3'),
    CategoryModel(id: 4, color: 4294913811, icon: '🛵', name: 'Category4'),
    CategoryModel(id: 5, color: 4294913811, icon: '🖥️', name: 'Category5'),
  ];

  bool ss = false;

  @override
  Widget build(BuildContext context) {
    return BaseView<CategoryViewModel>(
      onModelReady: (CategoryViewModel model) {
        model.setContext(context);
        model.init();
        model.getCategoryList();
      },
      builder:
          (context, model, child) => Scaffold(
            floatingActionButton:
                !model.isEmpty
                    ? FloatingActionButton(
                      onPressed: () {
                        model.addCategory(null);
                      },
                      child: Icon(Icons.add),
                    )
                    : null,
            body: StreamBuilder<List<Category>>(
              stream: model.getCategory(),
              builder: (context, snapshot) {
                // check the snapshot (hasError, hasData, etc.)
                if (snapshot.hasError) {
                  return const Text("Error");
                } else if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Center(
                    child: const CircularProgressIndicator.adaptive(),
                  ); // adaptive make iOS or android circular progress accordingly
                }

                var data = snapshot.data;

                if (data == null) {
                  return Center(
                    child: EmptyStateWidget(
                      asset: 'assets/image/empty-document.png',
                      title: "No Categories",
                      message: "Add new category to manage your budget",
                      action: ElevatedButton(
                        onPressed: () {
                          model.addCategory(null);
                        },
                        child: Text("Add new"),
                      ).pt(56),
                    ),
                  );
                }

                return data.isEmpty
                    ? Center(
                      child: EmptyStateWidget(
                        asset: 'assets/image/empty-document.png',
                        title: "No Categories",
                        message: "Add new category to manage your budget",
                        action: ElevatedButton(
                          onPressed: () {
                            model.addCategory(null);
                          },
                          child: Text("Add new"),
                        ).pt(56),
                      ),
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Categories(${data.length})',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(
                            letterSpacing: -0.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ).pa(16),
                        Expanded(
                          child: GridView.builder(
                            itemCount: data.length,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.6,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                            itemBuilder: (BuildContext context, int index) {
                              return InkWell(
                                onTap: () {
                                  model.addCategory(data[index]);
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Color(
                                      data[index].color,
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    // border: GradientBoxBorder(
                                    //   gradient: LinearGradient(
                                    //     colors: [
                                    //       Color(data[index].color),
                                    //       Color(data[index].color),
                                    //     ],
                                    //     begin: Alignment.topLeft,
                                    //     end: Alignment.bottomRight,
                                    //   ),
                                    // ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        data[index].icon,
                                        style: context.textTheme.titleLarge,
                                      ),
                                      Text(
                                        data[index].name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.titleMedium
                                            ?.copyWith(
                                              color:
                                                  Theme.of(
                                                    context,
                                                  ).colorScheme.onSurface,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
              },
            ),
          ),
    );
  }
}
