import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:skillconnect/config/app_config.dart';

class NgrokCachedImage extends StatefulWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function()? placeholder;
  final Widget Function()? errorWidget;

  const NgrokCachedImage({
    super.key,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<NgrokCachedImage> createState() => _NgrokCachedImageState();
}

class _NgrokCachedImageState extends State<NgrokCachedImage> {
  static final Map<String, Uint8List> _cache = {};
  static const Set<String> _loading = {};

  Uint8List? _bytes;
  bool _hasError = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(NgrokCachedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _hasError = false;
      _bytes = null;
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    final url = widget.imageUrl;
    if (url == null || url.isEmpty) {
      setState(() => _hasError = true);
      return;
    }

    if (_cache.containsKey(url)) {
      setState(() {
        _bytes = _cache[url];
        _isLoading = false;
      });
      return;
    }

    if (_loading.contains(url)) return;
    _loading.add(url);

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse(url);
      final response = await http
          .get(
            uri,
            headers: {
              'ngrok-skip-browser-warning': 'true',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 &&
          response.headers['content-type']?.startsWith('image/') == true) {
        _cache[url] = response.bodyBytes;
        if (mounted) {
          setState(() {
            _bytes = response.bodyBytes;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _hasError = true);
      }
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    } finally {
      _loading.remove(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return widget.placeholder != null
          ? widget.placeholder!()
          : Container(color: const Color(0xFFE5E7EB));
    }

    if (_hasError || _bytes == null) {
      return widget.errorWidget != null
          ? widget.errorWidget!()
          : Container(color: const Color(0xFFEEF0FF));
    }

    return Image.memory(
      _bytes!,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (_, __, ___) =>
          widget.errorWidget != null ? widget.errorWidget!() : const SizedBox.shrink(),
    );
  }
}

class CachedImageWidget extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function()? placeholder;
  final Widget Function()? errorWidget;

  const CachedImageWidget({
    super.key,
    this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  String? _resolveUrl() {
    if (imagePath == null || imagePath!.isEmpty) return null;
    if (imagePath!.startsWith('http')) {
      final uri = Uri.tryParse(imagePath!);
      if (uri != null &&
          (uri.host == 'localhost' ||
              uri.host == '127.0.0.1' ||
              uri.host == '10.0.2.2' ||
              RegExp(r'^192\.168\.\d+\.\d+$').hasMatch(uri.host))) {
        final originalBase = '${uri.scheme}://${uri.authority}';
        return imagePath!.replaceFirst(originalBase, AppConfig.baseUrl);
      }
      return imagePath;
    }
    return '${AppConfig.storageUrl}/$imagePath';
  }

  @override
  Widget build(BuildContext context) {
    final url = _resolveUrl();
    if (url == null) {
      return errorWidget != null ? errorWidget!() : const SizedBox.shrink();
    }
    return NgrokCachedImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: placeholder,
      errorWidget: errorWidget,
    );
  }
}
