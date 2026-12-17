import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

const Map<String, String> _defaultImageHeaders = <String, String>{
  'User-Agent':
      'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
  'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
};

/// Renders a cached network image on mobile and desktop platforms.
Widget buildNetworkProductImage({
  required String imageUrl,
  required BoxFit fit,
  required double width,
  required double height,
  required WidgetBuilder placeholder,
  required WidgetBuilder errorWidget,
}) {
  return CachedNetworkImage(
    key: ValueKey<String>(imageUrl),
    imageUrl: imageUrl,
    fit: fit,
    width: width,
    height: height,
    httpHeaders: _defaultImageHeaders,
    placeholder: (context, _) => placeholder(context),
    errorWidget: (context, url, error) {
      debugPrint('ProductImage failed to load ($url): $error');
      return errorWidget(context);
    },
  );
}
