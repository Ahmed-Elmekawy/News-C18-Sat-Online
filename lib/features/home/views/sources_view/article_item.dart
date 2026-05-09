import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:news/core/resources/colors_manager.dart';
import 'package:news/data/apis/articlesResponse/Article.dart';
import 'package:news/features/home/widgets/article_details_bottom_sheet.dart';

class ArticleItem extends StatelessWidget {
  final Article article;

  const ArticleItem({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ArticleDetailsBottomSheet(article: article),
        );
      },
      child: Container(
        padding: REdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: ColorsManager.white, width: 1.w)),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: CachedNetworkImage(
                imageUrl: article.urlToImage ?? '',
                height: 220.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Text(
              article.title ?? '',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(
              height: 10.h,
            ),
            Row(
              children: [
                Expanded(
                    child: Text(
                  article.author ?? '',
                  style: Theme.of(context).textTheme.labelMedium,
                )),
                Text(
                  article.publishedAt?.split('T').first ?? '',
                  style: Theme.of(context).textTheme.labelMedium,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
