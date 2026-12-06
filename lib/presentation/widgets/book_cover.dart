import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/book.dart';

/// Обложка книги из сети (с кэшем) и заглушкой при загрузке или ошибке.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width = 56,
    this.size = 'M',
  });

  final Book book;
  final double width;

  /// Размер изображения Open Library: S, M или L.
  final String size;

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl(size);
    final height = width * 1.5;
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book_outlined,
        color: scheme.outline,
        size: width * 0.45,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null
          ? placeholder
          // Неделя 10: cached_network_image — обложка скачивается один раз
          // и дальше берётся из кэша на диске (и в памяти), в том числе
          // без интернета. Раньше Image.network грузил её при каждом показе.
          : CachedNetworkImage(
              imageUrl: url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              // Декодируем картинку под размер на экране — экономия памяти.
              memCacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
