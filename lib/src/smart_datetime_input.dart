import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Specifies the display mode of the [SmartDateTimeField].
enum DateTimeMode {
  /// Displays date segments only (Year, Month, Day).
  date(Icons.calendar_today_rounded),

  /// Displays time segments only (Hour, Minute).
  time(Icons.access_time_rounded),

  /// Displays both date and time segments.
  dateTime(Icons.calendar_month_rounded);

  final IconData icon;
  const DateTimeMode(this.icon);
}

/// Defines the visual order of date segments.
enum DateFieldOrder {
  /// Day - Month - Year (e.g., 20/10/2023)
  dmy,

  /// Month - Day - Year (e.g., 10/20/2023)
  mdy,

  /// Year - Month - Day (e.g., 2023/10/20)
  ymd,
}

/// Holds the text labels used for hints and tooltips in [SmartDateTimeField].
///
/// Use this class to provide custom localization or translation.
class DateTimeLabels {
  /// Hint text for the Day segment.
  final String hintDay;

  /// Hint text for the Month segment.
  final String hintMonth;

  /// Hint text for the Year segment.
  final String hintYear;

  /// Hint text for the Hour segment.
  final String hintHour;

  /// Hint text for the Minute segment.
  final String hintMinute;

  /// Tooltip text for the calendar/clock picker icon.
  final String tooltipPick;

  /// Tooltip text for the clear (X) icon.
  final String tooltipClear;

  /// Creates a set of labels with default English values.
  const DateTimeLabels({
    this.hintDay = "DD",
    this.hintMonth = "MM",
    this.hintYear = "YYYY",
    this.hintHour = "HH",
    this.hintMinute = "mm",
    this.tooltipPick = "Select Date/Time",
    this.tooltipClear = "Clear",
  });

