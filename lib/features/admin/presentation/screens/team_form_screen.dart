import 'package:flutter/material.dart';

import '../../models/admin_team_model.dart';

class TeamFormScreen extends StatefulWidget {
  final AdminTeamModel? team;

  const TeamFormScreen({super.key, this.team});

  @override
  State<TeamFormScreen> createState() => _TeamFormScreenState();
}

class _TeamFormScreenState extends State<TeamFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _logoController;

  static const purple = Color(0xFF9B83FF);

  bool get isEditing => widget.team != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.team?.name ?? '');
    _shortNameController = TextEditingController(
      text: widget.team?.shortName ?? '',
    );
    _logoController = TextEditingController(text: widget.team?.logo ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final team = AdminTeamModel(
      id: widget.team?.id ?? '',
      name: _nameController.text.trim(),
      shortName: _shortNameController.text.trim(),
      logo: _logoController.text.trim().isEmpty
          ? null
          : _logoController.text.trim(),
    );

    Navigator.pop(context, team);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Team' : 'Add New Team'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'TEAM INFORMATION',
                style: TextStyle(
                  color: Color(0xFF999AAC),
                  fontSize: 11,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              _field(
                controller: _nameController,
                label: 'Team Name',
                hint: 'Enter team name',
              ),
              const SizedBox(height: 16),
              _field(
                controller: _shortNameController,
                label: 'Short Name',
                hint: 'Enter team abbreviation',
              ),
              const SizedBox(height: 16),
              _field(
                controller: _logoController,
                label: 'Logo URL',
                hint: 'https://example.com/logo.png',
                required: false,
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 53,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'SAVE CHANGES' : 'CREATE TEAM',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          validator: required
              ? (value) => value == null || value.trim().isEmpty
                    ? '$label wajib diisi'
                    : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF68697B)),
            filled: true,
            fillColor: const Color(0xFF191A27),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}
