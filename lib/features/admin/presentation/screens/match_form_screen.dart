import 'package:flutter/material.dart';

import '../../models/admin_competition_model.dart';
import '../../models/admin_match_model.dart';
import '../../models/admin_team_model.dart';

class MatchFormScreen extends StatefulWidget {
  final List<AdminTeamModel> teams;
  final List<AdminSeasonModel> seasons;
  final AdminMatchModel? match;

  const MatchFormScreen({
    super.key,
    required this.teams,
    required this.seasons,
    this.match,
  });

  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _seasonId;
  String? _homeTeamId;
  String? _awayTeamId;

  late final TextEditingController _matchNumber;
  late final TextEditingController _stage;
  late final TextEditingController _week;

  int _bestOf = 3;
  DateTime _scheduledAt = DateTime.now().add(const Duration(days: 1));

  bool get isEditing => widget.match != null;

  static const purple = Color(0xFF9B83FF);

  @override
  void initState() {
    super.initState();

    final match = widget.match;

    _seasonId = match?.seasonId;
    _homeTeamId = match?.homeTeamId;
    _awayTeamId = match?.awayTeamId;
    _bestOf = match?.bestOf ?? 3;
    _scheduledAt = match?.scheduledAt ?? _scheduledAt;

    _matchNumber = TextEditingController(
      text: match?.matchNumber?.toString() ?? '',
    );
    _stage = TextEditingController(text: match?.stage ?? '');
    _week = TextEditingController(text: match?.week?.toString() ?? '');
  }

  @override
  void dispose() {
    _matchNumber.dispose();
    _stage.dispose();
    _week.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );

    if (time == null) return;

    setState(() {
      _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_seasonId == null || _homeTeamId == null || _awayTeamId == null) {
      return;
    }

    if (_homeTeamId == _awayTeamId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tim Home dan Away tidak boleh sama')),
      );
      return;
    }

    Navigator.pop(
      context,
      AdminMatchModel(
        id: widget.match?.id ?? '',
        seasonId: _seasonId!,
        homeTeamId: _homeTeamId!,
        awayTeamId: _awayTeamId!,
        matchNumber: int.tryParse(_matchNumber.text.trim()),
        stage: _stage.text.trim().isEmpty ? null : _stage.text.trim(),
        week: int.tryParse(_week.text.trim()),
        bestOf: _bestOf,
        homeScore: widget.match?.homeScore ?? 0,
        awayScore: widget.match?.awayScore ?? 0,
        winnerTeamId: widget.match?.winnerTeamId,
        status: widget.match?.status ?? 'UPCOMING',
        scheduledAt: _scheduledAt,
        games: widget.match?.games ?? const [],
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
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        validator: numeric
            ? (value) {
                if (value == null || value.trim().isEmpty) return null;
                if (int.tryParse(value.trim()) == null) {
                  return 'Masukkan angka yang valid';
                }
                return null;
              }
            : null,
        decoration: _decoration(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableSeasons = widget.seasons
        .where((season) => season.id == _seasonId || _seasonId == null)
        .toList();

    final availableTeams = widget.teams;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Match' : 'Create Match'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'COMPETITION',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: availableSeasons.any((s) => s.id == _seasonId)
                  ? _seasonId
                  : null,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Select Season'),
              items: widget.seasons.map((season) {
                return DropdownMenuItem(
                  value: season.id,
                  child: Text(season.name),
                );
              }).toList(),
              onChanged: (value) => setState(() => _seasonId = value),
              validator: (value) =>
                  value == null ? 'Season wajib dipilih' : null,
            ),
            const SizedBox(height: 15),
            _textField(_stage, 'Stage (contoh: Regular Season)'),
            _textField(_week, 'Week', numeric: true),
            _textField(_matchNumber, 'Match Number', numeric: true),
            const SizedBox(height: 12),
            const Text(
              'MATCH TEAMS',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: availableTeams.any((t) => t.id == _homeTeamId)
                  ? _homeTeamId
                  : null,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Home Team'),
              items: availableTeams.map((team) {
                return DropdownMenuItem(value: team.id, child: Text(team.name));
              }).toList(),
              onChanged: (value) => setState(() => _homeTeamId = value),
              validator: (value) =>
                  value == null ? 'Home team wajib dipilih' : null,
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              initialValue: availableTeams.any((t) => t.id == _awayTeamId)
                  ? _awayTeamId
                  : null,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Away Team'),
              items: availableTeams.map((team) {
                return DropdownMenuItem(value: team.id, child: Text(team.name));
              }).toList(),
              onChanged: (value) => setState(() => _awayTeamId = value),
              validator: (value) =>
                  value == null ? 'Away team wajib dipilih' : null,
            ),
            const SizedBox(height: 20),
            const Text(
              'MATCH SETTINGS',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _bestOf,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Match Format'),
              items: const [
                DropdownMenuItem(value: 3, child: Text('Best of 3')),
                DropdownMenuItem(value: 5, child: Text('Best of 5')),
                DropdownMenuItem(value: 7, child: Text('Best of 7')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _bestOf = value);
              },
            ),
            const SizedBox(height: 15),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF191A27),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, color: purple),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${_scheduledAt.day.toString().padLeft(2, '0')}/'
                        '${_scheduledAt.month.toString().padLeft(2, '0')}/'
                        '${_scheduledAt.year} '
                        '${_scheduledAt.hour.toString().padLeft(2, '0')}:'
                        '${_scheduledAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const Icon(Icons.edit_calendar, color: Color(0xFF9293A5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  isEditing ? 'SAVE CHANGES' : 'CREATE MATCH',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
