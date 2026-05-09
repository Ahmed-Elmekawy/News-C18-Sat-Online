import 'package:news/data/apis/api_service.dart';
import 'package:news/data/apis/result.dart';
import 'package:news/data/apis/sources_response/Source.dart';
import 'package:news/data/data_sources/articles_data_source.dart';

import '../apis/articlesResponse/ArticlesResponse.dart';

class ArticlesApiDataSourceImpl implements ArticlesDataSource {
  APIService apiService;
  ArticlesApiDataSourceImpl({required this.apiService});
  @override
  Future<Result<ArticlesResponse>> getArticles(Source? source,
      {String? searchKey, int page = 1, int pageSize = 20}) {
    return apiService.getArticles(
        source: source, searchKey: searchKey, page: page, pageSize: pageSize);
  }
}
