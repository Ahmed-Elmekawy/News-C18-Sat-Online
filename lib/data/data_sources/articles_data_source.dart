import 'package:news/data/apis/articlesResponse/ArticlesResponse.dart';
import 'package:news/data/apis/result.dart';
import 'package:news/data/apis/sources_response/Source.dart';

abstract class ArticlesDataSource {
  Future<Result<ArticlesResponse>> getArticles(Source? source,
      {String? searchKey, int page = 1, int pageSize = 20});
}
