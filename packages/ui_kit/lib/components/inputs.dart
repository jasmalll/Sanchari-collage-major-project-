import 'package:material_ui/material_ui.dart';

class SanchariTextField extends StatelessWidget {
  const SanchariTextField({super.key, required this.label, this.controller, this.validator, this.onChanged, this.keyboardType, this.obscureText = false, this.suffixIcon, this.enabled = true, this.prefixIcon, this.textInputAction = TextInputAction.next, this.onSubmitted, this.autofillHints});

  final IconData? prefixIcon;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator,
        onChanged: onChanged,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: enabled,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        autofillHints: enabled ? autofillHints : null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(labelText: label, suffixIcon: suffixIcon, prefixIcon: prefixIcon == null ? null : Icon(prefixIcon)),
      );
}

class SanchariPasswordField extends StatefulWidget {
  const SanchariPasswordField({super.key, this.label = 'Password', this.controller, this.validator, this.textInputAction = TextInputAction.next, this.onSubmitted});

  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;

  @override
  State<SanchariPasswordField> createState() => _PasswordState();
}

class _PasswordState extends State<SanchariPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => SanchariTextField(
        label: widget.label,
        controller: widget.controller,
        validator: widget.validator,
        obscureText: _hidden,
        prefixIcon: Icons.lock_outline,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      );
}

class SanchariSearchField extends StatefulWidget {
  const SanchariSearchField({super.key, this.hint = 'Search', this.onChanged});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  State<SanchariSearchField> createState() => _SearchState();
}

class _SearchState extends State<SanchariSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String value) {
    setState(() {});
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _controller,
        onChanged: _changed,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _controller.clear();
                    _changed('');
                  },
                ),
        ),
      );
}
