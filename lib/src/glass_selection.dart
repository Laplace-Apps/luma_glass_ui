import 'package:flutter/material.dart';

import 'glass_overlays.dart';
import 'glass_primitives.dart';
import 'glass_tokens.dart';

/// One choice in a [GlassSegmentedControl].
class GlassSegment<T> {
  const GlassSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A glass segmented picker that works with any value type.
class GlassSegmentedControl<T> extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  }) : assert(segments.length > 0);

  final List<GlassSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      radius: 17,
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final segment in segments)
              Semantics(
                button: true,
                selected: segment.value == value,
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: onChanged == null
                      ? null
                      : () => onChanged!(segment.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 170),
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: segment.value == value
                          ? cs.primary.withValues(alpha: 0.19)
                          : Colors.transparent,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (segment.icon != null) ...[
                          Icon(
                            segment.icon,
                            size: 17,
                            color: segment.value == value
                                ? cs.primary
                                : cs.onSurface,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          segment.label,
                          style: TextStyle(
                            fontWeight: segment.value == value
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One value shown by [GlassSelect].
class GlassOption<T> {
  const GlassOption({
    required this.value,
    required this.label,
    required this.icon,
  });
  final T value;
  final String label;
  final IconData icon;
}

/// A glass dropdown that opens the kit's anchored menu.
class GlassSelect<T> extends StatelessWidget {
  const GlassSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
  }) : assert(options.length > 0);

  final List<GlassOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final selected = options
        .where((option) => option.value == value)
        .firstOrNull;
    final cs = Theme.of(context).colorScheme;
    return Builder(
      builder: (anchorContext) => GlassInset(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged == null
              ? null
              : () async {
                  final picked = await showGlassMenu<T>(
                    anchorContext,
                    anchor: glassAnchorOf(anchorContext),
                    items: [
                      for (final option in options)
                        GlassMenuItem(
                          value: option.value,
                          label: option.label,
                          icon: option.icon,
                        ),
                    ],
                  );
                  if (anchorContext.mounted && picked != null) {
                    onChanged!(picked);
                  }
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected != null) ...[
                    Icon(selected.icon, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                  ],
                  Text(selected?.label ?? label ?? 'Select'),
                  const SizedBox(width: 8),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A translucent checkbox row with a custom glass check mark.
class GlassCheckbox extends StatelessWidget {
  const GlassCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      selected: value,
      child: Semantics(
        checked: value,
        label: label,
        enabled: onChanged != null,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      color: value ? cs.primary : GlassTokens.chipFill(cs),
                      border: Border.all(
                        color: value ? cs.primary : GlassTokens.chipLine(cs),
                      ),
                    ),
                    child: value
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Text(label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A single radio choice with a translucent row and accent dot.
class GlassRadio<T> extends StatelessWidget {
  const GlassRadio({
    super.key,
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      selected: selected,
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged == null ? null : () => onChanged!(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? cs.primary : GlassTokens.chipLine(cs),
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: cs.primary,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Text(label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A custom glass switch row with a 44 px touch target.
class GlassSwitch extends StatelessWidget {
  const GlassSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      selected: value,
      child: Semantics(
        toggled: value,
        label: label,
        enabled: onChanged != null,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(label)),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 170),
                    width: 48,
                    height: 28,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: value
                          ? cs.primary.withValues(alpha: 0.8)
                          : cs.onSurface.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Align(
                      alignment: value
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A themed slider on an inset glass panel.
class GlassSlider extends StatelessWidget {
  const GlassSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                value.toStringAsFixed(1),
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: cs.primary,
              inactiveTrackColor: cs.onSurface.withValues(alpha: 0.14),
              thumbColor: cs.primary,
              overlayColor: cs.primary.withValues(alpha: 0.13),
              trackHeight: 4,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two handles for choosing a range on a glass panel.
class GlassRangeSlider extends StatelessWidget {
  const GlassRangeSlider({
    super.key,
    required this.label,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final RangeValues values;
  final double min;
  final double max;
  final ValueChanged<RangeValues>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                '${values.start.toStringAsFixed(1)}–${values.end.toStringAsFixed(1)}',
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: cs.primary,
              inactiveTrackColor: cs.onSurface.withValues(alpha: 0.14),
              thumbColor: cs.primary,
              overlayColor: cs.primary.withValues(alpha: 0.13),
              trackHeight: 4,
            ),
            child: RangeSlider(
              values: values,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// A numeric stepper with glass decrement and increment buttons.
class GlassStepper extends StatelessWidget {
  const GlassStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => GlassInset(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const Spacer(),
        GlassIconButton(
          icon: Icons.remove,
          tooltip: 'Decrease $label',
          onPressed: value <= min ? null : () => onChanged(value - 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        GlassIconButton(
          icon: Icons.add,
          tooltip: 'Increase $label',
          onPressed: value >= max ? null : () => onChanged(value + 1),
        ),
      ],
    ),
  );
}
