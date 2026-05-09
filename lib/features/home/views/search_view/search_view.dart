import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:news/core/resources/colors_manager.dart';
import 'package:news/data/apis/api_service.dart';
import 'package:news/data/data_sources/articles_api_datasource_impl.dart';
import 'package:news/data/repositories/articles_repo_impl.dart';
import 'package:news/features/home/views/sources_view/article_item.dart';
import 'package:news/features/home/views/sources_view/articles_viewModel.dart';
import 'package:provider/provider.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();
  late ArticlesViewModel viewModel;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    viewModel = ArticlesViewModel(
      articlesRepository: ArticlesRepositoryImpl(
        articlesDataSource: ArticlesApiDataSourceImpl(apiService: APIService()),
      ),
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      viewModel.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          style: const TextStyle(color: ColorsManager.white),
          cursorColor: ColorsManager.white,
          decoration: InputDecoration(
            hintText: "Search articles...",
            hintStyle: const TextStyle(color: ColorsManager.grey),
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.search, color: ColorsManager.white),
              onPressed: () {
                viewModel.loadArticles(searchKey: _searchController.text);
              },
            ),
          ),
          onSubmitted: (value) {
            viewModel.loadArticles(searchKey: value);
          },
        ),
      ),
      body: ChangeNotifierProvider(
        create: (context) => viewModel,
        child: Consumer<ArticlesViewModel>(
          builder: (context, viewModel, child) {
            var state = viewModel.state;

            if (state is ArticlesLoading && viewModel.articles.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ArticlesError && viewModel.articles.isEmpty) {
              return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
            }

            if (viewModel.articles.isEmpty) {
              return const Center(child: Text("Start searching for news", style: TextStyle(color: Colors.white)));
            }

            return ListView.separated(
              controller: _scrollController,
              padding: REdgeInsets.all(16),
              itemBuilder: (context, index) {
                if (index < viewModel.articles.length) {
                  return ArticleItem(article: viewModel.articles[index]);
                } else {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
              separatorBuilder: (context, index) => SizedBox(height: 16.h),
              itemCount: viewModel.articles.length + (viewModel.hasMore ? 1 : 0),
            );
          },
        ),
      ),
    );
  }
}
