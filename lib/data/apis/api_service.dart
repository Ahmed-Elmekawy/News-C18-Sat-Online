import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:news/data/apis/articlesResponse/ArticlesResponse.dart';
import 'package:news/data/apis/result.dart';
import 'package:news/data/apis/sources_response/Source.dart';
import 'package:news/data/apis/sources_response/SourcesResponse.dart';
import 'package:news/models/category_model.dart';

class APIService {
  static const String baseUrl = "newsapi.org";
  static const String apiKey = "a3cd551298f1482db33a5621062ca18c";
  static const String sourcesEndPoint = "/v2/top-headlines/sources";
  static const String articlesEndPoint = "/v2/everything";

  Future<Result<List<Source>>> getSources(CategoryModel category) async {
    try {
      Uri url = Uri.https(baseUrl, sourcesEndPoint, {
        'apiKey': apiKey,
        'category': category.id,
      });
      http.Response serverResponse = await http.get(url);
      var json = jsonDecode(serverResponse.body);
      SourcesResponse sourcesResponse = SourcesResponse.fromJson(json);
      if (sourcesResponse.status == 'error') {
        return ServerError(
          code: sourcesResponse.code ?? " ",
          message: sourcesResponse.message ?? "Failed To Get Sources",
        );
      } else {
        return Success(data: sourcesResponse.sources ?? []);
      }
    } catch (exception) {
      if (exception is SocketException) {
        return Error(message: "No Internet connection 😑");
      }
      return Error(message: exception.toString());
    }
  }

  Future<Result<ArticlesResponse>> getArticles({
    Source? source,
    String? searchKey,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      Map<String, dynamic> queryParameters = {
        'apiKey': apiKey,
        'page': page.toString(),
        'pageSize': pageSize.toString(),
        'sources': source?.id,
        'q': searchKey,
      };
      if (queryParameters['sources'] == null && queryParameters['q'] == null) {
        queryParameters['q'] = 'news';
      }

      Uri url = Uri.https(baseUrl, articlesEndPoint, queryParameters);
      http.Response serverResponse = await http.get(url);
      var json = jsonDecode(serverResponse.body);
      ArticlesResponse articlesResponse = ArticlesResponse.fromJson(json);
      if (articlesResponse.status == 'error') {
        return ServerError(
          code: articlesResponse.code ?? "",
          message: articlesResponse.message ?? "Failed To Get Articles",
        );
      } else {
        return Success(data: articlesResponse);
      }
    } catch (exception) {
      if (exception is SocketException) {
        return Error(message: "No Internet connection 😑");
      }
      return Error(message: exception.toString());
    }
  }
}
