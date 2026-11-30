import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Liquid Glass（液态玻璃）材质近似实现。
///
/// iOS 26 起 Apple 引入 Liquid Glass 设计语言：半透明、背景折射、
/// 边缘高光、可随内容变化的玻璃层。Flutter 尚无对应控件，
/// 这里用三层合成近似：
///   1) 外层渐变描边（模拟玻璃边缘的菲涅尔反射）
///   2) BackdropFilter 高斯模糊（模拟背景折射）
///   3) 内层对角渐变叠加（模拟高光与体积感）
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    Key? key,
    required this.child,
    this.blur = 26,
    this.radius = 24,
    this.tint,
    this.tintOpacity = 0.10,
    this.padding,
    this.borderWidth = 1.2,
    this.showHighlight = true,
    this.glowColor,
    this.elevate = true,
  }) : super(key: key);

  final Widget child;
  final double blur;
  final double radius;
  final Color? tint;
  final double tintOpacity;
  final EdgeInsetsGeometry? padding;
  final double borderWidth;
  final bool showHighlight;
  final Color? glowColor;
  final bool elevate;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final br = BorderRadius.circular(radius);
    final inner = BorderRadius.circular((radius - borderWidth).clamp(0.0, radius));

    // 底色（玻璃本体）
    final baseTint = (tint ?? (isDark ? Colors.black : Colors.white))
        .withOpacity(tintOpacity);

    // 高光色
    final hl = glowColor ?? Colors.white;
    final h1 = hl.withOpacity(isDark ? 0.10 : 0.34);
    final h2 = hl.withOpacity(isDark ? 0.02 : 0.10);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: elevate
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.38 : 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                  spreadRadius: -6,
                ),
              ]
            : null,
        // 玻璃边缘：左上亮、右下暗，模拟菲涅尔反射
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(isDark ? 0.38 : 0.90),
            Colors.white.withOpacity(isDark ? 0.06 : 0.45),
            Colors.white.withOpacity(isDark ? 0.16 : 0.70),
          ],
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(borderWidth),
        child: ClipRRect(
          borderRadius: inner,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: inner,
                // 注意：BoxDecoration 的 color 与 gradient 不能同时设置
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: showHighlight
                      ? [Color.alphaBlend(h1, baseTint), Color.alphaBlend(h2, baseTint)]
                      : [baseTint, baseTint],
                ),
              ),
              child: padding == null
                  ? child
                  : Padding(padding: padding!, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// 圆形玻璃按钮（播放/暂停等）。
class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    Key? key,
    required this.child,
    this.size = 66,
    this.onTap,
    this.accent,
    this.tintOpacity = 0.12,
  }) : super(key: key);

  final Widget child;
  final double size;
  final VoidCallback? onTap;
  final Color? accent;
  final double tintOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = (accent ?? (isDark ? Colors.black : Colors.white))
        .withOpacity(tintOpacity);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (accent ?? Colors.black).withOpacity(accent != null ? 0.45 : 0.20),
                blurRadius: accent != null ? 26 : 16,
                spreadRadius: accent != null ? 2 : 0,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(isDark ? 0.55 : 0.95),
                Colors.white.withOpacity(isDark ? 0.10 : 0.50),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(1.4),
            child: ClipOval(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.alphaBlend(
                          Colors.white.withOpacity(accent != null ? 0.28 : 0.16),
                          base,
                        ),
                        base,
                      ],
                    ),
                  ),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 胶囊玻璃标签（音质、分类 chip）。
class GlassPill extends StatelessWidget {
  const GlassPill({
    Key? key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.accent,
  }) : super(key: key);

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final ac = accent ?? const Color(0xFFEF8FA6);
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlass(
        radius: 999,
        blur: 14,
        borderWidth: 1,
        elevate: false,
        tintOpacity: selected ? 0.0 : 0.10,
        tint: selected ? ac : null,
        glowColor: selected ? ac : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF9A9AA2),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// 玻璃底栏（底部导航）。内容自绘，避免 BottomNavigationBar 的固定高度限制。
class GlassBottomBar extends StatelessWidget {
  const GlassBottomBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  }) : super(key: key);

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassBottomBarItem> items;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 14),
      child: LiquidGlass(
        radius: 28,
        blur: 30,
        tintOpacity: 0.06,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final active = i == currentIndex;
            final item = items[i];
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: active
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              item.accent.withOpacity(0.34),
                              item.accent.withOpacity(0.14),
                            ],
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? item.activeIcon : item.icon,
                        size: 21,
                        color: active
                            ? item.accent
                            : const Color(0xFF9A9AA2),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10,
                          color:
                              active ? item.accent : const Color(0xFF9A9AA2),
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class GlassBottomBarItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Color accent;

  const GlassBottomBarItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.accent = const Color(0xFFEF8FA6),
  });
}
