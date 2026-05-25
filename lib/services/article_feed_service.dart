import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:xml/xml.dart';

class FeedSource {
  final String name;
  final String category;
  final String url;

  const FeedSource({
    required this.name,
    required this.category,
    required this.url,
  });
}

class FeedArticle {
  final String title;
  final String source;
  final String category;
  final String link;
  final String summary;
  final String? imageUrl;
  final DateTime? publishedAt;

  const FeedArticle({
    required this.title,
    required this.source,
    required this.category,
    required this.link,
    required this.summary,
    required this.imageUrl,
    required this.publishedAt,
  });
}

class ArticleFeedService {
  static const feeds = [
    FeedSource(
      name: 'Mindful.org',
      category: 'Mindfulness',
      url: 'https://www.mindful.org/feed/',
    ),
    FeedSource(
      name: 'MedlinePlus',
      category: 'Mental Health',
      url: 'https://medlineplus.gov/feeds/topics/mentalhealth.xml',
    ),
    FeedSource(
      name: 'MedlinePlus',
      category: 'Stress',
      url: 'https://medlineplus.gov/feeds/topics/stress.xml',
    ),
  ];

  const ArticleFeedService._();

  static Future<List<FeedArticle>> fetchArticles() async {
    final feedResults = await Future.wait(feeds.map(_fetchFeed));
    final articlesByLink = <String, FeedArticle>{};

    for (final articles in feedResults) {
      for (final article in articles) {
        articlesByLink.putIfAbsent(article.link, () => article);
      }
    }

    final articles = articlesByLink.values.toList()
      ..sort((a, b) {
        final left = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });

    return articles.take(30).toList();
  }

  static Future<List<FeedArticle>> _fetchFeed(FeedSource source) async {
    try {
      final response = await http
          .get(Uri.parse(source.url))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }

      final document = XmlDocument.parse(response.body);
      return document
          .findAllElements('item')
          .map((item) => _parseRssItem(item, source))
          .whereType<FeedArticle>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static FeedArticle? _parseRssItem(XmlElement item, FeedSource source) {
    final title = _textFor(item, 'title');
    final link = _textFor(item, 'link');

    if (title.isEmpty || link.isEmpty) {
      return null;
    }

    final summary = _cleanText(
      _textFor(item, 'description').isNotEmpty
          ? _textFor(item, 'description')
          : _textForLocalName(item, 'encoded'),
    );

    return FeedArticle(
      title: _cleanText(title),
      source: source.name,
      category: _categoryFor(item, source),
      link: link,
      summary: summary.isEmpty
          ? 'Open the full article to read more from ${source.name}.'
          : summary,
      imageUrl: _imageUrlFor(item),
      publishedAt:
          DateTime.tryParse(_textFor(item, 'pubDate')) ??
          _tryParseHttpDate(_textFor(item, 'pubDate')),
    );
  }

  static String _categoryFor(XmlElement item, FeedSource source) {
    final itemCategory = _textFor(item, 'category');
    if (itemCategory.isEmpty) {
      return source.category;
    }

    return _cleanText(itemCategory);
  }

  static String _textFor(XmlElement element, String name) {
    return element.getElement(name)?.innerText.trim() ?? '';
  }

  static String _textForLocalName(XmlElement element, String localName) {
    for (final child in element.children.whereType<XmlElement>()) {
      if (child.name.local == localName) {
        return child.innerText.trim();
      }
    }
    return '';
  }

  static String? _imageUrlFor(XmlElement item) {
    for (final child in item.children.whereType<XmlElement>()) {
      if (child.name.local == 'content' || child.name.local == 'thumbnail') {
        final url = child.getAttribute('url');
        if (url != null && url.isNotEmpty) {
          return url;
        }
      }

      if (child.name.local == 'enclosure') {
        final type = child.getAttribute('type') ?? '';
        final url = child.getAttribute('url');
        if (type.startsWith('image/') && url != null && url.isNotEmpty) {
          return url;
        }
      }
    }

    final encodedContent = _textForLocalName(item, 'encoded');
    final description = _textFor(item, 'description');
    final imageMatch = RegExp(
      '<img[^>]+src=["\\\']([^"\\\']+)["\\\']',
    ).firstMatch(encodedContent.isNotEmpty ? encodedContent : description);

    return imageMatch?.group(1);
  }

  static DateTime? _tryParseHttpDate(String value) {
    try {
      return parseHttpDate(value);
    } catch (_) {
      return null;
    }
  }

  static String _cleanText(String value) {
    return value
        .replaceAll(RegExp('<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&hellip;', '...')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
