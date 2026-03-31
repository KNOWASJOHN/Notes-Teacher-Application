import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/app_repository.dart';
import '../../theme/app_tokens.dart';
import 'teacher_subject_detail_page.dart';

class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  bool _showLogout = false;

  late Future<Map<String, dynamic>> _dashboardData;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _dashboardData = _load();
    });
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
        title: Text(
          'Delete Subject',
          style: AppTokens.poppins(size: 16, weight: FontWeight.w600),
        ),
        content: Text(
          'Delete ${subject['title']}?',
          style: AppTokens.poppins(size: 13, color: AppTokens.muted),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: AppTokens.poppins()),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
              ),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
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

  Future<Map<String, dynamic>> _load() async {
    final subjectsCount = await AppRepository.countRows('subjects');
    final unitsCount = await AppRepository.countRows('units');
    final papersCount = await AppRepository.countRows('past_papers');
    final subjectList = await AppRepository.fetchSubjects();
    return {
      'subjectsCount': subjectsCount,
      'unitsCount': unitsCount,
      'papersCount': papersCount,
      'subjectList': subjectList,
    };
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final fullName = '${widget.profile['full_name'] ?? 'Teacher'}';
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: AppTokens.scaffold),
            ),
          ),
          SafeArea(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _dashboardData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Failed to load dashboard data.',
                        textAlign: TextAlign.center,
                        style: AppTokens.poppins(color: AppTokens.muted),
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                final data = snapshot.data!;
                final subjectList = (data['subjectList'] as List)
                    .cast<Map<String, dynamic>>();

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Good day,',
                                  style: GoogleFonts.raleway(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Hello, $fullName',
                                  style: GoogleFonts.unbounded(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'Teacher Portal',
                                  style: GoogleFonts.raleway(
                                    fontSize: 13,
                                    color: AppTokens.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                alignment: Alignment.centerRight,
                                child: _showLogout
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8.0,
                                        ),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.1,
                                              ),
                                            ),
                                            color: Colors.white.withOpacity(
                                              0.06,
                                            ),
                                          ),
                                          child: TextButton(
                                            onPressed: _logout,
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              'Logout',
                                              style: AppTokens.poppins(
                                                size: 11,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _showLogout = !_showLogout),
                                child: const CircleAvatar(
                                  radius: 22,
                                  backgroundImage: AssetImage(
                                    'assets/profile-icon.png',
                                  ),
                                  onBackgroundImageError: _ignore,
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 112,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _StatCard(
                              icon: Icons.book_rounded,
                              value: '${data['subjectsCount']}',
                              label: 'Subjects',
                            ),
                            const SizedBox(width: 10),
                            _StatCard(
                              icon: Icons.layers_rounded,
                              value: '${data['unitsCount']}',
                              label: 'Total Units',
                            ),
                            const SizedBox(width: 10),
                            _StatCard(
                              icon: Icons.description_rounded,
                              value: '${data['papersCount']}',
                              label: 'Past Papers',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'Subjects',
                            style: AppTokens.poppins(
                              size: 16,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () => _openForm(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTokens.accent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              '+ Add Subject',
                              style: AppTokens.poppins(
                                size: 12,
                                color: AppTokens.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: subjectList.isEmpty
                            ? Center(
                                child: Text(
                                  'No subjects yet. Tap + Add Subject to create your first subject.',
                                  textAlign: TextAlign.center,
                                  style: AppTokens.poppins(
                                    size: 13,
                                    color: AppTokens.muted,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: subjectList.length,
                                itemBuilder: (context, index) {
                                  final subject = subjectList[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 12,
                                          sigmaY: 12,
                                        ),
                                        child: Container(
                                          decoration: glassDecoration(
                                            radius: 16,
                                          ),
                                          child: ListTile(
                                            onTap: () =>
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        TeacherSubjectDetailPage(
                                                          subject: subject,
                                                        ),
                                                  ),
                                                ),
                                            minVerticalPadding: 10,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 6,
                                                ),
                                            leading: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Image.network(
                                                '${subject['image_url'] ?? ''}',
                                                width: 56,
                                                height: 56,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                      width: 56,
                                                      height: 56,
                                                      color: Colors.white
                                                          .withOpacity(0.1),
                                                      child: const Icon(
                                                        Icons.menu_book_rounded,
                                                        color: Colors.white70,
                                                      ),
                                                    ),
                                              ),
                                            ),
                                            title: Text(
                                              '${subject['title'] ?? ''}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTokens.poppins(
                                                size: 14,
                                                weight: FontWeight.w600,
                                              ),
                                            ),
                                            subtitle: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 5,
                                              ),
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.08),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    '${subject['course_code'] ?? ''}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTokens.poppins(
                                                      size: 10,
                                                      color: AppTokens.muted,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            trailing: PopupMenuButton<String>(
                                              color: AppTokens.sheet,
                                              icon: const Icon(
                                                Icons.more_vert_rounded,
                                                color: Colors.white70,
                                              ),
                                              onSelected: (value) {
                                                if (value == 'Edit') {
                                                  _openForm(subject: subject);
                                                } else if (value ==
                                                    'Manage Units') {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          TeacherSubjectDetailPage(
                                                            subject: subject,
                                                          ),
                                                    ),
                                                  );
                                                } else {
                                                  _confirmDelete(subject);
                                                }
                                              },
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(
                                                  value: 'Edit',
                                                  child: Text('Edit'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'Manage Units',
                                                  child: Text('Manage Units'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'Delete',
                                                  child: Text('Delete'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: AppTokens.accentGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const Spacer(),
            Text(
              value,
              style: GoogleFonts.sora(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _ignore(Object _, StackTrace? __) {}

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
    _code = TextEditingController(
      text: '${widget.subject?['course_code'] ?? ''}',
    );
    _title = TextEditingController(text: '${widget.subject?['title'] ?? ''}');
    _description = TextEditingController(
      text: '${widget.subject?['description'] ?? ''}',
    );
    _image = TextEditingController(
      text: '${widget.subject?['image_url'] ?? ''}',
    );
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
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.12)),
                ),
              ),
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  media.padding.bottom + 20,
                ),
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
                  Text(
                    widget.subject == null ? 'Add Subject' : 'Edit Subject',
                    style: AppTokens.poppins(size: 17, weight: FontWeight.w600),
                  ),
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
                      decoration: BoxDecoration(
                        gradient: AppTokens.accentGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: _saving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Save',
                                style: AppTokens.poppins(
                                  size: 15,
                                  weight: FontWeight.w600,
                                ),
                              ),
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

  Widget _input(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: AppTokens.poppins(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTokens.poppins(
          size: 14,
          color: Colors.white.withOpacity(0.5),
        ),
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
