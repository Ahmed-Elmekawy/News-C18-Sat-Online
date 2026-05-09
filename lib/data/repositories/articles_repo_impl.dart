import 'package:news/data/apis/result.dart';
import 'package:news/data/apis/sources_response/Source.dart';
import 'package:news/data/data_sources/articles_data_source.dart';
import 'package:news/data/repositories/articles_repository.dart';

import '../apis/articlesResponse/ArticlesResponse.dart';

class ArticlesRepositoryImpl implements ArticlesRepository {
  ArticlesDataSource articlesDataSource;
  ArticlesRepositoryImpl({required this.articlesDataSource});
  @override
  Future<Result<ArticlesResponse>> getArticles(Source? source,
      {String? searchKey, int page = 1, int pageSize = 20}) {
    return articlesDataSource.getArticles(source,
        searchKey: searchKey);
  }
}
