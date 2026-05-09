import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:news/features/home/views/categories_view/category_item.dart';
import 'package:news/models/category_model.dart';

class CategoriesView extends StatelessWidget {
  final void Function(CategoryModel) onCategoryItemClicked;

  const CategoriesView({super.key, required this.onCategoryItemClicked});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: REdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          Text(
            "Good Morning\nHere is Some News For You",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  height: 1.2,
                ),
          ),
          SizedBox(height: 24.h),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(bottom: 24.h),
              itemBuilder: (_, index) => InkWell(
                onTap: () {
                  onCategoryItemClicked(CategoryModel.categories[index]);
                },
                child: CategoryItem(category: CategoryModel.categories[index]),
              ),
              separatorBuilder: (_, index) => SizedBox(height: 16.h),
              itemCount: CategoryModel.categories.length,
            ),
          ),
        ],
      ),
    );
  }
}
