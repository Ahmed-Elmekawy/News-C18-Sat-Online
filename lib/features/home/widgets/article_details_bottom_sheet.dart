import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:news/core/resources/colors_manager.dart';
import 'package:news/data/apis/articlesResponse/Article.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleDetailsBottomSheet extends StatelessWidget {
  final Article article;

  const ArticleDetailsBottomSheet({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: REdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: CachedNetworkImage(
              imageUrl: article.urlToImage ?? '',
              height: 200.h,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  article.source?.name ?? '',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              Text(
                article.publishedAt?.split('T').first ?? '',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            article.title ?? '',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: ColorsManager.black),
          ),
          SizedBox(height: 8.h),
          Text(
            article.content ?? article.description ?? '',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: ColorsManager.black),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () async {
              final url = Uri.parse(article.url ?? '');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsManager.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: REdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'View Full Article',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}
