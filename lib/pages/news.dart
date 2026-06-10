import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:currensee/models/articleModal.dart';
import 'package:currensee/models/slidermodal.dart';
import 'package:currensee/pages/news_detail.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/services/news_api_service.dart';
import 'package:currensee/widgets/customText.dart';
import 'package:flutter/material.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  List<SliderModal> topNewsData = [];
  List<ArticlesModal> articles = [];
  bool _loading = true;
  bool _error = false;
  int _carouselIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _loading = true;
      _error = false;
    });

    try {
      final News newsClass = News();
      await newsClass.getNews();

      final all = newsClass.news;
      // Defensive: ensure non-null list
      final safeList = all ?? [];

      // Top 4 for slider
      final top = safeList.take(4).toList();
      topNewsData = top
          .map((article) => SliderModal(
        title: article.title,
        author: article.publishedAt,
        urlToImage: article.urlToImage,
        url: article.url,
      ))
          .toList();

      // Remaining for list
      articles = safeList.skip(4).toList();

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.tryParse(raw);
      if (dt == null) return raw;
      // Simple readable format: Mon, 01 Jan 2024
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  Widget _buildTopCarousel(BuildContext context) {
    if (topNewsData.isEmpty) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.30,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text('No top news available')),
      );
    }

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: topNewsData.length,
          itemBuilder: (context, index, realIdx) {
            final data = topNewsData[index];
            final imageUrl = data.urlToImage;
            return InkWell(
              onTap: () {
                if (data.url != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewsDetail(blogUrl: data.url.toString()),
                    ),
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.grey.shade100,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 6))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (imageUrl != null && imageUrl.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (ctx, url) => Container(
                            color: Colors.grey.shade300,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (ctx, url, err) => Container(
                            color: Colors.grey.shade300,
                            child: const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                          ),
                        )
                      else
                        Container(
                          color: Colors.grey.shade300,
                          child: const Center(child: Icon(Icons.article_outlined, size: 48, color: Colors.grey)),
                        ),
                      // Gradient overlay and text
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.black.withOpacity(0.65), Colors.black.withOpacity(0.15)],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                data.title ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _formatDate(data.author),
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: MediaQuery.of(context).size.height * 0.30,
            enlargeCenterPage: true,
            enableInfiniteScroll: true,
            autoPlay: true,
            viewportFraction: 0.86,
            onPageChanged: (index, reason) => setState(() => _carouselIndex = index),
          ),
        ),
        const SizedBox(height: 8),
        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(topNewsData.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _carouselIndex == i ? 18 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _carouselIndex == i ? const Color(0xff0f2a8a) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildArticleCard(BuildContext context, ArticlesModal article) {
    final imageUrl = article.urlToImage;
    return InkWell(
      onTap: () {
        if (article.url != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => NewsDetail(blogUrl: article.url.toString())));
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        height: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.40,
                height: double.infinity,
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (ctx, url) => Container(color: Colors.grey.shade200, child: const Center(child: CircularProgressIndicator())),
                  errorWidget: (ctx, url, err) => Container(color: Colors.grey.shade200, child: const Center(child: Icon(Icons.broken_image))),
                )
                    : Container(
                  color: Colors.grey.shade200,
                  child: const Center(child: Icon(Icons.article_outlined, size: 36, color: Colors.grey)),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        article.description ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(article.publishedAt),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              const Text('Failed to load news', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('Please check your connection and try again', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchNews,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0f2a8a)),
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchNews,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MyText(_formatDate(DateTime.now().toIso8601String()).toUpperCase(), Colors.grey, 12),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Top News', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          _buildTopCarousel(context),
          const SizedBox(height: 20),
          const Text('Latest', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...articles.map((a) => _buildArticleCard(context, a)).toList(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff0f2a8a),
        title: MyText('News', Colors.white, 18),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          const InternetConnection(),
          _buildBody(context),
        ],
      ),
    );
  }
}
