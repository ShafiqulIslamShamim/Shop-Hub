/// Platform-aware network image renderer for [ProductImage].
///
/// On web, uses an HTML `<img>` element via `HtmlElementView` so external image
/// hosts (such as ImgBB or Google Drive) are not blocked by CanvasKit's CORS
/// `fetch` restrictions. On mobile/desktop platforms, uses `CachedNetworkImage`.
export 'product_image_io.dart'
    if (dart.library.js_interop) 'product_image_web.dart';
