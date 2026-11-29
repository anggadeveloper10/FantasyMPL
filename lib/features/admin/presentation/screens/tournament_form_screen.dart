import 'package:flutter/material.dart';

import '../../models/admin_competition_model.dart';

class TournamentFormScreen extends StatefulWidget {
  const TournamentFormScreen({super.key, this.tournament});

  final AdminTournamentModel? tournament;

  @override
  State<TournamentFormScreen> createState() => _TournamentFormScreenState();
}

class _TournamentFormScreenState extends State<TournamentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _slugController;
  late final TextEditingController _descriptionController;

  static const _purple = Color(0xFF9B83FF);
  static const _types = {
    'MPL': 'MPL',
    'MDL': 'MDL',
    'INTERNATIONAL': 'International',
    'OTHER': 'Other',
  };

  String _type = 'MPL';
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final tournament = widget.tournament;
    _isEditing = tournament != null;
    _nameController = TextEditingController(text: tournament?.name ?? '');
    _slugController = TextEditingController(text: tournament?.slug ?? '');
    _descriptionController = TextEditingController(
      text: tournament?.description ?? '',
    );
    _type = tournament?.type ?? 'MPL';
    _nameController.addListener(_updateSlug);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_updateSlug)
      ..dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateSlug() {
    if (_isEditing) return;
    final slug = _slugify(_nameController.text);
    if (_slugController.text == slug) return;
    _slugController.value = TextEditingValue(
      text: slug,
      selection: TextSelection.collapsed(offset: slug.length),
    );
  }

  String _slugify(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      AdminTournamentModel(
        id: widget.tournament?.id ?? '',
        name: _nameController.text.trim(),
        slug: _slugify(_slugController.text),
        type: _type,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        seasons: widget.tournament?.seasons ?? const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Edit Tournament' : 'New Tournament'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_nameController, 'Tournament Name'),
            const SizedBox(height: 14),
            _field(_slugController, 'Slug'),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _types.containsKey(_type) ? _type : 'OTHER',
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Tournament Type'),
              items: _types.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 6,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Description (optional)'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _purple,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  _isEditing ? 'SAVE CHANGES' : 'CREATE TOURNAMENT',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      validator: (value) {
        if (value == null || value.trim().length < 3) {
          return '$label minimal 3 karakter';
        }
        return null;
      },
      decoration: _decoration(label),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF9293A5)),
      filled: true,
      fillColor: const Color(0xFF191A27),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
    );
  }
}
