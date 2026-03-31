import 'dart:ui';

import 'package:flutter/material.dart';

import '../../data/app_repository.dart';
import '../../theme/app_tokens.dart';
import 'teacher_subject_detail_page.dart';

class TeacherSubjectsPage extends StatefulWidget {
  const TeacherSubjectsPage({super.key});

  @override
  State<TeacherSubjectsPage> createState() => _TeacherSubjectsPageState();
}

class _TeacherSubjectsPageState extends State<TeacherSubjectsPage> {
  late Future<List<Map<String, dynamic>>> _subjects;

  @override
  void initState() {
    super.initState();
    _subjects = AppRepository.fetchSubjects();
  }

  void _refresh() {
    setState(() => _subjects = AppRepository.fetchSubjects());
  }

  Future<void> _openForm({Map<String, dynamic>? subject}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SubjectFormSheet(subject: subject),
    );
    _refresh();
  }

  Future<void> _confirmDelete(Map<String, dynamic> subject) async {
    final should = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTokens.sheet,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Subject', style: AppTokens.poppins(size: 16, weight: FontWeight.w600)),
        content: Text('Delete ${subject['title']}?', style: AppTokens.poppins(size: 13, color: AppTokens.muted)),
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: AppTokens.poppins())),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(colors: [Color(0xFFFF5252), Color(0xFFFF1744)]),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
              onPressed: () => Navigator.pop(context, true),
              child: Text('Delete', style: AppTokens.poppins()),
            ),
          ),
        ],
      ),
    );
    if (should == true) {
      await AppRepository.deleteSubject('${subject['id']}');
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Text('Subjects', style: AppTokens.title()),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => _openForm(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTokens.accent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text('+ Add Subject', style: AppTokens.poppins(size: 12, color: AppTokens.accent)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _subjects,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data!;
                  if (items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'No subjects yet. Tap + Add Subject to create your first subject.',
                          textAlign: TextAlign.center,
                          style: AppTokens.poppins(size: 13, color: AppTokens.muted),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final subject = items[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              decoration: glassDecoration(radius: 16),
                              child: ListTile(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TeacherSubjectDetailPage(subject: subject),
                                  ),
                                ),
                                minVerticalPadding: 10,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    '${subject['image_url'] ?? ''}',
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 56,
                                      height: 56,
                                      color: Colors.white.withOpacity(0.1),
                                      child: const Icon(Icons.menu_book_rounded, color: Colors.white70),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${subject['title'] ?? ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTokens.poppins(size: 14, weight: FontWeight.w600),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${subject['course_code'] ?? ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTokens.poppins(size: 10, color: AppTokens.muted),
                                      ),
                                    ),
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  color: AppTokens.sheet,
                                  icon: const Icon(Icons.more_vert_rounded, color: Colors.white70),
                                  onSelected: (value) {
                                    if (value == 'Edit') {
                                      _openForm(subject: subject);
                                    } else if (value == 'Manage Units') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => TeacherSubjectDetailPage(subject: subject)),
                                      );
                                    } else {
                                      _confirmDelete(subject);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'Edit', child: Text('Edit')),
                                    PopupMenuItem(value: 'Manage Units', child: Text('Manage Units')),
                                    PopupMenuItem(value: 'Delete', child: Text('Delete')),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectFormSheet extends StatefulWidget {
  const _SubjectFormSheet({this.subject});

  final Map<String, dynamic>? subject;

  @override
  State<_SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<_SubjectFormSheet> {
  late final TextEditingController _code;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _code = TextEditingController(text: '${widget.subject?['course_code'] ?? ''}');
    _title = TextEditingController(text: '${widget.subject?['title'] ?? ''}');
    _description = TextEditingController(text: '${widget.subject?['description'] ?? ''}');
    _image = TextEditingController(text: '${widget.subject?['image_url'] ?? ''}');
  }

  @override
  void dispose() {
    _code.dispose();
    _title.dispose();
    _description.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    if (widget.subject == null) {
      await AppRepository.addSubject(
        courseCode: _code.text.trim(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      );
    } else {
      await AppRepository.updateSubject(
        id: '${widget.subject!['id']}',
        courseCode: _code.text.trim(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.92,
      builder: (_, controller) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppTokens.sheet,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: Colors.white.withOpacity(0.12))),
              ),
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(16, 10, 16, media.padding.bottom + 20),
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(widget.subject == null ? 'Add Subject' : 'Edit Subject', style: AppTokens.poppins(size: 17, weight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  _input(_code, 'Course Code'),
                  const SizedBox(height: 10),
                  _input(_title, 'Subject Title'),
                  const SizedBox(height: 10),
                  _input(_description, 'Description', maxLines: 3),
                  const SizedBox(height: 10),
                  _input(_image, 'Image URL (optional)'),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: AppTokens.accentGradient, borderRadius: BorderRadius.circular(14)),
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                        child: _saving
                            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text('Save', style: AppTokens.poppins(size: 15, weight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _input(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: AppTokens.poppins(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTokens.poppins(size: 14, color: Colors.white.withOpacity(0.5)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTokens.accent),
        ),
      ),
    );
  }
}