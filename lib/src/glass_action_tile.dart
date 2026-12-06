import 'package:flutter/material.dart';

import 'glass_tokens.dart';

/// Shape of a [GlassActionTile].
enum GlassActionTileLayout {
  /// Grid cell: icon box on top, title and subtitle pinned to the bottom.
  card,

  /// Full-width row: icon box, title and subtitle, trailing chevron (unless
  /// [GlassActionTile.showChevron] is false).
  row,
}

/// A tappable glass tile that starts something: one icon, a title and an
/// optional one-line explanation.
///
/// Used where a screen offers a few concrete ways forward instead of a lone
/// button — the empty-state galleries of the Lists and Groups tabs (a 2 x 2
/// grid of [GlassActionTileLayout.card] tiles, or a full-width
/// [GlassActionTileLayout.row] above two cards) and the "three ways" to add
/// the first item to an empty to-do or shopping list (stacked rows).
///
/// The surface is the glass chip language ([GlassTokens.chipFill] with a 1 px
/// [GlassTokens.chipLine] hairline); [emphasis] swaps it for an accent tint to
/// mark the single primary action of a group of tiles. The ripple follows the
/// kit rule: the fill is a [DecoratedBox] and the [InkWell] sits on a
/// transparent [Material] *inside* it, so the splash paints above the fill
/// rather than underneath it, where an opaque-ish fill would hide it.
///
/// A [GlassActionTileLayout.card] tile is at least 96 px tall and takes the
/// width its parent gives; under an unbounded height it sizes to its content,
/// under a tight height (an `IntrinsicHeight` row of cards) it fills it and
/// the title stays at the bottom. A [GlassActionTileLayout.row] tile is at
/// least 60 px tall and ends in a chevron, which says "this goes somewhere";
/// a row that only selects in place (one choice of a single-select group)
/// passes `showChevron: false`. Assistive technology sees one button labelled
/// "title, subtitle".
class GlassActionTile extends StatelessWidget {
  const GlassActionTile({
    super.key,
    this.icon,
    this.glyph,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.layout = GlassActionTileLayout.card,
    this.emphasis = false,
    this.selected,
    this.showChevron = true,
  }) : assert(
         (icon == null) != (glyph == null),
         'Pass exactly one of icon or glyph',
       );

  /// Test hook for the 36 x 36 icon box.
  static const Key iconBoxKey = Key('glass-action-tile-icon');

  static const double _cardMinHeight = 96;
  static const double _rowMinHeight = 60;
  static const double _iconBoxSize = 36;

  /// Material icon drawn in the icon box. Pass this or [glyph].
  final IconData? icon;

  /// Draws the icon box's glyph in the given colour and size — for icons
  /// that are not [IconData], such as the Lucide list-type glyphs
  /// (`listTypeGlyph`). Pass this or [icon].
  final Widget Function(Color color, double size)? glyph;

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final GlassActionTileLayout layout;

  /// Accent-tinted surface for the one primary action among several tiles.
  final bool emphasis;

  /// Announced as the tile's selected state when the tile is one choice of a
  /// single-select group (onboarding's plan / with steps); `null` for an
  /// action tile, which has no selection.
  final bool? selected;

  /// Whether a [GlassActionTileLayout.row] tile ends in a chevron. Off for a
  /// row whose tap only selects it (onboarding's plan / with steps), where the
  /// chevron would promise a navigation that never happens. A card never
  /// shows one.
  final bool showChevron;

  bool get _isCard => layout == GlassActionTileLayout.card;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(_isCard ? 18 : 14);
    final subtitle = this.subtitle;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: subtitle == null ? title : '$title, $subtitle',
      onTap: onTap,
      // The label already carries the visible texts; without this they would
      // be announced a second time as separate nodes.
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _isCard ? _cardMinHeight : _rowMinHeight,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: emphasis
                ? cs.primary.withValues(alpha: 0.14)
                : GlassTokens.chipFill(cs),
            borderRadius: radius,
            border: Border.all(
              color: emphasis
                  ? cs.primary.withValues(alpha: 0.35)
                  : GlassTokens.chipLine(cs),
              width: 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: _isCard
                  ? _buildCard(context, cs, subtitle)
                  : _buildRow(context, cs, subtitle),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, ColorScheme cs, String? subtitle) {
    // IntrinsicHeight turns the loose minimum from above into a tight height
    // (content or 96, whichever is taller), which the Spacer needs: a Column
    // with a flexible child cannot lay out under an unbounded height.
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconBox(icon: icon, glyph: glyph, color: cs.primary),
            const SizedBox(height: 10),
            const Spacer(),
            _title(context, cs, maxLines: 1),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              _subtitle(context, subtitle, maxLines: 2),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, ColorScheme cs, String? subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _IconBox(icon: icon, glyph: glyph, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title(context, cs),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  _subtitle(context, subtitle),
                ],
              ],
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: cs.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _title(BuildContext context, ColorScheme cs, {int? maxLines}) {
    return Text(
      title,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
    );
  }

  Widget _subtitle(BuildContext context, String text, {int? maxLines}) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.glyph,
    required this.color,
  });

  static const double _glyphSize = 18;

  final IconData? icon;
  final Widget Function(Color color, double size)? glyph;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: GlassActionTile.iconBoxKey,
      width: GlassActionTile._iconBoxSize,
      height: GlassActionTile._iconBoxSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child:
              glyph?.call(color, _glyphSize) ??
              Icon(icon, size: _glyphSize, color: color),
        ),
      ),
    );
  }
}
