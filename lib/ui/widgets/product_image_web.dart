import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

@JS()
extension type _HtmlImgElement(JSObject _) implements JSObject {
  external set src(String value);
  external set alt(String value);
  external set referrerPolicy(String value);
  external set draggable(bool value);
  external set onload(JSFunction? value);
  external set onerror(JSFunction? value);
  external _CssStyleDeclaration get style;
}

@JS()
extension type _CssStyleDeclaration(JSObject _) implements JSObject {
  external set width(String value);
  external set height(String value);
  external set display(String value);
  external set objectFit(String value);
  external set pointerEvents(String value);
  external set userSelect(String value);
  external set opacity(String value);
}

/// Renders an online image on Flutter Web using a native HTML `<img>` element
/// so hosts without CORS headers (e.g. ImgBB) still display reliably.
Widget buildNetworkProductImage({
  required String imageUrl,
  required BoxFit fit,
  required double width,
  required double height,
  required WidgetBuilder placeholder,
  required WidgetBuilder errorWidget,
}) {
  return _WebNetworkImage(
    key: ValueKey<String>('$imageUrl|${fit.name}'),
    imageUrl: imageUrl,
    fit: fit,
    width: width,
    height: height,
    placeholder: placeholder,
    errorWidget: errorWidget,
  );
}

class _WebNetworkImage extends StatefulWidget {
  const _WebNetworkImage({
    super.key,
    required this.imageUrl,
    required this.fit,
    required this.width,
    required this.height,
    required this.placeholder,
    required this.errorWidget,
  });

  final String imageUrl;
  final BoxFit fit;
  final double width;
  final double height;
  final WidgetBuilder placeholder;
  final WidgetBuilder errorWidget;

  @override
  State<_WebNetworkImage> createState() => _WebNetworkImageState();
}

class _WebNetworkImageState extends State<_WebNetworkImage> {
  bool _loaded = false;
  bool _hasError = false;

  String _cssObjectFit(BoxFit fit) => switch (fit) {
    BoxFit.contain => 'contain',
    BoxFit.fill => 'fill',
    BoxFit.fitWidth || BoxFit.fitHeight || BoxFit.scaleDown => 'scale-down',
    BoxFit.none => 'none',
    BoxFit.cover => 'cover',
  };

  void _configureElement(Object element) {
    final img = element as _HtmlImgElement;
    img.alt = '';
    img.draggable = false;
    img.referrerPolicy = 'no-referrer';
    img.style
      ..width = '100%'
      ..height = '100%'
      ..display = 'block'
      ..objectFit = _cssObjectFit(widget.fit)
      ..pointerEvents = 'none'
      ..userSelect = 'none'
      ..opacity = _loaded ? '1' : '0';

    img.onload = ((JSAny? _) {
      img.style.opacity = '1';
      if (mounted && !_loaded) {
        setState(() => _loaded = true);
      }
    }).toJS;

    img.onerror = ((JSAny? _) {
      debugPrint('ProductImage (web) failed to load: ${widget.imageUrl}');
      if (mounted && !_hasError) {
        setState(() => _hasError = true);
      }
    }).toJS;

    img.src = widget.imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return widget.errorWidget(context);
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (!_loaded) widget.placeholder(context) else const SizedBox.shrink(),
          IgnorePointer(
            child: HtmlElementView.fromTagName(
              key: ValueKey<String>(
                'img|${widget.imageUrl}|${widget.fit.name}',
              ),
              tagName: 'img',
              onElementCreated: _configureElement,
            ),
          ),
        ],
      ),
    );
  }
}
