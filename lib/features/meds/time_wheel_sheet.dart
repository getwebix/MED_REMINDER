import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// A simple time picker: a scroll wheel of hours and minutes (every minute),
/// instead of the clock face. Returns "HH:mm", or null when closed.
///
/// [initial] ("08:30") is where the wheel starts, for changing a time that
/// was already added.
Future<String?> showTimeWheel(
  BuildContext context, {
  required String title,
  String? initial,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TimeWheelSheet(title: title, initial: initial),
  );
}

/// Pure: "08:30" -> 8:30 today; null for anything else.
DateTime? timeOf(String? hhmm, {DateTime? on}) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hhmm ?? '');
  if (m == null) return null;
  final h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  if (h > 23 || min > 59) return null;
  final d = on ?? DateTime.now();
  return DateTime(d.year, d.month, d.day, h, min);
}

/// Pure: 8:05 -> "08:05".
String hhmmOf(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class TimeWheelSheet extends StatefulWidget {
  const TimeWheelSheet({super.key, required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<TimeWheelSheet> {
  late DateTime _value;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _value =
        timeOf(widget.initial) ??
        DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: CupertinoTheme(
                data: const CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(
                      fontSize: 24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  key: const Key('time-wheel'),
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: use24,
                  initialDateTime: _value,
                  onDateTimeChanged: (v) => _value = v,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('time-wheel-cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.textPrimary,
                    ),
                    child: Text(material.cancelButtonLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('time-wheel-done'),
                    onPressed: () => Navigator.of(context).pop(hhmmOf(_value)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: AppColors.primary,
                    ),
                    child: Text(material.okButtonLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
