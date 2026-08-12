import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'glow_container.dart';

class OtpInputGrid extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;

  const OtpInputGrid({
    super.key,
    this.length = 6,
    required this.onCompleted,
  });

  @override
  State<OtpInputGrid> createState() => _OtpInputGridState();
}

class _OtpInputGridState extends State<OtpInputGrid> {
  late List<FocusNode> _focusNodes;
  late List<TextEditingController> _controllers;
  int _focusedIndex = -1;

  @override
  void initState() {
    super.initState();
    _focusNodes = List.generate(widget.length, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) {
          setState(() => _focusedIndex = index);
        } else if (_focusedIndex == index) {
          setState(() => _focusedIndex = -1);
        }
      });
      return node;
    });

    _controllers = List.generate(widget.length, (_) => TextEditingController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNodes[0]);
    });
  }

  @override
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        _focusNodes[index].unfocus();
        _checkCompletion();
      }
    }
  }

  void _checkCompletion() {
    String currentOtp = _controllers.map((c) => c.text).join();
    if (currentOtp.length == widget.length) {
      widget.onCompleted(currentOtp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        bool isActive = _focusedIndex == index;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: GlowContainer(
              isGlowActive: isActive,
              glowColor: AppTheme.primary,
              borderRadius: 14, // Matches input fields per design specs
              backgroundColor: AppTheme.surfacePrimary,
              border: Border.all(
                color: isActive ? AppTheme.primary : AppTheme.border,
                width: 1,
              ),
              child: RawKeyboardListener(
                focusNode: FocusNode(), // Dummy node to intercept events
                onKey: (event) {
                  if (event is RawKeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace &&
                      _controllers[index].text.isEmpty &&
                      index > 0) {
                    FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
                  }
                },
                child: TextField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  style: AppTheme.titleMd.copyWith(color: AppTheme.textOnSurface),
                  cursorColor: AppTheme.primary,
                  decoration: const InputDecoration(
                    counterText: "",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (val) => _onChanged(val, index),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}