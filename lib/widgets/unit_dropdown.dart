import 'package:flutter/material.dart';

import '../models/queue_models.dart';

class UnitDropdown extends StatelessWidget {
  final RateUnit value;
  final ValueChanged<RateUnit> onChanged;

  const UnitDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<RateUnit>(
      value: value,
      items: RateUnit.values
          .map(
            (unit) => DropdownMenuItem(
              value: unit,
              child: Text(unit.label),
            ),
          )
          .toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
      decoration: const InputDecoration(labelText: 'Unidad'),
    );
  }
}
