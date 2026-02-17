/// A highly customizable popup dropdown widget for Flutter with form
/// validation, animated icon, error states, and zero external dependencies.
///
/// Quick start:
/// ```dart
/// import 'package:popup_dropdown/popup_dropdown.dart';
///
/// PopupDropdown<String>(
///   items: ['Option A', 'Option B', 'Option C'],
///   labelExtractor: (item) => item,
///   hint: 'Pick one',
///   selectedItem: _value,
///   onSelected: (v) => setState(() => _value = v),
/// )
/// ```
library popup_dropdown;

export 'src/popup_dropdown.dart';
