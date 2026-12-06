import 'package:flutter/material.dart';

import 'glass_controls.dart';
import 'glass_overlays.dart';

/// Opens Flutter's calendar inside a glass dialog.
Future<DateTime?> showGlassDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  var selected = initialDate;
  return showGlassDialog<DateTime>(
    context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => GlassDialog(
        title: MaterialLocalizations.of(dialogContext).datePickerHelpText,
        actions: [
          GlassButton(
            label: MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          GlassButton(
            label: MaterialLocalizations.of(dialogContext).okButtonLabel,
            emphasized: true,
            onPressed: () => Navigator.pop(dialogContext, selected),
          ),
        ],
        child: SizedBox(
          width: 330,
          height: 340,
          child: CalendarDatePicker(
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: lastDate,
            onDateChanged: (date) => setState(() => selected = date),
          ),
        ),
      ),
    ),
  );
}
