import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logic/chapter.dart';

/// Panel semitransparente con bordes redondeados, para que el texto se lea
/// bien sobre la ilustración.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// La "x" de un aviso, para cerrarlo antes de tiempo.
class NoticeCloseButton extends StatelessWidget {
  const NoticeCloseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  /// Cuánto dura un aviso si no se lo cierra.
  static const noticeDuration = Duration(seconds: 6);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        key: const ValueKey('notice-close'),
        tooltip: Strings.closeNotice,
        icon: const Icon(Icons.close),
        onPressed: onPressed,
      ),
    );
  }
}

/// El color de la caperuza de Sofía para todos los dibujos de abajo.
class CapeScope extends InheritedWidget {
  const CapeScope({
    super.key,
    required this.suffix,
    required this.characters,
    required super.child,
  });

  /// Sufijo del color ('' = lila, los dibujos de siempre).
  final String suffix;

  /// Dibujos (por id) que tienen una versión por color.
  final Set<String> characters;

  static const _folder = 'assets/characters/';

  /// La versión de [asset] con el color de la caperuza, o [asset] si no
  /// corresponde (otros personajes, o la lila).
  static String resolve(BuildContext context, String asset) {
    final scope = context.dependOnInheritedWidgetOfExactType<CapeScope>();
    if (scope == null || scope.suffix.isEmpty) return asset;
    if (!asset.startsWith(_folder) || !asset.endsWith('.webp')) return asset;
    final id = asset.substring(_folder.length, asset.length - '.webp'.length);
    if (!scope.characters.contains(id)) return asset;
    return '$_folder${id}_${scope.suffix}.webp';
  }

  @override
  bool updateShouldNotify(CapeScope oldWidget) =>
      oldWidget.suffix != suffix || oldWidget.characters != characters;
}

/// Dibujo de un objeto, recompensa o personaje.
///
/// - Si el archivo no existe, muestra [fallback] en vez de romperse.
/// - Con [dimmed], se ve en gris y semitransparente (lo que todavía falta).
class GameImage extends StatelessWidget {
  const GameImage(
    this.asset, {
    super.key,
    required this.size,
    this.dimmed = false,
    this.fallback = Icons.auto_awesome,
  }) : animated = null;

  /// Para personajes: el ícono genérico es una persona. Si hay [animated]
  /// se muestra ese, y si su archivo no existe, el dibujo quieto.
  const GameImage.character(
    this.asset, {
    super.key,
    required this.size,
    this.animated,
  }) : dimmed = false,
       fallback = Icons.face;

  /// Un personaje, animado si tiene animación.
  GameImage.of(Character character, {Key? key, required double size})
    : this.character(
        character.image,
        key: key,
        size: size,
        animated: character.animatedImage,
      );

  final String asset;

  /// Versión animada del dibujo (opcional).
  final String? animated;
  final double size;
  final bool dimmed;
  final IconData fallback;

  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final animated = this.animated;
    Widget image = animated == null
        ? _still(context)
        : _withFallback(
            CapeScope.resolve(context, animated),
            animated,
            key: const ValueKey('animated-art'),
            orElse: _still,
          );
    if (dimmed) {
      image = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: _grey, child: image),
      );
    }
    return image;
  }

  Widget _still(BuildContext context) =>
      _withFallback(CapeScope.resolve(context, asset), asset, orElse: _missing);

  /// [colored] (el dibujo con el color de la caperuza); si no está,
  /// [original]; si tampoco, [orElse].
  Widget _withFallback(
    String colored,
    String original, {
    Key? key,
    required Widget Function(BuildContext) orElse,
  }) {
    Widget plain(String path, Widget Function(BuildContext) onError) =>
        Image.asset(
          path,
          key: key,
          width: size,
          height: size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (context, error, stack) => onError(context),
        );
    if (colored == original) return plain(original, orElse);
    return plain(colored, (_) => plain(original, orElse));
  }

  Widget _missing(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Icon(
      fallback,
      key: const ValueKey('missing-art'),
      size: size * 0.7,
      color: Theme.of(context).colorScheme.tertiary,
    ),
  );
}

/// Circulito de color (caperuzas y estéticas en la tienda y en "Mis pasos").
class CapeSwatch extends StatelessWidget {
  const CapeSwatch({super.key, required this.color, this.size = 36});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.black26, width: 2),
    ),
  );
}
