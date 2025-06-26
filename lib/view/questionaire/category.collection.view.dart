import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/view/questionaire/yay.view.dart';

class CategoryCollectionView extends StatefulWidget {
  final List<Category> categories;
  final String persona;

  const CategoryCollectionView({
    super.key,
    required this.categories,
    required this.persona,
  });

  @override
  State<CategoryCollectionView> createState() => _CategoryCollectionViewState();
}

class _CategoryCollectionViewState extends State<CategoryCollectionView> {
  List<Category> selectedCategories = [];

  Future submit() async {
    int uid = LocalManager.instance.getInt(Pref.uid);
    var user = await db.user.get(uid);

    await db.isar.writeTxn(() async {
      for (var category in selectedCategories) {
        category.user.value = user;
        await db.category.put(category);
        await category.user.save();
      }
    });

    if (!mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => YayView(persona: widget.persona)),
    );
  }

  Future selectCategory(category) async {
    setState(() {
      if (selectedCategories.contains(category)) {
        selectedCategories.remove(category);
      } else {
        selectedCategories.add(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Please select the categories')),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.secondaryContainer,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("We have curated the categories for you!", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),),
            ElevatedButton(
              onPressed:
                  selectedCategories.length < 6
                      ? null
                      : () {
                        submit();
                      },
              child: Text(selectedCategories.length < 6 ? "Select atleast (6)" : "Let's Go!"),
            ),
          ].divide(Spacing.vertical(8)),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: 1.0,
            backgroundColor: Colors.grey.shade300,
            color: Theme.of(context).colorScheme.primaryContainer,
          ).pb(16),
          Expanded(
            child: GridView.builder(
              itemCount: widget.categories.length,
              padding: EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (BuildContext context, int index) {
                Category c = widget.categories[index];
                final selected = selectedCategories.contains(c);
                return InkWell(
                  onTap: () {
                    selectCategory(c);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(c.color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          selected
                              ? Border.all(color: Color(c.color), width: 2)
                              : null,
                    ),
                    duration: 200.ms,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(c.icon, style: context.textTheme.titleLarge),
                        Text(
                          c.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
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
      ),
    );
  }
}
