import 'package:flutter/material.dart';
import 'package:news/features/home/views/categories_view/categories_view.dart';
import 'package:news/features/home/views/search_view/search_view.dart';
import 'package:news/features/home/views/sources_view/sources_view.dart';
import 'package:news/features/home/widgets/custom_drawer.dart';
import 'package:news/models/category_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Widget view;
  String title = "Home";

  @override
  void initState() {
    super.initState();
    view = CategoriesView(onCategoryItemClicked: onCategoryItemClicked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchView()),
              );
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      drawer: CustomDrawer(goToHome: goToHome),
      body: view,
    );
  }

  void onCategoryItemClicked(CategoryModel category) {
    title = category.name;
    view = SourcesView(
      category: category,
      key: ValueKey(category.id),
    );
    setState(() {});
  }

  void goToHome() {
    title = "Home";
    view = CategoriesView(onCategoryItemClicked: onCategoryItemClicked);
    setState(() {});
    Navigator.pop(context);
  }
}
