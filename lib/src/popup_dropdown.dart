import 'package:flutter/material.dart';

/// A highly customizable popup dropdown widget with form validation support.
///
/// [PopupDropdown] wraps Flutter's [PopupMenuButton] with a polished trigger
/// field that supports titles, hints, validation, error states, icons, and
/// disabled/enabled states — all with no external dependencies.
///
/// Example — Basic:
/// ```dart
/// PopupDropdown<String>(
///   items: ['Apple', 'Banana', 'Cherry'],
///   labelExtractor: (item) => item,
///   hint: 'Select a fruit',
///   selectedItem: _selected,
///   onSelected: (val) => setState(() => _selected = val),
/// )
/// ```
///
/// Example — With form validation:
/// ```dart
/// PopupDropdown<Category>(
///   title: 'Category',
///   isRequired: true,
///   items: categories,
///   labelExtractor: (c) => c.name,
///   selectedItem: _category,
///   onSelected: (c) => setState(() => _category = c),
///   validator: (val) => val == null ? 'Please select a category' : null,
///   autovalidateMode: AutovalidateMode.onUserInteraction,
/// )
/// ```
class PopupDropdown<T> extends StatefulWidget {
  // ── Data ──────────────────────────────────────────────────────────────────

  /// List of items to display in the popup menu.
  final List<T> items;

  /// Extracts the display string from each item.
  final String Function(T item) labelExtractor;

  /// The currently selected item (null means nothing selected).
  final T? selectedItem;

  /// Called when the user selects an item.
  final void Function(T item)? onSelected;

  // ── Label / Hint / Title ──────────────────────────────────────────────────

  /// Optional label shown above the trigger field.
  final String? title;

  /// Placeholder text shown when no item is selected.
  final String hint;

  /// Appends a red `*` to the title when true.
  final bool isRequired;

  // ── Styling — trigger field ───────────────────────────────────────────────

  /// Fill color of the trigger field container.
  final Color? fillColor;

  /// Border color in normal state.
  final Color? borderColor;

  /// Border color when the field has an error.
  final Color? errorBorderColor;

  /// Border color when the popup is open (future use / custom child).
  final Color? focusedBorderColor;

  /// Corner radius for both the trigger field and the popup menu.
  final double borderRadius;

  /// Border width. Defaults to `1.5` normally, `1` on error.
  final double? borderWidth;

  /// Height of the trigger field.
  final double height;

  /// Padding around the entire widget (title + field).
  final EdgeInsetsGeometry? padding;

  /// Horizontal padding inside the trigger field.
  final EdgeInsetsGeometry fieldContentPadding;

  // ── Styling — text ────────────────────────────────────────────────────────

  /// Style for the title label.
  final TextStyle? titleStyle;

  /// Style for the hint text.
  final TextStyle? hintStyle;

  /// Style for the selected item text.
  final TextStyle? selectedStyle;

  /// Style for each item in the popup list.
  final TextStyle? itemStyle;

  /// Style for the selected item inside the popup list.
  final TextStyle? selectedItemStyle;

  // ── Styling — icon ────────────────────────────────────────────────────────

  /// Icon shown at the trailing end of the trigger field.
  final IconData suffixIcon;

  /// Color of the suffix icon.
  final Color? suffixIconColor;

  /// Whether the suffix icon rotates 180° when open.
  final bool rotateSuffixIcon;

  // ── Popup menu settings ───────────────────────────────────────────────────

  /// Pixel offset of the popup relative to the trigger. Default `Offset(0,4)`.
  final Offset offset;

  /// Override constraints for the popup menu.
  final BoxConstraints? menuConstraints;

  /// Maximum height of the popup list. Default `300`.
  final double maxMenuHeight;

  /// Background color of the popup menu.
  final Color? menuColor;

  /// Elevation of the popup menu.
  final double menuElevation;

  /// Height of each item row in the popup. Default `48`.
  final double itemHeight;

  /// Horizontal padding inside each item row.
  final EdgeInsetsGeometry itemPadding;

  /// Color of the check icon shown next to the selected item.
  final Color? selectedCheckColor;

  /// Whether to show a divider between items.
  final bool showDividers;

