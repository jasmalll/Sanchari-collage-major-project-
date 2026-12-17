import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Editable state of one traveler; owned and disposed by the booking screen.
class TravelerFields {
  final name = TextEditingController();
  final age = TextEditingController();
  final phone = TextEditingController();
  final emergency = TextEditingController();
  String? gender;

  /// Call only after the form has validated.
  TravelerInput toInput() => TravelerInput(
        fullName: name.text.trim(),
        age: int.parse(age.text.trim()),
        gender: gender!,
        phone: phone.text.trim(),
        emergencyContact: emergency.text.trim(),
      );

  void dispose() {
    name.dispose();
    age.dispose();
    phone.dispose();
    emergency.dispose();
  }
}

class TravelerFormCard extends StatelessWidget {
  const TravelerFormCard(
      {super.key, required this.number, required this.fields});

  final int number;
  final TravelerFields fields;

  static String? _age(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    return age == null || age < 1 || age > 120
        ? 'Enter an age from 1 to 120'
        : null;
  }

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text('Traveler $number',
                  style: Theme.of(context).textTheme.titleMedium),
              SanchariTextField(
                  label: 'Full name',
                  controller: fields.name,
                  validator: Validators.fullName),
              SanchariTextField(
                  label: 'Age',
                  controller: fields.age,
                  keyboardType: TextInputType.number,
                  validator: _age),
              FormField<String>(
                initialValue: fields.gender,
                validator: (v) => v == null ? 'Select a gender' : null,
                builder: (state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: AppSpacing.sm, children: [
                      for (final g in const ['Male', 'Female', 'Other'])
                        ChoiceChip(
                          label: Text(g),
                          selected: state.value == g.toLowerCase(),
                          onSelected: (_) {
                            fields.gender = g.toLowerCase();
                            state.didChange(fields.gender);
                          },
                        ),
                    ]),
                    if (state.hasError)
                      Text(state.errorText!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                  ],
                ),
              ),
              SanchariTextField(
                  label: 'Mobile number',
                  controller: fields.phone,
                  keyboardType: TextInputType.phone,
                  validator: Validators.requiredPhone),
              SanchariTextField(
                  label: 'Emergency contact (optional)',
                  controller: fields.emergency),
            ],
          ),
        ),
      );
}
