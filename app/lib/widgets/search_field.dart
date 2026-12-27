import 'package:flutter/material.dart';

/// ช่องค้นหา พิมพ์แล้วเรียก onChanged ทันที มีปุ่มล้างคำค้น
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  void _onChanged(String text) {
    setState(() {}); // ให้ปุ่มล้างโผล่หรือหายตามว่ามีข้อความไหม
    widget.onChanged(text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(tooltip: 'ล้างคำค้น', icon: const Icon(Icons.close), onPressed: _clear),
      ),
    );
  }
}
