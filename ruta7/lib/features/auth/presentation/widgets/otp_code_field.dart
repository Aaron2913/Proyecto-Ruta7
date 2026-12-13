import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_motion.dart';

class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    this.onChanged,
    this.hasError = false,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool hasError;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField>
    with SingleTickerProviderStateMixin {
  final _focusNode = FocusNode();
  late final AnimationController _shakeController;
  late final Animation<double> _shake;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: AppMotion.shake,
    );
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -5, end: 5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 5, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: AppMotion.easeOut),
    );
    widget.controller.addListener(_refresh);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant OtpCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
    if (!oldWidget.hasError && widget.hasError) _shakeOnError();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
      widget.onChanged?.call(widget.controller.text);
    }
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  void _shakeOnError() {
    if (MediaQuery.of(context).disableAnimations) return;
    _shakeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final digits = widget.controller.text;

    return Semantics(
      label: 'Código de verificación de seis dígitos',
      liveRegion: widget.hasError,
      value: widget.hasError ? 'Hay un error en el código ingresado' : null,
      child: AnimatedBuilder(
        animation: _shake,
        child: GestureDetector(
          onTap: _focusNode.requestFocus,
          child: SizedBox(
            height: 62,
            child: Stack(
              children: [
                Row(
                  children: List.generate(6, (index) {
                    final value = index < digits.length ? digits[index] : '';
                    final focused = _focusNode.hasFocus &&
                        index == digits.length.clamp(0, 5);
                    final borderColor = widget.hasError
                        ? theme.colorScheme.error
                        : focused
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant;
                    return Expanded(
                      child: AnimatedContainer(
                        duration:
                            AppMotion.durationFor(context, AppMotion.base),
                        curve: AppMotion.easeOut,
                        height: 58,
                        margin: EdgeInsets.only(right: index == 5 ? 0 : 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          border: Border.all(
                            color: borderColor,
                            width: widget.hasError || focused ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          value,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.02,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: const TextStyle(color: Colors.transparent),
                      cursorColor: Colors.transparent,
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        builder: (context, child) => Transform.translate(
          offset: Offset(_shake.value, 0),
          child: child,
        ),
      ),
    );
  }
}
