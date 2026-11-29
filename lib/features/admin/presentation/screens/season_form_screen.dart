import 'package:flutter/material.dart';

import '../../models/admin_competition_model.dart';

class SeasonFormScreen extends StatefulWidget {
  final String tournamentId;
  final AdminSeasonModel? season;

  const SeasonFormScreen({super.key, required this.tournamentId, this.season});

  @override
  State<SeasonFormScreen> createState() => _SeasonFormScreenState();
}

class _SeasonFormScreenState extends State<SeasonFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _year;

  late DateTime _startDate;
  late DateTime _endDate;

  String _status = 'UPCOMING';

  static const purple = Color(0xFF9B83FF);

  bool get isEditing => widget.season != null;

  @override
  void initState() {
    super.initState();

    final season = widget.season;

    _name = TextEditingController(text: season?.name ?? '');
    _year = TextEditingController(
      text: (season?.year ?? DateTime.now().year).toString(),
    );

    _startDate = season?.startDate ?? DateTime.now();
    _endDate = season?.endDate ?? DateTime.now().add(const Duration(days: 90));

    _status = season?.status ?? 'UPCOMING';
  }

  @override
  void dispose() {
    _name.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _chooseDate({required bool start}) async {
    final current = start ? _startDate : _endDate;

    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: purple,
              surface: Color(0xFF191A27),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null) return;

    setState(() {
      if (start) {
        _startDate = selected;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = selected;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal selesai tidak boleh sebelum tanggal mulai'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      AdminSeasonModel(
        id: widget.season?.id ?? '',
        tournamentId: widget.tournamentId,
        name: _name.text.trim(),
        year: int.parse(_year.text.trim()),
        startDate: _startDate,
        endDate: _endDate,
        status: _status,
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
        title: Text(isEditing ? 'Edit Season' : 'New Season'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_name, 'Season Name'),
            _field(_year, 'Year', numeric: true),
            const SizedBox(height: 8),
            _dateTile('Start Date', _startDate, true),
            const SizedBox(height: 12),
            _dateTile('End Date', _endDate, false),
            const SizedBox(height: 20),
            const Text('Season Status', style: TextStyle(color: Colors.white)),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              value: _status,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Select Status'),
              items: const [
                DropdownMenuItem(value: 'UPCOMING', child: Text('Upcoming')),
                DropdownMenuItem(value: 'ONGOING', child: Text('Ongoing')),
                DropdownMenuItem(value: 'COMPLETED', child: Text('Completed')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  isEditing ? 'SAVE CHANGES' : 'CREATE SEASON',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          if (numeric && int.tryParse(value.trim()) == null) {
            return 'Masukkan tahun yang valid';
          }

          return null;
        },
        decoration: _decoration(label),
      ),
    );
  }

  Widget _dateTile(String label, DateTime date, bool start) {
    return InkWell(
      onTap: () => _chooseDate(start: start),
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
                '$label: ${_formatDate(date)}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: Color(0xFF9293A5)),
          ],
        ),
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-${date.year}';
  }
}