  /// Color of dividers between items.
  final Color? dividerColor;

  // ── Behavior ──────────────────────────────────────────────────────────────

  /// Whether the popup can be opened.
  final bool enabled;

  /// Optional tap handler for the trigger field when [enabled] is false.
  final VoidCallback? onTap;

  /// Opacity applied to the trigger when disabled.
  final double disabledOpacity;

  // ── Validation ────────────────────────────────────────────────────────────

  /// Validation function used when inside a [Form].
  final String? Function(T? value)? validator;

  /// When to auto-validate.
  final AutovalidateMode? autovalidateMode;

  // ── Advanced ──────────────────────────────────────────────────────────────

  /// Fully replaces the default trigger child with a custom widget.
  final Widget? customChild;

  /// Optional leading widget builder per item.
  final Widget? Function(T item)? itemLeadingBuilder;

  /// Optional trailing widget builder per item (overrides the check icon).
  final Widget? Function(T item, bool isSelected)? itemTrailingBuilder;

  const PopupDropdown({
    super.key,
    required this.items,
    required this.labelExtractor,
    this.selectedItem,
    this.onSelected,
    this.title,
    this.hint = 'Select an option',
    this.isRequired = false,
    this.fillColor,
    this.borderColor,
    this.errorBorderColor,
    this.focusedBorderColor,
    this.borderRadius = 12.0,
    this.borderWidth,
    this.height = 56.0,
    this.padding,
    this.fieldContentPadding =
        const EdgeInsets.symmetric(horizontal: 16),
    this.titleStyle,
    this.hintStyle,
    this.selectedStyle,
    this.itemStyle,
    this.selectedItemStyle,
    this.suffixIcon = Icons.keyboard_arrow_down_rounded,
    this.suffixIconColor,
    this.rotateSuffixIcon = true,
    this.offset = const Offset(0, 4),
    this.menuConstraints,
    this.maxMenuHeight = 300,
    this.menuColor,
    this.menuElevation = 3,
    this.itemHeight = 48,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 16),
    this.selectedCheckColor,
    this.showDividers = true,
    this.dividerColor,
    this.enabled = true,
    this.onTap,
    this.disabledOpacity = 0.6,
    this.validator,
    this.autovalidateMode,
    this.customChild,
    this.itemLeadingBuilder,
    this.itemTrailingBuilder,
  });

  @override
  State<PopupDropdown<T>> createState() => _PopupDropdownState<T>();
}

