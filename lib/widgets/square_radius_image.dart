import 'package:flutter/material.dart';
import '../config/config.dart';

/// 对应 package:ttasmr/widgets/square_radius_image.dart。
/// 方形圆角网络图（带占位与错误兜底）。
class SquareRadiusImage extends StatelessWidget {
  final String? url;
  final double size;
  final double radius;

  const SquareRadiusImage({
    Key? key,
    this.url,
    this.size = 58,
    this.radius = 8,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: AppTheme.card,
        child: (url != null && url!.isNotEmpty)
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Image.asset('images/placeholder.jpg', fit: BoxFit.cover),
              )
            : Image.asset('images/placeholder.jpg', fit: BoxFit.cover),
      ),
    );
  }
}
