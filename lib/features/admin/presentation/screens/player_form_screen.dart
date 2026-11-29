import 'package:flutter/material.dart';

import '../../models/admin_player_model.dart';

class PlayerFormScreen extends StatefulWidget {
  final AdminPlayerModel? player;

  const PlayerFormScreen({super.key, this.player});

  @override
  State<PlayerFormScreen> createState() => _PlayerFormScreenState();
}

class _PlayerFormScreenState extends State<PlayerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nickname;
  late final TextEditingController _realName;
  late final TextEditingController _slug;
  late final TextEditingController _nationality;
  late final TextEditingController _birthDate;
  late final TextEditingController _photoUrl;
  late final TextEditingController _bio;

  String _role = 'GOLD_LANER';
  bool _isActive = true;

  static const purple = Color(0xFF9B83FF);

  bool get isEditing => widget.player != null;

  final Map<String, String> roles = const {
    'GOLD_LANER': 'Gold Laner',
    'EXP_LANER': 'EXP Laner',
    'MID_LANER': 'Mid Laner',
    'ROAMER': 'Roamer',
    'JUNGLER': 'Jungler',
    'FLEX': 'Flex',
  };

  @override
  void initState() {
    super.initState();

    final player = widget.player;

    _nickname = TextEditingController(text: player?.nickname ?? '');
    _realName = TextEditingController(text: player?.realName ?? '');
    _slug = TextEditingController(text: player?.slug ?? '');
    _nationality = TextEditingController(
      text: player?.nationality ?? 'Indonesia',
    );
    _birthDate = TextEditingController(
      text: player?.birthDate?.split('T').first ?? '',
    );
    _photoUrl = TextEditingController(text: player?.photoUrl ?? '');
    _bio = TextEditingController(text: player?.bio ?? '');

    _role = player?.role ?? 'GOLD_LANER';
    _isActive = player?.isActive ?? true;

    _nickname.addListener(_generateSlug);
  }

  void _generateSlug() {
    if (isEditing) return;

    final generated = _nickname.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');

    if (_slug.text != generated) {
      _slug.value = TextEditingValue(
        text: generated,
        selection: TextSelection.collapsed(offset: generated.length),
      );
    }
  }

  @override
  void dispose() {
    _nickname.removeListener(_generateSlug);
    _nickname.dispose();
    _realName.dispose();
    _slug.dispose();
    _nationality.dispose();
    _birthDate.dispose();
    _photoUrl.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final birthDate = _birthDate.text.trim();

    final player = AdminPlayerModel(
      id: widget.player?.id ?? '',
      nickname: _nickname.text.trim(),
      realName: _realName.text.trim().isEmpty ? null : _realName.text.trim(),
      slug: _slug.text.trim(),
      nationality: _nationality.text.trim(),
      role: _role,
      birthDate: birthDate.isEmpty ? null : birthDate,
      photoUrl: _photoUrl.text.trim().isEmpty ? null : _photoUrl.text.trim(),
      bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
      isActive: _isActive,
    );

    Navigator.pop(context, player);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Player' : 'Add Player'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle('PLAYER INFORMATION'),
              const SizedBox(height: 18),
              _field(_nickname, 'Nickname', required: true),
              _field(_realName, 'Real Name', required: false),
              _field(_slug, 'Slug', required: true),
              _field(_nationality, 'Nationality', required: true),
              _field(_birthDate, 'Birth Date (YYYY-MM-DD)', required: false),
              _field(_photoUrl, 'Photo URL', required: false),
              _field(_bio, 'Biography', required: false, maxLines: 4),
              const SizedBox(height: 10),
              _sectionTitle('PLAYER ROLE'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                dropdownColor: const Color(0xFF191A27),
                style: const TextStyle(color: Colors.white),
                decoration: _decoration('Select Role'),
                items: roles.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _role = value);
                  }
                },
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Active Player',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  'Player dapat ditampilkan sebagai pemain aktif',
                  style: TextStyle(color: Color(0xFF9293A5), fontSize: 11),
                ),
                value: _isActive,
                activeThumbColor: purple,
                onChanged: (value) {
                  setState(() => _isActive = value);
                },
              ),
              const SizedBox(height: 25),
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
                    isEditing ? 'SAVE CHANGES' : 'CREATE PLAYER',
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

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF9293A5),
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required bool required,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        validator: required
            ? (value) => value == null || value.trim().isEmpty
                  ? '$label wajib diisi'
                  : null
            : null,
        decoration: _decoration(label),
      ),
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
      contentPadding: const EdgeInsets.all(16),
    );
  }
}
