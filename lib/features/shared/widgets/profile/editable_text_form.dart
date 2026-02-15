import 'package:flutter/material.dart';

class CustomProfileField extends StatefulWidget {
  final String label;
  final String hint;
  final bool isRequired;
  final int? maxLength;
  final int maxLines;
  final String? initialValue;
  final Function(String)? onChanged;
  final TextEditingController? controller; // Add this
  final bool showScrollbar; // 1. Added this toggle

  const CustomProfileField({
    super.key,
    required this.label,
    required this.hint,
    this.isRequired = false,
    this.maxLength,
    this.maxLines = 1,
    this.initialValue,
    this.controller,
    this.onChanged,
    this.showScrollbar = false, // Default is false
  });

  @override
  State<CustomProfileField> createState() => _CustomProfileFieldState();
}

class _CustomProfileFieldState extends State<CustomProfileField> {
  late TextEditingController _controller;
  final ScrollController _scrollController = ScrollController(); // Add this
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);

    // 3. Listener to update character count UI
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() => _isFocused = hasFocus);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xffD0D0D0)),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. The Label: Fixed inside at the top
              // Instead of a simple Text(widget.label), use Text.rich
              Text.rich(
                TextSpan(
                  text: widget.label, // The main label text
                  style: const TextStyle(
                    color: Color(0xffA0A0A0), // Your default grey
                    fontSize: 18,
                    fontFamily: 'pretendard',
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    if (widget.isRequired)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: Colors.red, // Specifically makes the star red
                          fontSize: 13,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2), // Small gap between label and input
              // 4. Conditional Scrollbar wrapping the Field
              widget.showScrollbar
                  ? SizedBox(
                      height:
                          widget.maxLines *
                          24.0, // Constrain height for scroll to work
                      child: RawScrollbar(
                        controller: _scrollController,
                        thumbVisibility:
                            true, // Always visible like your screenshot
                        thickness: 4,
                        radius: const Radius.circular(8),
                        thumbColor: const Color(0xff000000),
                        child: _buildTextField(),
                      ),
                    )
                  : _buildTextField(),
              // Optional: Show character count only for Introduction (maxLines > 1)
              if (widget.maxLength != null && widget.maxLines > 1)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    "${_controller.text.length}/${widget.maxLength}",
                    style: const TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Refactored TextField to avoid duplication
  Widget _buildTextField() {
    return TextFormField(
      controller: _controller,
      scrollController: widget.showScrollbar
          ? _scrollController
          : null, // 5. Assign controller
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      style: const TextStyle(
        fontSize: 16,
        color: Colors.black,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
        counterText: "",
      ),
    );
  }
}
