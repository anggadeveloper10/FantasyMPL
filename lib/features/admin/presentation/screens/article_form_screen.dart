import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_article_model.dart';
import '../../providers/admin_article_provider.dart';

class ArticleFormScreen extends ConsumerStatefulWidget {
  final AdminArticleModel? article;

  const ArticleFormScreen({super.key, this.article});

  @override
  ConsumerState<ArticleFormScreen> createState() => _ArticleFormScreenState();
}

class _ArticleFormScreenState extends ConsumerState<ArticleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _slug;
  late final TextEditingController _excerpt;
  late final TextEditingController _content;
  late final TextEditingController _coverUrl;
  late final TextEditingController _author;

  String _category = 'GENERAL';
  bool _featured = false;
  bool _uploading = false;
  bool _saving = false;

  static const purple = Color(0xFF9B83FF);

  bool get isEditing => widget.article != null;

  static const categories = {
    'MATCH_RESULT': 'Match Result',
    'ROSTER_TRANSFER': 'Roster Transfer',
    'TEAM_UPDATE': 'Team Update',
    'PLAYER_FEATURE': 'Player Feature',
    'TOURNAMENT': 'Tournament',
    'ANNOUNCEMENT': 'Announcement',
    'GENERAL': 'General',
  };

  @override
  void initState() {
    super.initState();

    final article = widget.article;

    _title = TextEditingController(text: article?.title ?? '');
    _slug = TextEditingController(text: article?.slug ?? '');
    _excerpt = TextEditingController(text: article?.excerpt ?? '');
    _content = TextEditingController(text: article?.content ?? '');
    _coverUrl = TextEditingController(text: article?.coverImageUrl ?? '');
    _author = TextEditingController(
      text: article?.authorName ?? 'MPL Indonesia',
    );

    _category = article?.category ?? 'GENERAL';
    _featured = article?.isFeatured ?? false;

    _title.addListener(_generateSlug);
  }

  void _generateSlug() {
    if (isEditing) return;

    final value = _title.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');

    if (_slug.text != value) {
      _slug.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  Future<void> _pickCover() async {
    final file = await FilePicker.pickFile(type: FileType.image);

    if (file == null) return;

    final path = file.path;

    if (path == null) {
      _showMessage('File tidak dapat dibaca dari perangkat.');
      return;
    }

    setState(() => _uploading = true);

    try {
      final url = await ref
          .read(adminArticleRepositoryProvider)
          .uploadCover(path);

      if (!mounted) return;

      setState(() {
        _coverUrl.text = url;
      });

      _showMessage('Cover berhasil diupload.');
    } catch (e) {
      if (mounted) _showMessage('Upload gagal: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final article = AdminArticleModel(
      id: widget.article?.id ?? '',
      title: _title.text.trim(),
      slug: _slug.text.trim(),
      excerpt: _excerpt.text.trim().isEmpty ? null : _excerpt.text.trim(),
      content: _content.text.trim(),
      coverImageUrl: _coverUrl.text.trim().isEmpty
          ? null
          : _coverUrl.text.trim(),
      category: _category,
      status: widget.article?.status ?? 'DRAFT',
      isFeatured: _featured,
      authorName: _author.text.trim().isEmpty
          ? 'MPL Indonesia'
          : _author.text.trim(),
      publishedAt: widget.article?.publishedAt,
      createdAt: widget.article?.createdAt,
    );

    try {
      final repository = ref.read(adminArticleRepositoryProvider);

      if (isEditing) {
        await repository.updateArticle(article);
      } else {
        await repository.createArticle(article);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) _showMessage('Gagal menyimpan artikel: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool required = false,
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

  @override
  void dispose() {
    _title.removeListener(_generateSlug);
    _title.dispose();
    _slug.dispose();
    _excerpt.dispose();
    _content.dispose();
    _coverUrl.dispose();
    _author.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Article' : 'Create Article'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Article Title', required: true),
            _field(_slug, 'Article Slug', required: true),
            _field(_excerpt, 'Excerpt', maxLines: 3),
            _field(_content, 'Article Content', maxLines: 10, required: true),
            _field(_author, 'Author Name'),
            const SizedBox(height: 4),
            const Text(
              'CATEGORY',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              dropdownColor: const Color(0xFF191A27),
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Select Category'),
              items: categories.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'COVER IMAGE',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            _field(_coverUrl, 'Cover Image URL'),
            OutlinedButton.icon(
              onPressed: _uploading ? null : _pickCover,
              icon: _uploading
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_uploading ? 'UPLOADING...' : 'UPLOAD COVER'),
              style: OutlinedButton.styleFrom(
                foregroundColor: purple,
                side: const BorderSide(color: purple),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            if (_coverUrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.network(
                  _coverUrl.text.trim(),
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 100,
                    color: const Color(0xFF191A27),
                    alignment: Alignment.center,
                    child: const Text(
                      'Preview gambar tidak tersedia',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 15),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _featured,
              activeThumbColor: purple,
              title: const Text(
                'Featured Article',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Tampilkan sebagai artikel unggulan',
                style: TextStyle(color: Color(0xFF9293A5)),
              ),
              onChanged: (value) => setState(() => _featured = value),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _saving || _uploading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        isEditing ? 'SAVE CHANGES' : 'SAVE AS DRAFT',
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
