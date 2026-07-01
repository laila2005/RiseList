import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';

class WidgetSettingsScreen extends ConsumerStatefulWidget {
  const WidgetSettingsScreen({super.key});

  @override
  ConsumerState<WidgetSettingsScreen> createState() => _WidgetSettingsScreenState();
}

class _WidgetSettingsScreenState extends ConsumerState<WidgetSettingsScreen> {
  Color _bgColor = Colors.black87;
  Color _textColor = Colors.white;
  double _opacity = 0.8;
  double _cornerRadius = 16.0;
  String _taskScope = 'today';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _bgColor = Color(prefs.getInt('widget_bg_color') ?? Colors.black87.value);
      _textColor = Color(prefs.getInt('widget_text_color') ?? Colors.white.value);
      _opacity = prefs.getDouble('widget_opacity') ?? 0.8;
      _cornerRadius = prefs.getDouble('widget_corner_radius') ?? 16.0;
      _taskScope = prefs.getString('widget_task_scope') ?? 'today';
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('widget_bg_color', _bgColor.value);
    await prefs.setInt('widget_text_color', _textColor.value);
    await prefs.setDouble('widget_opacity', _opacity);
    await prefs.setDouble('widget_corner_radius', _cornerRadius);
    await prefs.setString('widget_task_scope', _taskScope);

    await HomeWidget.saveWidgetData<int>('widget_bg_color', _bgColor.value);
    await HomeWidget.saveWidgetData<int>('widget_text_color', _textColor.value);
    await HomeWidget.saveWidgetData<double>('widget_opacity', _opacity);
    await HomeWidget.saveWidgetData<double>('widget_corner_radius', _cornerRadius);
    await HomeWidget.saveWidgetData<String>('widget_task_scope', _taskScope);

    await HomeWidget.updateWidget(name: 'VocaListWidgetProvider');
    await HomeWidget.updateWidget(name: 'VocaWidgetProvider');
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Widget preferences saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Widget Customization')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _bgColor.withValues(alpha: _opacity),
              borderRadius: BorderRadius.circular(_cornerRadius),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task List Preview',
                  style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: _textColor, size: 20),
                    const SizedBox(width: 8),
                    Text('Buy groceries', style: TextStyle(color: _textColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: _textColor, size: 20),
                    const SizedBox(width: 8),
                    Text('Call mom', style: TextStyle(color: _textColor)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Background Color', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Colors.black, Colors.black87, Colors.grey.shade900, Colors.grey.shade800,
              Colors.white, Colors.grey.shade200, Colors.grey.shade400,
              Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
              Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
              Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
              Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
              Colors.brown, Colors.blueGrey
            ].map((color) => GestureDetector(
              onTap: () => setState(() => _bgColor = color),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: _bgColor == color ? Colors.blue : Colors.grey.shade400, width: _bgColor == color ? 3 : 1),
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Text Color', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Colors.white, Colors.grey.shade200, Colors.grey.shade400,
              Colors.black, Colors.black87, Colors.grey.shade900, Colors.grey.shade800,
              Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
              Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
              Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
              Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
              Colors.brown, Colors.blueGrey
            ].map((color) => GestureDetector(
              onTap: () => setState(() => _textColor = color),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: _textColor == color ? Colors.blue : Colors.grey.shade400, width: _textColor == color ? 3 : 1),
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
          Text('Background Opacity: ${(_opacity * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: _opacity,
            min: 0.0,
            max: 1.0,
            onChanged: (val) => setState(() => _opacity = val),
          ),
          const SizedBox(height: 12),
          Text('Corner Radius: ${_cornerRadius.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: _cornerRadius,
            min: 0.0,
            max: 32.0,
            onChanged: (val) => setState(() => _cornerRadius = val),
          ),
          const SizedBox(height: 24),
          const Text('Tasks to show', style: TextStyle(fontWeight: FontWeight.bold)),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'today', label: Text('Today Only')),
              ButtonSegment(value: 'all', label: Text('All Pending')),
            ],
            selected: {_taskScope},
            onSelectionChanged: (set) => setState(() => _taskScope = set.first),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _savePreferences,
            child: const Text('Save & Apply to Widget'),
          ),
        ],
      ),
    );
  }
}
