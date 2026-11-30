import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/pages/photo_view_page.dart（依赖 photo_view 包）。
class PhotoViewPage extends StatelessWidget {
  final String? url;
  final String? title;

  const PhotoViewPage({Key? key, this.url, this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(title ?? '', style: const TextStyle(fontSize: 14)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: (url != null && url!.isNotEmpty)
            ? InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Image.network(
                  url!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white24,
                      size: 64),
                ),
              )
            : const Text('暂无图片',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      ),
    );
  }
}
