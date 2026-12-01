import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// 控制层液态玻璃（shader 版）。
///
/// 正确用法：玻璃控件浮在内容之上（Tab 栏 / 播放条 / 工具栏），
/// 它折射的是**正下方那一块内容**。
///
/// 实现：
///   1. 用 `RepaintBoundary` 把整个内容区截成一张 `ui.Image`
///   2. shader 采样时，用控件在屏幕上的位置 (offsetX, offsetY) 去那张图里取对应的区域
///   3. SDF 梯度偏移产生边缘透镜折射
///
/// 与 [LiquidGlassShader] 的区别：这个版本显式传入控件屏幕坐标，
/// 避免全屏纹理与自身画布坐标系错位。
class ControlGlass extends StatefulWidget {
  const ControlGlass({
    Key? key,
    required this.backdropKey,
    required this.offsetX,
    required this.offsetY,
    required this.child,
    this.width,
    this.height,
    this.radius = 28,
    this.refraction = 6.0,
    this.blurRadius = 1.2,
    this.highlight = 0.5,
    this.tint = const Color(0x1AFFFFFF),
    this.accent,
  }) : super(key: key);

  /// 内容区 RepaintBoundary 的 key。
  final GlobalKey backdropKey;

  /// 该控件左上角在内容区坐标系中的绝对像素位置（逻辑像素）。
  final double offsetX;
  final double offsetY;

  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final double refraction;
  final double blurRadius;
  final double highlight;
  final Color tint;
  final Color? accent;

  @override
  State<ControlGlass> createState() => _ControlGlassState();
}

class _ControlGlassState extends State<ControlGlass> {
  ui.FragmentShader? _shader;
  ui.Image? _backdrop;
  bool _ready = false;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  Future<void> _load() async {
    try {
      final p = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      if (!mounted) return;
      setState(() {
        _shader = p.fragmentShader();
        _ready = true;
      });
    } catch (e) {
      debugPrint('[ControlGlass] shader load failed: $e');
    }
  }

  /// 截内容区。用低分辨率（1x）减少开销。
  Future<void> _capture() async {
    if (_capturing) return;
    _capturing = true;
    try {
      final ctx = widget.backdropKey.currentContext;
      final rb = ctx?.findRenderObject() as RenderRepaintBoundary?;
      if (rb == null) return;
      final img = await rb.toImage(pixelRatio: 1.0);
      if (!mounted) {
        img.dispose();
        return;
      }
      setState(() {
        _backdrop?.dispose();
        _backdrop = img;
      });
    } catch (e) {
      debugPrint('[ControlGlass] capture failed: $e');
    } finally {
      _capturing = false;
    }
  }

  /// 列表滚动时内容变化，定期重截。
  void _scheduleRecapture() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _capture());
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? const Color(0xFFEF8FA6);

    if (!_ready || _shader == null || _backdrop == null) {
      // 降级：BackdropFilter 模糊（仍然浮在内容上，只是没有折射）
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              color: widget.tint,
              child: widget.child,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          children: [
            // shader 绘制折射后的背景
            Positioned.fill(
              child: CustomPaint(
                painter: _RefractionPainter(
                  shader: _shader!,
                  backdrop: _backdrop!,
                  offsetX: widget.offsetX,
                  offsetY: widget.offsetY,
                  radius: widget.radius,
                  refraction: widget.refraction,
                  blurRadius: widget.blurRadius,
                  highlight: widget.highlight,
                  tint: widget.tint,
                  accent: accent,
                ),
              ),
            ),
            // 控件内容（图标/文字）
            widget.child,
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _backdrop?.dispose();
    super.dispose();
  }
}

class _RefractionPainter extends CustomPainter {
  _RefractionPainter({
    required this.shader,
    required this.backdrop,
    required this.offsetX,
    required this.offsetY,
    required this.radius,
    required this.refraction,
    required this.blurRadius,
    required this.highlight,
    required this.tint,
    required this.accent,
  });

  final ui.FragmentShader shader;
  final ui.Image backdrop;
  final double offsetX;
  final double offsetY;
  final double radius;
  final double refraction;
  final double blurRadius;
  final double highlight;
  final Color tint;
  final Color accent;

  static List<double> ch(Color c) {
    final v = c.value;
    return [
      ((v >> 16) & 0xFF) / 255.0,
      ((v >> 8) & 0xFF) / 255.0,
      (v & 0xFF) / 255.0,
      ((v >> 24) & 0xFF) / 255.0,
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);

    f(size.width);
    f(size.height);
    f(radius);
    f(1.2);            // borderWidth
    f(refraction);
    f(blurRadius);
    f(highlight);
    f(((tint.value >> 24) & 0xFF) / 255.0);  // tintOpacity (兼容 Flutter 3.19)
    f(0.0);            // time
    final tc = ch(tint);
    f(tc[0]); f(tc[1]); f(tc[2]); f(tc[3]);
    final ac = ch(accent);
    f(ac[0]); f(ac[1]); f(ac[2]); f(ac[3]);
    f(offsetX);                 // uOffset.x
    f(offsetY);                 // uOffset.y
    f(backdrop.width.toDouble());  // uBackdropSize.x
    f(backdrop.height.toDouble()); // uBackdropSize.y

    shader.setImageSampler(0, backdrop);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RefractionPainter old) =>
      old.backdrop != backdrop ||
      old.offsetX != offsetX ||
      old.offsetY != offsetY;
}
