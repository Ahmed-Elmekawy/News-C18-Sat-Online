import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:news/core/resources/colors_manager.dart';
import 'package:news/data/apis/api_service.dart';
import 'package:news/data/apis/articlesResponse/Article.dart';
import 'package:news/data/apis/sources_response/Source.dart';
import 'package:news/data/data_sources/articles_api_datasource_impl.dart';
import 'package:news/data/data_sources/sources_api_data_source_impl.dart';
import 'package:news/data/repositories/articles_repo_impl.dart';
import 'package:news/data/repositories/sources_repo_impl.dart';
import 'package:news/features/home/views/sources_view/article_item.dart';
import 'package:news/features/home/views/sources_view/articles_viewModel.dart';
import 'package:news/features/home/views/sources_view/sources_viewmodel.dart';
import 'package:news/models/category_model.dart';
import 'package:provider/provider.dart';

class SourcesView extends StatefulWidget {
  final CategoryModel category;

  const SourcesView({super.key, required this.category});

  @override
  State<SourcesView> createState() => _SourcesViewState();
}

class _SourcesViewState extends State<SourcesView> {
  late SourcesViewModel sourcesViewModel;
  late ArticlesViewModel articlesViewModel;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    fetchData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      articlesViewModel.loadMore();
    }
  }

  void fetchData() async {
    sourcesViewModel = SourcesViewModel(
      sourcesRepository: SourcesRepositoryImpl(
        sourcesDataSource: SourcesApiDataSourceImpl(apiService: APIService()),
      ),
    );
    articlesViewModel = ArticlesViewModel(
      articlesRepository: ArticlesRepositoryImpl(
        articlesDataSource: ArticlesApiDataSourceImpl(apiService: APIService()),
      ),
    );
    await sourcesViewModel.loadSources(widget.category);
    if (sourcesViewModel.state is SourcesSuccess) {
      articlesViewModel.loadArticles(
        source: (sourcesViewModel.state as SourcesSuccess).sources[0],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => sourcesViewModel),
        ChangeNotifierProvider(create: (context) => articlesViewModel),
      ],
      child: Column(
        children: [
          Consumer<SourcesViewModel>(
            builder: (context, viewModel, _) {
              var state = viewModel.state;
              switch (state) {
                case SourcesInitial():
                  return const SizedBox.shrink();
                case SourcesLoading():
                  return const Center(child: CircularProgressIndicator());
                case SourcesSuccess():
                  List<Source> sources = state.sources;
                  return DefaultTabController(
                    length: sources.length,
                    child: TabBar(
                      onTap: (index) {
                        articlesViewModel.loadArticles(source: sources[index]);
                      },
                      tabAlignment: TabAlignment.start,
                      dividerColor: Colors.transparent,
                      indicatorColor: ColorsManager.white,
                      isScrollable: true,
                      labelStyle: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorsManager.white,
                      ),
                      unselectedLabelStyle: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: ColorsManager.white,
                      ),
                      tabs: sources
                          .map((source) => Tab(text: source.name))
                          .toList(),
                    ),
                  );
                case SourcesError():
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                default:
                  return const SizedBox.shrink();
              }
            },
          ),
          Expanded(
            child: Consumer<ArticlesViewModel>(
              builder: (_, viewModel, __) {
                var state = viewModel.state;

                if (state is ArticlesLoading && viewModel.articles.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ArticlesError &&
                    viewModel.articles.isEmpty) {
                  return Center(child: Text(state.message));
                }

                List<Article> articles = viewModel.articles;
                if (articles.isEmpty) {
                  return const Center(
                    child: Text("No articles found",
                        style: TextStyle(color: Colors.white)),
                  );
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: REdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    if (index < articles.length) {
                      return ArticleItem(article: articles[index]);
                    } else {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                  },
                  separatorBuilder: (context, index) => SizedBox(height: 16.h),
                  itemCount: articles.length + (viewModel.hasMore ? 1 : 0),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
