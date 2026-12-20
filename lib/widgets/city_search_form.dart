import 'package:flutter/material.dart';

import '../core/validators.dart';

/// The search bar on the home screen: a Form with one TextFormField, so the
/// city name is validated before any request is sent.
class CitySearchForm extends StatelessWidget {
  const CitySearchForm({
    super.key,
    required this.formKey,
    required this.controller,
    required this.onSubmitted,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  void _submit() {
    if (formKey.currentState?.validate() ?? false) {
      onSubmitted(controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: controller,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              validator: Validators.cityName,
              onFieldSubmitted: (String value) => _submit(),
              decoration: const InputDecoration(
                hintText: 'City name, for example Cairo',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Search'),
            ),
          ),
        ],
      ),
    );
  }
}
