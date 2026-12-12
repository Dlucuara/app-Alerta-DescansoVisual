import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A one-time code input drawn as one box per digit. A single invisible
/// text field underneath takes the typing, pasting and the system's code
/// autofill; [onCompleted] fires when every box is filled.
class CodeField extends StatefulWidget {
  const CodeField({
    super.key,
    required this.controller,
    required this.label,
    this.length = 6,
    this.enabled = true,
    this.autofocus = true,
    this.errorText,
    this.onCompleted,
    this.fieldKey,
  });

  final TextEditingController controller;

  /// Read by screen readers.
  final String label;
  final int length;
  final bool enabled;
  final bool autofocus;
  final String? errorText;
  final VoidCallback? onCompleted;

  /// Key of the underlying text field (for tests).
  final Key? fieldKey;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _complete(String value) {
    if (value.length == widget.length) widget.onCompleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = widget.controller.text;
    final error = widget.errorText;
    const gap = 8.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size =
                ((constraints.maxWidth - gap * (widget.length - 1)) /
                        widget.length)
                    .clamp(32.0, 52.0);
            return Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      _box(theme, i, text, size, error != null),
                    ],
                  ],
                ),
                // Invisible, but takes the taps and the keyboard.
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      key: widget.fieldKey,
                      controller: widget.controller,
                      focusNode: _focus,
                      autofocus: widget.autofocus,
                      enabled: widget.enabled,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(widget.length),
                      ],
                      showCursor: false,
                      enableInteractiveSelection: false,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.label,
                      ),
                      onChanged: _complete,
                      onSubmitted: _complete,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }

  Widget _box(ThemeData theme, int i, String text, double size, bool error) {
    final scheme = theme.colorScheme;
    final digit = i < text.length ? text[i] : '';
    final current = _focus.hasFocus && widget.enabled && i == text.length;
    final color = error
        ? scheme.error
        : current
        ? scheme.primary
        : scheme.outline;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size * 1.2,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: current ? 2 : 1),
        ),
        child: Text(
          digit,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
