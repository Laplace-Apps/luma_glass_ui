import 'package:flutter/material.dart';

import 'glass_surface.dart';
import 'glass_tokens.dart';

/// The inset glass treatment used by fields, selection controls and rows.
class GlassInset extends StatelessWidget {
  const GlassInset({
    super.key,
    required this.child,
    this.selected = false,
    this.padding = EdgeInsets.zero,
    this.radius = 14,
  });

  final Widget child;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highContrast
            ? (selected ? cs.primaryContainer : cs.surface)
            : selected
            ? cs.primary.withValues(alpha: 0.16)
            : GlassTokens.chipFill(cs),
        border: Border.all(
          color: highContrast
              ? cs.onSurface
              : selected
              ? cs.primary.withValues(alpha: 0.38)
              : GlassTokens.chipLine(cs),
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A 44 px glass icon button; suitable for toolbars and compact actions.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: GlassInset(
        selected: selected,
        radius: 14,
        child: Semantics(
          button: true,
          label: tooltip,
          enabled: onPressed != null,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: 44,
              child: Icon(
                icon,
                size: 20,
                color: selected ? cs.primary : cs.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A floating glass action button for a page's primary action.
class GlassFloatingActionButton extends StatelessWidget {
  const GlassFloatingActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: GlassSurface.floating(
      borderRadius: BorderRadius.circular(20),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 56,
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
        ),
      ),
    ),
  );
}

/// A translucent, accent-tinted label or counter.
class GlassBadge extends StatelessWidget {
  const GlassBadge({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      selected: true,
      radius: 99,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: cs.primary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A circular avatar with a translucent rim. Supply an image or initials.
class GlassAvatar extends StatelessWidget {
  const GlassAvatar({super.key, this.image, this.initials, this.size = 44});

  final ImageProvider? image;
  final String? initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cs.primary.withValues(alpha: 0.16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.5,
        ),
        image: image == null
            ? null
            : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image == null
          ? Center(
              child: Text(
                initials ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            )
          : null,
    );
  }
}

/// A selectable color swatch on an inset glass ring.
class GlassColorSwatch extends StatelessWidget {
  const GlassColorSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: Tooltip(
      message: label,
      child: GlassInset(
        selected: selected,
        radius: 99,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.8),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A subtle divider intended for content inside a glass panel.
class GlassDivider extends StatelessWidget {
  const GlassDivider({super.key, this.indent = 0, this.endIndent = 0});

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: indent,
    endIndent: endIndent,
    color: GlassTokens.chipLine(Theme.of(context).colorScheme),
  );
}
