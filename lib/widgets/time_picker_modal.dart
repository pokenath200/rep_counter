import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TimePickerModal extends StatefulWidget {
  final int initialSeconds;
  final Function(int) onTimeSet;

  const TimePickerModal({
    super.key,
    required this.initialSeconds,
    required this.onTimeSet,
  });

  @override
  State<TimePickerModal> createState() => _TimePickerModalState();
}

class _TimePickerModalState extends State<TimePickerModal> {
  late int hours;
  late int minutes;
  late int seconds;

  @override
  void initState() {
    super.initState();
    hours = widget.initialSeconds ~/ 3600;
    minutes = (widget.initialSeconds % 3600) ~/ 60;
    seconds = widget.initialSeconds % 60;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 350,
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Set Timer",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPicker(
                      value: hours,
                      maxValue: 24,
                      label: "h",
                      onChanged: (value) => hours = value,
                      isDark: isDark,
                    ),
                    _buildPicker(
                      value: minutes,
                      maxValue: 60,
                      label: "m",
                      onChanged: (value) => minutes = value,
                      isDark: isDark,
                    ),
                    _buildPicker(
                      value: seconds,
                      maxValue: 60,
                      label: "s",
                      onChanged: (value) => seconds = value,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      final totalSeconds = hours * 3600 + minutes * 60 + seconds;
                      widget.onTimeSet(totalSeconds);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Set Time",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPicker({
    required int value,
    required int maxValue,
    required String label,
    required Function(int) onChanged,
    required bool isDark,
  }) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            child: CupertinoPicker(
              itemExtent: 40,
              scrollController: FixedExtentScrollController(initialItem: value),
              onSelectedItemChanged: onChanged,
              children: List.generate(
                maxValue,
                (i) => Center(
                  child: Text(
                    i.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}