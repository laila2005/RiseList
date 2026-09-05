import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/app_localizations.dart';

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
      _bgColor = Color(prefs.getInt('widget_bg_color') ?? Colors.black87.toARGB32());
      _textColor = Color(prefs.getInt('widget_text_color') ?? Colors.white.toARGB32());
      _opacity = prefs.getDouble('widget_opacity') ?? 0.8;
      _cornerRadius = prefs.getDouble('widget_corner_radius') ?? 16.0;
      _taskScope = prefs.getString('widget_task_scope') ?? 'today';
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('widget_bg_color', _bgColor.toARGB32());
    await prefs.setInt('widget_text_color', _textColor.toARGB32());
    await prefs.setDouble('widget_opacity', _opacity);
    await prefs.setDouble('widget_corner_radius', _cornerRadius);
    await prefs.setString('widget_task_scope', _taskScope);

    await HomeWidget.saveWidgetData<int>('widget_bg_color', _bgColor.toARGB32());
    await HomeWidget.saveWidgetData<int>('widget_text_color', _textColor.toARGB32());
    await HomeWidget.saveWidgetData<double>('widget_opacity', _opacity);
    await HomeWidget.saveWidgetData<double>('widget_corner_radius', _cornerRadius);
    await HomeWidget.saveWidgetData<String>('widget_task_scope', _taskScope);

    await HomeWidget.updateWidget(name: 'VocaListWidgetProvider');
    await HomeWidget.updateWidget(name: 'VocaWidgetProvider');
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L.of(context).widgetSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(L.of(context).settingsWidgetCustomization)),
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
                  L.of(context).widgetPreview,
                  style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: _textColor, size: 20),
                    SizedBox(width: 8),
                    Text(L.of(context).widgetSampleOne, style: TextStyle(color: _textColor)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: _textColor, size: 20),
                    SizedBox(width: 8),
                    Text(L.of(context).widgetSampleTwo, style: TextStyle(color: _textColor)),
                  ],
                )
              ],
            ),
          ),
          SizedBox(height: 32),
          Text(L.of(context).widgetBackgroundColor, style: TextStyle(fontWeight: FontWeight.bold)),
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
          SizedBox(height: 24),
          Text(L.of(context).widgetTextColor, style: TextStyle(fontWeight: FontWeight.bold)),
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
          Text(L.of(context).widgetOpacity((_opacity * 100).toInt()), style: TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: _opacity,
            min: 0.0,
            max: 1.0,
            onChanged: (val) => setState(() => _opacity = val),
          ),
          const SizedBox(height: 12),
          Text(L.of(context).widgetCornerRadius(_cornerRadius.toInt()), style: TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: _cornerRadius,
            min: 0.0,
            max: 32.0,
            onChanged: (val) => setState(() => _cornerRadius = val),
          ),
          SizedBox(height: 24),
          Text(L.of(context).widgetTasksToShow, style: TextStyle(fontWeight: FontWeight.bold)),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'today', label: Text(L.of(context).widgetTodayOnly)),
              ButtonSegment(value: 'all', label: Text(L.of(context).widgetAllPending)),
            ],
            selected: {_taskScope},
            onSelectionChanged: (set) => setState(() => _taskScope = set.first),
          ),
          SizedBox(height: 32),
          FilledButton(
            onPressed: _savePreferences,
            child: Text(L.of(context).widgetSaveApply),
          ),
        ],
      ),
    );
  }
}
