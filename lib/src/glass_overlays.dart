import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glass_surface.dart';
import 'glass_primitives.dart';

/// A glass dialog body with an optional title and actions.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    this.title,
    required this.child,
    this.actions = const [],
  });

  final String? title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 400,
        maxHeight: MediaQuery.sizeOf(context).height - 48,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GlassSurface.dialog(
          borderRadius: BorderRadius.circular(24),
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                    ],
                    child,
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Opens [GlassDialog] or another glass widget on the root navigator.
Future<T?> showGlassDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showGeneralDialog<T>(
  context: context,
  useRootNavigator: true,
  barrierDismissible: barrierDismissible,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black.withValues(alpha: 0.2),
  transitionDuration: const Duration(milliseconds: 180),
  pageBuilder: (context, _, _) => builder(context),
  transitionBuilder: (context, animation, _, child) => FadeTransition(
    opacity: animation,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
      child: child,
    ),
  ),
);

/// A glass bottom sheet body with a drag handle.
class GlassSheet extends StatelessWidget {
  const GlassSheet({super.key, required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) => GlassSurface.sheet(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: 20),
              Text(title!, style: Theme.of(context).textTheme.titleLarge),
            ],
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    ),
  );
}

/// Opens a glass sheet above the current navigation stack.
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: isScrollControlled,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.2),
  elevation: 0,
  showDragHandle: false,
  builder: builder,
);

/// One choice in [showGlassMenu].
class GlassMenuItem<T> {
  const GlassMenuItem({
    required this.value,
    required this.label,
    required this.icon,
    this.destructive = false,
  });
  final T value;
  final String label;
  final IconData icon;
  final bool destructive;
}

/// The button's rectangle in the root navigator overlay coordinate space.
Rect glassAnchorOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  final overlay = Navigator.of(
    context,
    rootNavigator: true,
  ).overlay!.context.findRenderObject();
  return box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
}

/// Shows an anchored glass menu and resolves to the chosen value.
Future<T?> showGlassMenu<T>(
  BuildContext context, {
  required Rect anchor,
  required List<GlassMenuItem<T>> items,
}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.2),
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (dialogContext, _, _) {
      final mq = MediaQuery.of(dialogContext);
      const width = 220.0;
      final topSafe = mq.padding.top + 8;
      final bottomSafe =
          mq.size.height - mq.padding.bottom - mq.viewInsets.bottom - 8;
      final height = math.min(items.length * 48.0 + 12, bottomSafe - topSafe);
      final below = anchor.bottom + 4;
      final top = below + height <= bottomSafe
          ? below
          : math.max(topSafe, anchor.top - height - 4);
      final left = anchor.right - width;
      return Stack(
        children: [
          Positioned(
            top: top,
            left: left.clamp(8.0, math.max(8.0, mq.size.width - width - 8)),
            width: width,
            child: GlassSurface.menu(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(6),
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: GlassInset(
                            radius: 10,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () =>
                                  Navigator.of(dialogContext).pop(item.value),
                              child: SizedBox(
                                height: 44,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 19,
                                        color: item.destructive
                                            ? Theme.of(dialogContext)
                                                  .colorScheme
                                                  .error
                                            : null,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          color: item.destructive
                                              ? Theme.of(dialogContext)
                                                    .colorScheme
                                                    .error
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
        ],
      );
    },
  );
}
