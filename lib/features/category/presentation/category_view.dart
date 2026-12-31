import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/empty_state.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:29.
class CategoryView extends StatefulWidget {
  const CategoryView({super.key});

  @override
  State<CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends BaseState<CategoryView, CategoryViewModel> {
  @override
  void initState() {
    super.initState();
    model.loadCategories.execute();
  }

  Future<void> _openForm(Category? category) async {
    await context.push(Routes.categoryForm, extra: category);
    if (mounted) await model.loadCategories.execute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton:
          !model.isEmpty
              ? FloatingActionButton(
                onPressed: () {
                  _openForm(null);
                },
                child: Icon(Icons.add),
              )
              : null,
      body: StreamBuilder<List<Category>>(
        stream: model.categories,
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
                    _openForm(null);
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
                  _openForm(null);
                },
                child: Text("Add new"),
              ).pt(56),
            ),
          )
              : PageScaffold(title: "Categories(${data.length})", child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text(
              //   'Categories(${data.length})',
              //   style: Theme.of(
              //     context,
              //   ).textTheme.headlineMedium?.copyWith(
              //     letterSpacing: -0.8,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ).pa(16),
              Expanded(
                child: GridView.builder(
                  itemCount: data.length,
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 80),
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
                        _openForm(data[index]);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Color(
                            data[index].color,
                          ).withValues(alpha: 0.2),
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
          ));
        },
      ),
    );
  }
}
