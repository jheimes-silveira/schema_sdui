import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

/// Moldura de imagem no padrão Editorial Papel: superfície clara, borda
/// tinta e cantos do [TrTheme]. Mantém a foto nítida; só o chrome é editorial.
class EditorialMediaFrame extends StatelessWidget {
  const EditorialMediaFrame({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final EdgeInsets padding;

  static BorderRadius radiusFor(TrTheme ds, EditorialMediaSize size) {
    return switch (size) {
      EditorialMediaSize.thumbnail => ds.borderRadius.sm,
      EditorialMediaSize.product => ds.borderRadius.md,
      EditorialMediaSize.hero => ds.borderRadius.lg,
      EditorialMediaSize.banner => ds.borderRadius.lg,
    };
  }

  BoxDecoration _decoration(TrTheme ds, BorderRadius radius) {
    return BoxDecoration(
      color: ds.colors.surface,
      borderRadius: radius,
      border: Border.all(color: ds.colors.onSurface, width: ds.borderWidth),
      boxShadow: [ds.shadows.sm],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final radius = borderRadius ?? ds.borderRadius.md;
    return DecoratedBox(
      decoration: _decoration(ds, radius),
      child: Padding(
        padding: padding,
        child: ClipRRect(
          borderRadius: radius,
          child: (width != null || height != null)
              ? SizedBox(width: width, height: height, child: child)
              : child,
        ),
      ),
    );
  }

  /// Thumbnail / produto a partir de asset local (loja SDUI).
  static Widget asset(
    BuildContext context, {
    required String path,
    required double size,
    EditorialMediaSize mediaSize = EditorialMediaSize.product,
    IconData errorIcon = Icons.shopping_bag_outlined,
  }) {
    final ds = TrTheme.of(context);
    final radius = radiusFor(ds, mediaSize);
    final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return EditorialMediaFrame(
      width: size,
      height: size,
      borderRadius: radius,
      child: Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return TrSkeleton(
            child: ColoredBox(color: ds.colors.outlineVariant),
          );
        },
        errorBuilder: (_, _, _) => ColoredBox(
          color: ds.colors.primaryContainer.withValues(alpha: 0.4),
          child: Icon(errorIcon, color: ds.colors.onSurface, size: size * 0.38),
        ),
      ),
    );
  }

  /// Imagem remota (cards demo / listas).
  static Widget network(
    BuildContext context, {
    required String url,
    required double width,
    double? height,
    EditorialMediaSize mediaSize = EditorialMediaSize.thumbnail,
    IconData errorIcon = Icons.image_not_supported_outlined,
  }) {
    final ds = TrTheme.of(context);
    final radius = radiusFor(ds, mediaSize);
    final h = height ?? width;
    final cacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();

    return EditorialMediaFrame(
      width: width,
      height: h,
      borderRadius: radius,
      child: Image.network(
        url,
        width: width,
        height: h,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return TrSkeleton(child: ColoredBox(color: ds.colors.outlineVariant));
        },
        errorBuilder: (_, _, _) => ColoredBox(
          color: ds.colors.surfaceVariant,
          child: Icon(errorIcon, color: ds.colors.onSurfaceVariant, size: 20),
        ),
      ),
    );
  }

  /// Banner em largura total (ex.: topo de card).
  static Widget networkBanner(
    BuildContext context, {
    required String url,
    required double height,
    EditorialMediaSize mediaSize = EditorialMediaSize.banner,
    IconData errorIcon = Icons.broken_image_outlined,
  }) {
    final ds = TrTheme.of(context);
    final radius = radiusFor(ds, mediaSize);
    final cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(320, 2048);

    return EditorialMediaFrame(
      height: height,
      borderRadius: radius,
      child: Image.network(
        url,
        width: double.infinity,
        height: height,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return TrSkeleton(child: ColoredBox(color: ds.colors.outlineVariant));
        },
        errorBuilder: (_, _, _) => ColoredBox(
          color: ds.colors.primaryContainer.withValues(alpha: 0.35),
          child: Icon(
            errorIcon,
            color: ds.colors.onSurfaceVariant,
            size: 40,
          ),
        ),
      ),
    );
  }
}

enum EditorialMediaSize { thumbnail, product, hero, banner }