class _PopupDropdownState<T> extends State<PopupDropdown<T>>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _iconController;
  late Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _iconTurns = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _onMenuOpened() {
    setState(() => _isOpen = true);
    if (widget.rotateSuffixIcon) _iconController.forward();
  }

  void _onMenuClosed() {
    setState(() => _isOpen = false);
    if (widget.rotateSuffixIcon) _iconController.reverse();
  }

  bool get _isSelected => widget.selectedItem != null;

  bool _isSameItem(T item) {
    if (!_isSelected) return false;
    return widget.labelExtractor(widget.selectedItem as T) ==
        widget.labelExtractor(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: widget.padding ?? const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title ────────────────────────────────────────────────────────
          if (widget.title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title!,
                    style: widget.titleStyle ??
                        theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (widget.isRequired)
                    Text(
                      ' *',
                      style: widget.titleStyle?.copyWith(
                            color: theme.colorScheme.error,
                          ) ??
                          TextStyle(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                            fontSize:
                                theme.textTheme.bodyMedium?.fontSize ?? 14,
                          ),
                    ),
                ],
              ),
            ),

          // ── Popup + trigger ───────────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              return PopupMenuButton<T>(
                padding: EdgeInsets.zero,
                offset: widget.offset,
                enabled: widget.enabled,
                elevation: widget.menuElevation,
                color: widget.menuColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                ),
                constraints: widget.menuConstraints ??
                    BoxConstraints(
                      minWidth: constraints.maxWidth,
                      maxWidth: constraints.maxWidth,
                      maxHeight: widget.maxMenuHeight,
                    ),
                onOpened: _onMenuOpened,
                onCanceled: _onMenuClosed,
                onSelected: (T value) {
                  _onMenuClosed();
                  widget.onSelected?.call(value);
                },
                itemBuilder: (context) => List.generate(
                  widget.items.length,
                  (i) => _buildMenuItem(context, widget.items[i], i),
                ),
                child: widget.customChild ?? _buildTriggerField(context),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Trigger field ──────────────────────────────────────────────────────────

  Widget _buildTriggerField(BuildContext context) {
    return FormField<T>(
      key: ValueKey(widget.selectedItem),
      initialValue: widget.selectedItem,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (field) {
        final hasError = field.hasError;
        final theme = Theme.of(context);

        final effectiveBorderColor = hasError
            ? (widget.errorBorderColor ?? theme.colorScheme.error)
            : _isOpen
                ? (widget.focusedBorderColor ?? theme.colorScheme.primary)
                : (widget.borderColor ?? theme.dividerColor);

        final effectiveBorderWidth =
            widget.borderWidth ?? (_isOpen || hasError ? 1.5 : 1.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Container ─────────────────────────────────────────────────
            Opacity(
              opacity:
                  (widget.enabled || widget.onTap != null)
                      ? 1.0
                      : widget.disabledOpacity,
              child: GestureDetector(
                onTap: widget.onTap,
                child: Container(
                  width: double.infinity,
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: widget.fillColor ??
                        (widget.enabled
                            ? theme.inputDecorationTheme.fillColor ??
                                Colors.white
                            : theme.disabledColor.withOpacity(0.05)),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: effectiveBorderColor,
                      width: effectiveBorderWidth,
                    ),
                  ),
                  child: Padding(
                    padding: widget.fieldContentPadding,
                    child: Row(
                      children: [
                        // Text
                        Expanded(
                          child: Text(
                            _isSelected
                                ? widget.labelExtractor(
                                    widget.selectedItem as T)
                                : widget.hint,
                            style: _isSelected
                                ? (widget.selectedStyle ??
                                    theme.textTheme.bodyMedium)
                                : (widget.hintStyle ??
                                    theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.hintColor,
                                    )),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Suffix icon with rotation animation
                        widget.rotateSuffixIcon
                            ? RotationTransition(
                                turns: _iconTurns,
                                child: Icon(
                                  widget.suffixIcon,
                                  color: widget.suffixIconColor ??
                                      theme.hintColor,
                                  size: 24,
                                ),
                              )
                            : Icon(
                                widget.suffixIcon,
                                color: widget.suffixIconColor ??
                                    theme.hintColor,
                                size: 24,
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Error text ────────────────────────────────────────────────
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 14),
                child: Text(
                  field.errorText ?? '',
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ── Popup menu item ────────────────────────────────────────────────────────

  PopupMenuItem<T> _buildMenuItem(BuildContext context, T item, int index) {
    final theme = Theme.of(context);
    final isSelected = _isSameItem(item);
    final isLast = index == widget.items.length - 1;

    return PopupMenuItem<T>(
      value: item,
      padding: EdgeInsets.zero,
      height: widget.itemHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: widget.itemHeight,
            child: Padding(
              padding: widget.itemPadding,
              child: Row(
                children: [
                  // Optional leading
                  if (widget.itemLeadingBuilder != null) ...[
                    widget.itemLeadingBuilder!(item) ?? const SizedBox.shrink(),
                    const SizedBox(width: 10),
                  ],

                  // Label
                  Expanded(
                    child: Text(
                      widget.labelExtractor(item),
                      style: isSelected
                          ? (widget.selectedItemStyle ??
                              widget.itemStyle?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ) ??
                              theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ))
                          : (widget.itemStyle ??
                              theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.75),
                              )),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Trailing (custom or default check icon)
                  if (widget.itemTrailingBuilder != null)
                    widget.itemTrailingBuilder!(item, isSelected) ??
                        const SizedBox.shrink()
                  else if (isSelected)
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: widget.selectedCheckColor ??
                          theme.colorScheme.primary,
                    ),
                ],
              ),
            ),
          ),

          // Divider
          if (!isLast && widget.showDividers)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Divider(
                height: 1,
                thickness: 1,
                color: widget.dividerColor ?? theme.dividerColor,
              ),
            ),
        ],
      ),
    );
  }
}
