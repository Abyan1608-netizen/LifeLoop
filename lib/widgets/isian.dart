import 'package:flutter/material.dart';

/// Kolom isian dengan label di atasnya. Bila [sandi] true, ada tombol lihat/sembunyikan.
class Isian extends StatefulWidget {
  const Isian({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.bantuan,
    this.sandi = false,
    this.keyboardType,
    this.validator,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? bantuan;
  final bool sandi;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  @override
  State<Isian> createState() => _IsianState();
}

class _IsianState extends State<Isian> {
  bool _tersembunyi = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.sandi && _tersembunyi,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.sandi
                ? IconButton(
                    tooltip: _tersembunyi
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _tersembunyi
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _tersembunyi = !_tersembunyi),
                  )
                : null,
          ),
        ),
        if (widget.bantuan != null) ...[
          const SizedBox(height: 4),
          Text(widget.bantuan!, style: const TextStyle(fontSize: 13)),
        ],
      ],
    );
  }
}
