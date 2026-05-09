import 'package:news/base_viewModel.dart';
import 'package:news/data/apis/articlesResponse/Article.dart';
import 'package:news/data/apis/articlesResponse/ArticlesResponse.dart';
import 'package:news/data/apis/result.dart';
import 'package:news/data/apis/sources_response/Source.dart';
import 'package:news/data/repositories/articles_repository.dart';

class ArticlesViewModel extends BaseViewMode<ArticlesState> {
  ArticlesRepository articlesRepository;
  ArticlesViewModel({required this.articlesRepository});

  List<Article> articles = [];
  int currentPage = 1;
  bool isFetchingMore = false;
  bool hasMore = true;
  Source? currentSource;
  String? currentSearchKey;

  Future<void> loadArticles({Source? source, String? searchKey}) async {
    currentSource = source;
    currentSearchKey = searchKey;
    emit(ArticlesLoading());
    var result = await articlesRepository.getArticles(source,
        searchKey: searchKey, page: currentPage);

    switch (result) {
      case Success<ArticlesResponse>():
        {
          articles = result.data.articles ?? [];
          if (articles.isEmpty || articles.length >= (result.data.totalResults ?? 0)) {
            hasMore = false;
          }
          emit(ArticlesSuccess(articles: articles));
        }
      case ServerError():
        {
          emit(ArticlesError(message: result.message));
        }
      case Error():
        {
          emit(ArticlesError(message: result.message));
        }
      case Success<dynamic>():
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  Future<void> loadMore() async {
    if (isFetchingMore || !hasMore) return;

    isFetchingMore = true;
    currentPage++;
    var result = await articlesRepository.getArticles(currentSource,
        searchKey: currentSearchKey, page: currentPage);

    switch (result) {
      case Success<ArticlesResponse>():
        {
          List<Article> newArticles = result.data.articles ?? [];
          if (newArticles.isEmpty) {
            hasMore = false;
          } else {
            articles.addAll(newArticles);
            if (articles.length >= (result.data.totalResults ?? 0)) {
               hasMore = false;
            }
            emit(ArticlesSuccess(articles: List.from(articles)));
          }
        }
      default:
        hasMore = false;
    }
    isFetchingMore = false;
  }
}

sealed class ArticlesState {}
class ArticlesInitial extends ArticlesState {}
class ArticlesSuccess extends ArticlesState {
  final List<Article> articles;
  ArticlesSuccess({required this.articles});
}
class ArticlesLoading extends ArticlesState {}
class ArticlesError extends ArticlesState {
  final String message;
  ArticlesError({required this.message});
}