  /// Creates a set of labels localized for Arabic.
  const DateTimeLabels.arabic({
    this.hintDay = "يوم",
    this.hintMonth = "شهر",
    this.hintYear = "سنة",
    this.hintHour = "س",
    this.hintMinute = "د",
    this.tooltipPick = "اختر التاريخ/الوقت",
    this.tooltipClear = "حذف",
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateTimeLabels &&
          runtimeType == other.runtimeType &&
          hintDay == other.hintDay &&
          hintMonth == other.hintMonth &&
          hintYear == other.hintYear &&
          hintHour == other.hintHour &&
          hintMinute == other.hintMinute;

  @override
  int get hashCode =>
      Object.hash(hintDay, hintMonth, hintYear, hintHour, hintMinute);
}

/// An [InheritedWidget] that provides global configuration for [SmartDateTimeField] widgets.
///
/// Use this to apply a common set of labels (e.g., localization) to all fields in the app.
class SmartDateTimeFieldTheme extends InheritedWidget {
  /// The labels to be used by descendant [SmartDateTimeField] widgets.
  final DateTimeLabels labels;

  const SmartDateTimeFieldTheme(
      {super.key, required this.labels, required super.child});

  /// Retrieves the nearest [DateTimeLabels] from the widget tree, if available.
  static DateTimeLabels? of(BuildContext context) {
    final SmartDateTimeFieldTheme? result =
        context.dependOnInheritedWidgetOfExactType<SmartDateTimeFieldTheme>();
    return result?.labels;
  }

  @override
  bool updateShouldNotify(SmartDateTimeFieldTheme oldWidget) {
    return labels != oldWidget.labels;
  }
}

/// A highly customizable, segmented, and editable text field for Date and Time input.
///
/// This widget allows users to enter dates and times via a segmented text field
/// (automatically jumping between segments) or via a standard picker dialog.
///
/// It supports validation, custom formatting, localization, and pasting.
class SmartDateTimeField extends FormField<DateTime> {
  /// A custom widget displayed between date segments (e.g., Day - Month - Year).
  ///
  /// If provided, this widget takes precedence over the [dateSeparator] string.
  /// Use this to display [Icon]s, [SizedBox] (empty space), or decorative lines.
  final Widget? dateSeparatorWidget;

  /// A custom widget displayed between time segments (Hour : Minute).
  ///
  /// If provided, this widget takes precedence over the [timeSeparator] string.
  final Widget? timeSeparatorWidget;

  /// Creates a [SmartDateTimeField].
  ///
  /// The [mode] parameter is required and determines whether the field handles
  /// dates, times, or both.
  SmartDateTimeField({
    super.key,
    super.enabled,
    super.validator,
    super.initialValue,
    required DateTimeMode mode,
    ValueChanged<DateTime?>? onChanged,
    InputDecoration? decoration,
    TextStyle? style,
    TextStyle? segmentHintStyle,
    bool readOnly = false,
    bool clearable = false,
    bool editable = true,
    bool showPickerIcon = true,
    DateTime? firstDate,
    DateTime? lastDate,
    DateFieldOrder dateOrder = DateFieldOrder.dmy,
    String dateSeparator = '/',
    String timeSeparator = ':',
    this.dateSeparatorWidget,
    this.timeSeparatorWidget,
    DateTimeLabels? labels,
    AutovalidateMode? autovalidateMode,
  }) : super(
          autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
          builder: (FormFieldState<DateTime> state) {
            return SmartDateTimeFieldBody(
              mode: mode,
              state: state,
              onChanged: onChanged,
              decoration: decoration ?? const InputDecoration(),
              style: style,
              segmentHintStyle: segmentHintStyle,
              readOnly: readOnly,
              enabled: enabled,
              clearable: clearable,
              editable: editable,
              showPickerIcon: showPickerIcon,
              firstDate: firstDate,
              lastDate: lastDate,
              dateOrder: dateOrder,
              dateSeparator: dateSeparator,
              timeSeparator: timeSeparator,
              dateSeparatorWidget: dateSeparatorWidget,
              timeSeparatorWidget: timeSeparatorWidget,
              labels: labels,
            );
          },
        );
}

/// The internal implementation widget for [SmartDateTimeField].
///
/// Handles the focus logic, text controllers, and rendering of segments.
class SmartDateTimeFieldBody extends StatefulWidget {
  final DateTimeMode mode;
  final FormFieldState<DateTime> state;
  final ValueChanged<DateTime?>? onChanged;
  final InputDecoration decoration;
  final TextStyle? style;
  final TextStyle? segmentHintStyle;
  final bool readOnly;
  final bool enabled;
  final bool clearable;
  final bool editable;
  final bool showPickerIcon;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateFieldOrder dateOrder;
  final String dateSeparator;
  final String timeSeparator;
  final Widget? dateSeparatorWidget;
  final Widget? timeSeparatorWidget;
  final DateTimeLabels? labels;

  const SmartDateTimeFieldBody({
    super.key,
    required this.mode,
    required this.state,
    required this.decoration,
    this.style,
    this.segmentHintStyle,
    required this.readOnly,
    required this.enabled,
    this.onChanged,
    required this.clearable,
    required this.editable,
    required this.showPickerIcon,
    this.firstDate,
    this.lastDate,
    required this.dateOrder,
    required this.dateSeparator,
    required this.timeSeparator,
    this.dateSeparatorWidget,
    this.timeSeparatorWidget,
    this.labels,
  });

  @override
  State<SmartDateTimeFieldBody> createState() => _SmartDateTimeFieldBodyState();
}

class _SmartDateTimeFieldBodyState extends State<SmartDateTimeFieldBody> {
  static const int _idxDay = 0;
  static const int _idxMonth = 1;
  static const int _idxYear = 2;
  static const int _idxHour = 3;
  static const int _idxMin = 4;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  bool _isFocused = false;

  DateTimeLabels get _effectiveLabels {
    return widget.labels ??
        SmartDateTimeFieldTheme.of(context) ??
        const DateTimeLabels();
  }

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(5, (_) => TextEditingController());
    _focusNodes = List.generate(5, (_) => FocusNode());
    _initializeValues(widget.state.value);

    for (var node in _focusNodes) {
      node.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var n in _focusNodes) {
      n.removeListener(_handleFocusChange);
      n.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SmartDateTimeFieldBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.value != oldWidget.state.value) {
      _initializeValues(widget.state.value);
    }
  }

  void _handleFocusChange() {
    final hasFocus = _focusNodes.any((n) => n.hasFocus);
    if (hasFocus != _isFocused) {
      setState(() => _isFocused = hasFocus);
    }
  }

  void _initializeValues(DateTime? date) {
    if (date == null) {
      for (var c in _controllers) {
        c.clear();
      }
      return;
    }
    if (widget.mode != DateTimeMode.time) {
      _controllers[_idxDay].text = date.day.toString().padLeft(2, '0');
      _controllers[_idxMonth].text = date.month.toString().padLeft(2, '0');
      _controllers[_idxYear].text = date.year.toString();
    }
    if (widget.mode != DateTimeMode.date) {
      _controllers[_idxHour].text = date.hour.toString().padLeft(2, '0');
      _controllers[_idxMin].text = date.minute.toString().padLeft(2, '0');
    }
  }

  void _clearValue() {
    setState(() {
      for (var c in _controllers) {
        c.clear();
      }
    });
    widget.state.didChange(null);
    if (widget.onChanged != null) widget.onChanged!(null);
  }

  void _propagateChange() {
    final d = int.tryParse(_controllers[_idxDay].text);
    final m = int.tryParse(_controllers[_idxMonth].text);
    final y = int.tryParse(_controllers[_idxYear].text);
    final h = int.tryParse(_controllers[_idxHour].text);
    final min = int.tryParse(_controllers[_idxMin].text);

    DateTime? result;
    try {
      if (widget.mode == DateTimeMode.date) {
        if (y != null && m != null && d != null && y > 1000) {
          result = DateTime(y, m, d);
        }
      } else if (widget.mode == DateTimeMode.time) {
        if (h != null && min != null) {
          final now = DateTime.now();
          result = DateTime(now.year, now.month, now.day, h, min);
        }
      } else {
        if (y != null &&
            m != null &&
            d != null &&
            h != null &&
            min != null &&
            y > 1000) {
          result = DateTime(y, m, d, h, min);
        }
      }
    } catch (_) {
      result = null;
    }

    if (result != null) {
      if (widget.firstDate != null && result.isBefore(widget.firstDate!)) {
        result = null;
      } else if (widget.lastDate != null && result.isAfter(widget.lastDate!)) {
        result = null;
      }
    }

    if (widget.state.value != result) {
      widget.state.didChange(result);
      if (widget.onChanged != null) widget.onChanged!(result);
    }
  }

  bool _isValidDate(int? d, int? m, int? y) => (d != null &&
      m != null &&
      y != null &&
      m >= 1 &&
      m <= 12 &&
      d >= 1 &&
      d <= 31 &&
      y >= 1000 &&
      y <= 9999);

  bool _isValidTime(int? h, int? min) =>
      (h != null && min != null && h >= 0 && h <= 23 && min >= 0 && min <= 59);

  bool _handlePaste(String text) {
    if (widget.readOnly || !widget.enabled || !widget.editable) return false;
    if (text.length > 20) return false;

    final timeRegex = RegExp(r'(\d{1,2})\s*[:]\s*(\d{1,2})');
    final dateRegex = RegExp(
      r'(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})|(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})',
    );

    final timeMatch = timeRegex.firstMatch(text);
    final dateMatch = dateRegex.firstMatch(text);
    bool updated = false;

    if (widget.mode != DateTimeMode.date && timeMatch != null) {
      final h = int.tryParse(timeMatch.group(1)!);
      final m = int.tryParse(timeMatch.group(2)!);
      if (_isValidTime(h, m)) {
        _controllers[_idxHour].text = h.toString().padLeft(2, '0');
        _controllers[_idxMin].text = m.toString().padLeft(2, '0');
        updated = true;
      } else {
        return false;
      }
    }

    if (widget.mode != DateTimeMode.time && dateMatch != null) {
      String? yStr, mStr, dStr;
      if (dateMatch.group(1) != null) {
        yStr = dateMatch.group(1);
        mStr = dateMatch.group(2);
        dStr = dateMatch.group(3);
      } else {
        dStr = dateMatch.group(4);
        mStr = dateMatch.group(5);
        yStr = dateMatch.group(6);
      }
      final y = int.tryParse(yStr ?? "");
      final m = int.tryParse(mStr ?? "");
      final d = int.tryParse(dStr ?? "");
      if (_isValidDate(d, m, y)) {
        _controllers[_idxYear].text = y.toString().padLeft(4, '0');
        _controllers[_idxMonth].text = m.toString().padLeft(2, '0');
        _controllers[_idxDay].text = d.toString().padLeft(2, '0');
        updated = true;
      } else {
        return false;
      }
    }

    if (!updated && !text.contains(RegExp(r'[/\-.:]'))) return false;

    if (updated) {
      _propagateChange();
      FocusScope.of(context).unfocus();
      return true;
    }
    return false;
  }

  Map<String, FocusNode?> _getFocusLogic(int currentIndex) {
    FocusNode? next;
    FocusNode? prev;
    List<int> order;
    order = switch (widget.dateOrder) {
      DateFieldOrder.dmy => [_idxDay, _idxMonth, _idxYear],
      DateFieldOrder.mdy => [_idxMonth, _idxDay, _idxYear],
      DateFieldOrder.ymd => [_idxYear, _idxMonth, _idxDay],
    };
    int pos = order.indexOf(currentIndex);
    if (pos != -1) {
      if (pos > 0) prev = _focusNodes[order[pos - 1]];
      if (pos < order.length - 1) {
        next = _focusNodes[order[pos + 1]];
      } else if (widget.mode == DateTimeMode.dateTime) {
        next = _focusNodes[_idxHour];
      }
    }
    return {'next': next, 'prev': prev};
  }

  double _calculateWidth(String text, TextStyle? style) {
    final effectiveStyle =
        style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle();

    final textPainter = TextPainter(
      text: TextSpan(text: text, style: effectiveStyle),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    final bool isDense = widget.decoration.isDense == true;
    final double padding = isDense ? 12.0 : 24.0;

    return textPainter.width + padding;
  }

  List<Widget> _buildDateSegments(
    TextStyle? style,
    TextStyle? separatorStyle,
    TextStyle? hintStyle,
    bool readOnly,
  ) {
    final dayFocus = _getFocusLogic(_idxDay);
    final monthFocus = _getFocusLogic(_idxMonth);
    final yearFocus = _getFocusLogic(_idxYear);
    final labels = _effectiveLabels;

    final dayWidth = _calculateWidth("000", style);
    final monthWidth = _calculateWidth("000", style);
    final yearWidth = _calculateWidth("00000", style);

    final dayField = _SegmentField(
      controller: _controllers[_idxDay],
      focusNode: _focusNodes[_idxDay],
      nextFocus: dayFocus['next'],
      prevFocus: dayFocus['prev'],
      width: dayWidth,
      hint: labels.hintDay,
      jumpLimit: 3,
      style: style,
      hintStyle: hintStyle,
      readOnly: readOnly,
      enabled: widget.enabled,
      onChanged: _propagateChange,
      onPaste: _handlePaste,
    );

    final monthField = _SegmentField(
      controller: _controllers[_idxMonth],
      focusNode: _focusNodes[_idxMonth],
      nextFocus: monthFocus['next'],
      prevFocus: monthFocus['prev'],
      width: monthWidth,
      hint: labels.hintMonth,
      jumpLimit: 1,
      style: style,
      hintStyle: hintStyle,
      readOnly: readOnly,
      enabled: widget.enabled,
      onChanged: _propagateChange,
      onPaste: _handlePaste,
    );

    final yearField = _SegmentField(
      controller: _controllers[_idxYear],
      focusNode: _focusNodes[_idxYear],
      nextFocus: yearFocus['next'],
      prevFocus: yearFocus['prev'],
      width: yearWidth,
      hint: labels.hintYear,
      maxLen: 4,
      style: style,
      hintStyle: hintStyle,
      readOnly: readOnly,
      enabled: widget.enabled,
      onChanged: _propagateChange,
      onPaste: _handlePaste,
    );

    final separator = widget.dateSeparatorWidget ??
        Text(widget.dateSeparator, style: separatorStyle);

    return switch (widget.dateOrder) {
      DateFieldOrder.dmy => [
          dayField,
          separator,
          monthField,
          separator,
          yearField
        ],
      DateFieldOrder.mdy => [
          monthField,
          separator,
          dayField,
          separator,
          yearField
        ],
      DateFieldOrder.ymd => [
          yearField,
          separator,
          monthField,
          separator,
          dayField
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? Theme.of(context).textTheme.bodyLarge;
    final hintStyle = widget.segmentHintStyle ??
        style?.copyWith(color: Colors.grey.shade300) ??
        const TextStyle(color: Colors.grey);
    final separatorStyle = style?.copyWith(color: Colors.grey.shade400);
    final labels = _effectiveLabels;

    final hourWidth = _calculateWidth(labels.hintHour, style);
    final minWidth = _calculateWidth(labels.hintMinute, style);

    Widget? buildSuffix() {
      List<Widget> icons = [];
      if (widget.clearable &&
          widget.state.value != null &&
          widget.enabled &&
          !widget.readOnly) {
        icons.add(
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: Colors.grey),
            onPressed: _clearValue,
            tooltip: labels.tooltipClear,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        );
        if (widget.showPickerIcon) icons.add(const SizedBox(width: 8));
      }
      if (widget.showPickerIcon) {
        icons.add(
          IconButton(
            icon: Icon(widget.mode.icon),
            onPressed: widget.enabled && !widget.readOnly ? _openPicker : null,
            tooltip: labels.tooltipPick,
          ),
        );
      }
      if (icons.isEmpty) return null;
      if (icons.length == 1) return icons.first;
      return Row(mainAxisSize: MainAxisSize.min, children: icons);
    }

    final bool areFieldsReadOnly = widget.readOnly || !widget.editable;

    return InputDecorator(
      isFocused: _isFocused,
      decoration: widget.decoration.copyWith(
        errorText: widget.state.errorText,
        enabled: widget.enabled,
        suffixIcon: buildSuffix(),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.mode != DateTimeMode.time)
                ..._buildDateSegments(
                    style, separatorStyle, hintStyle, areFieldsReadOnly),
              if (widget.mode == DateTimeMode.dateTime) Container(width: 12),
              if (widget.mode != DateTimeMode.date) ...[
                _SegmentField(
                  controller: _controllers[_idxHour],
                  focusNode: _focusNodes[_idxHour],
                  nextFocus: _focusNodes[_idxMin],
                  prevFocus: widget.mode == DateTimeMode.dateTime
                      ? _focusNodes[_idxYear]
                      : null,
                  width: hourWidth,
                  hint: labels.hintHour,
                  jumpLimit: 2,
                  style: style,
                  hintStyle: hintStyle,
                  readOnly: areFieldsReadOnly,
                  enabled: widget.enabled,
                  onChanged: _propagateChange,
                  onPaste: _handlePaste,
                ),
                widget.timeSeparatorWidget ??
                    Text(widget.timeSeparator, style: separatorStyle),
                _SegmentField(
                  controller: _controllers[_idxMin],
                  focusNode: _focusNodes[_idxMin],
                  prevFocus: _focusNodes[_idxHour],
                  width: minWidth,
                  hint: labels.hintMinute,
                  jumpLimit: 5,
                  style: style,
                  hintStyle: hintStyle,
                  readOnly: areFieldsReadOnly,
                  enabled: widget.enabled,
                  onChanged: _propagateChange,
                  onPaste: _handlePaste,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPicker() async {
    if (widget.readOnly || !widget.enabled) return;
    final labels = _effectiveLabels;
    final initialDate = widget.state.value ?? DateTime.now();
    DateTime? pickedDate;

    if (widget.mode == DateTimeMode.time) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initialDate),
        helpText: labels.tooltipPick,
      );
      if (time != null) {
        final now = DateTime.now();
        pickedDate =
            DateTime(now.year, now.month, now.day, time.hour, time.minute);
      }
    } else {
      final date = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: widget.firstDate ?? DateTime(1900),
        lastDate: widget.lastDate ?? DateTime(2100),
        helpText: labels.tooltipPick,
      );
      if (!mounted) return;
      if (date != null) {
        if (widget.mode == DateTimeMode.dateTime) {
          if (!mounted) return;
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(initialDate),
            helpText: labels.tooltipPick,
          );
          if (time != null) {
            pickedDate = DateTime(
                date.year, date.month, date.day, time.hour, time.minute);
          }
        } else {
          pickedDate = date;
        }
      }
    }

    if (pickedDate != null) {
      _initializeValues(pickedDate);
      widget.state.didChange(pickedDate);
      if (widget.onChanged != null) widget.onChanged!(pickedDate);
    }
  }
}

class _SegmentField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final FocusNode? prevFocus;
  final double width;
  final String hint;
  final int maxLen;
  final int? jumpLimit;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final bool readOnly;
  final bool enabled;
  final VoidCallback onChanged;
  final bool Function(String) onPaste;

  const _SegmentField({
    required this.controller,
    required this.focusNode,
    this.nextFocus,
    this.prevFocus,
    required this.width,
    required this.hint,
    this.maxLen = 2,
    this.jumpLimit,
    this.style,
    this.hintStyle,
    required this.readOnly,
    required this.enabled,
    required this.onChanged,
    required this.onPaste,
  });

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace &&
            controller.text.isEmpty &&
            prevFocus != null) {
          prevFocus!.requestFocus();
        }
      },
      child: SizedBox(
        width: width,
        child: TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: style,
          readOnly: readOnly,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            counterText: "",
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
            hintStyle: hintStyle,
          ),
          inputFormatters: [
            LengthLimitingTextInputFormatter(20),
            FilteringTextInputFormatter.allow(RegExp(r'[0-9:/\-.]')),
          ],
          onTap: () {
            if (controller.text.isNotEmpty && !readOnly && enabled) {
              controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              );
            }
          },
          onChanged: (val) {
            if (readOnly) return;

            if (val.length > maxLen || val.contains(RegExp(r'[/\-.:]'))) {
              bool pasteHandled = onPaste(val);

              if (!pasteHandled) {
                controller.text = "";
                controller.selection = const TextSelection.collapsed(offset: 0);
              }
              return;
            }

            if (val.isNotEmpty && int.tryParse(val) == null) {
              controller.text = "";
              return;
            }

            if (val.length == maxLen) {
              if (nextFocus != null) {
                nextFocus!.requestFocus();
              } else {
                focusNode.unfocus();
              }
            } else if (jumpLimit != null && val.isNotEmpty) {
              final digit = int.tryParse(val);
              if (digit != null && digit > jumpLimit!) {
                controller.text = val.padLeft(maxLen, '0');
                controller.selection =
                    TextSelection.collapsed(offset: controller.text.length);
                if (nextFocus != null) nextFocus!.requestFocus();
              }
            }
            onChanged();
          },
        ),
      ),
    );
  }
}
