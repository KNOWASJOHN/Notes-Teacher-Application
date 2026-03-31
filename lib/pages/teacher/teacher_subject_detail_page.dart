import 'dart:typed_data';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../data/app_repository.dart';
import '../../theme/app_tokens.dart';
import '../pdf_viewer_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherSubjectDetailPage extends StatefulWidget {
  const TeacherSubjectDetailPage({super.key, required this.subject});

  final Map<String, dynamic> subject;

  @override
  State<TeacherSubjectDetailPage> createState() =>
      _TeacherSubjectDetailPageState();
}

class _TeacherSubjectDetailPageState extends State<TeacherSubjectDetailPage>
    with SingleTickerProviderStateMixin {
  static const double _tabSectionHeight = 62;
  static const double _headerBottomSpacing = 16;

  late TabController _tabController;
  late Future<List<Map<String, dynamic>>> _units;
  late Future<List<Map<String, dynamic>>> _papers;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _reload();
  }

  void _reload() {
    _units = AppRepository.fetchUnitsIncludingStorage(
      subjectId: '${widget.subject['id']}',
      courseCode: '${widget.subject['course_code'] ?? ''}',
    );
    _papers = AppRepository.fetchPastPapers('${widget.subject['id']}');
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courseCode = '${widget.subject['course_code'] ?? ''}';
    final imageUrl = '${widget.subject['image_url'] ?? ''}'.trim();
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppTokens.scaffold,
            flexibleSpace: FlexibleSpaceBar(
              background: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  final showSubtitle = height > 170;
                  final showDescription = height > 210;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (imageUrl.isNotEmpty)
                        Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            decoration: const BoxDecoration(
                              gradient: AppTokens.accentGradient,
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: const BoxDecoration(
                            gradient: AppTokens.accentGradient,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white70,
                            size: 48,
                          ),
                        ),
                      Container(color: Colors.black.withOpacity(0.42)),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xCC090B14)],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          _tabSectionHeight + _headerBottomSpacing,
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (courseCode.isNotEmpty && showSubtitle)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.18),
                                    ),
                                  ),
                                  child: Text(
                                    courseCode,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTokens.poppins(
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              if (courseCode.isNotEmpty && showSubtitle)
                                const SizedBox(height: 8),
                              Text(
                                '${widget.subject['title']}',
                                maxLines: showDescription ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTokens.title(size: 22),
                              ),
                              if (showDescription) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '${widget.subject['description'] ?? ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTokens.poppins(
                                    size: 12,
                                    color: AppTokens.muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(_tabSectionHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  decoration: glassDecoration(radius: 12),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: AppTokens.accentGradient,
                    ),
                    indicatorPadding: const EdgeInsets.all(4),
                    labelStyle: AppTokens.poppins(
                      size: 13,
                      weight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: AppTokens.poppins(size: 13),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppTokens.muted,
                    dividerColor: Colors.transparent,
                    splashBorderRadius: BorderRadius.circular(10),
                    tabs: const [
                      Tab(text: 'Units'),
                      Tab(text: 'Past Papers'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _UnitsTab(
              subject: widget.subject,
              unitsFuture: _units,
              onChanged: _reload,
            ),
            _PastPapersTab(
              subject: widget.subject,
              papersFuture: _papers,
              onChanged: _reload,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitsTab extends StatelessWidget {
  const _UnitsTab({
    required this.subject,
    required this.unitsFuture,
    required this.onChanged,
  });

  final Map<String, dynamic> subject;
  final Future<List<Map<String, dynamic>>> unitsFuture;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: unitsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final units = snapshot.data!;
        if (units.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Text(
                  'No units yet. Tap + Add Unit to create the first unit.',
                  textAlign: TextAlign.center,
                  style: AppTokens.poppins(size: 13, color: AppTokens.muted),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () async {
                  await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _EditUnitSheet(subject: subject),
                  );
                  onChanged();
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.35)),
                ),
                child: Text('+ Add Unit', style: AppTokens.poppins()),
              ),
            ],
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: units.length + 1,
          itemBuilder: (context, index) {
            if (index == units.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton(
                  onPressed: () async {
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _EditUnitSheet(subject: subject),
                    );
                    onChanged();
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withOpacity(0.35)),
                  ),
                  child: Text('+ Add Unit', style: AppTokens.poppins()),
                ),
              );
            }
            final unit = units[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppTokens.accentGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'U${unit['unit_number']}',
                        style: AppTokens.poppins(size: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${unit['title']}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTokens.poppins(size: 14),
                          ),
                          Text(
                            'Manage notes',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTokens.poppins(
                              size: 11,
                              color: AppTokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.upload_file_rounded,
                        color: AppTokens.accent,
                      ),
                      tooltip: 'Upload notes',
                      onPressed: () async {
                        await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) =>
                              _UploadNotesSheet(subject: subject, unit: unit),
                        );
                        onChanged();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PastPapersTab extends StatelessWidget {
  const _PastPapersTab({
    required this.subject,
    required this.papersFuture,
    required this.onChanged,
  });

  final Map<String, dynamic> subject;
  final Future<List<Map<String, dynamic>>> papersFuture;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: papersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final papers = snapshot.data!;
        if (papers.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Text(
                  'No past papers yet. Tap + Add Past Paper to upload one.',
                  textAlign: TextAlign.center,
                  style: AppTokens.poppins(size: 13, color: AppTokens.muted),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () async {
                  await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _AddPastPaperSheet(subject: subject),
                  );
                  onChanged();
                },
                child: Text('+ Add Past Paper', style: AppTokens.poppins()),
              ),
            ],
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: papers.length + 1,
          itemBuilder: (context, index) {
            if (index == papers.length) {
              return OutlinedButton(
                onPressed: () async {
                  await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _AddPastPaperSheet(subject: subject),
                  );
                  onChanged();
                },
                child: Text('+ Add Past Paper', style: AppTokens.poppins()),
              );
            }
            final paper = papers[index];
            final url = paper['file_url'] as String?;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                child: ListTile(
                  title: Text(
                    '${paper['label']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.poppins(size: 14),
                  ),
                  subtitle: Text(
                    '${paper['year']} · ${paper['type']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.poppins(size: 11, color: AppTokens.muted),
                  ),
                  onTap: url == null
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PdfViewerPage(
                              url: url,
                              title: '${paper['label']}',
                            ),
                          ),
                        ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.redAccent,
                    ),
                    onPressed: () async {
                      final should = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppTokens.sheet,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: Text(
                            'Delete Past Paper',
                            style: AppTokens.poppins(
                              size: 16,
                              weight: FontWeight.w600,
                            ),
                          ),
                          content: Text(
                            'This cannot be undone.',
                            style: AppTokens.poppins(
                              size: 13,
                              color: AppTokens.muted,
                            ),
                          ),
                          actions: [
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text('Cancel', style: AppTokens.poppins()),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(
                                'Delete',
                                style: AppTokens.poppins(
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (should == true) {
                        await AppRepository.deletePastPaper(paper);
                        onChanged();
                      }
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EditUnitSheet extends StatefulWidget {
  const _EditUnitSheet({required this.subject, this.unit});

  final Map<String, dynamic> subject;
  final Map<String, dynamic>? unit;

  @override
  State<_EditUnitSheet> createState() => _EditUnitSheetState();
}

class _EditUnitSheetState extends State<_EditUnitSheet> {
  late final TextEditingController _number;
  late final TextEditingController _title;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _number = TextEditingController(
      text: '${widget.unit?['unit_number'] ?? ''}',
    );
    _title = TextEditingController(text: '${widget.unit?['title'] ?? ''}');
  }

  @override
  void dispose() {
    _number.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final unitNo = int.tryParse(_number.text.trim()) ?? 1;
    final title = _title.text.trim();
    final moduleFolder = title;
    if (widget.unit == null) {
      await AppRepository.addUnit(
        subjectId: '${widget.subject['id']}',
        unitNumber: unitNo,
        title: title,
        moduleFolder: moduleFolder,
      );
    } else {
      await AppRepository.updateUnit(
        id: '${widget.unit!['id']}',
        unitNumber: unitNo,
        title: title,
        moduleFolder: moduleFolder,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return _SheetWrapper(
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 10, 16, media.padding.bottom + 18),
        children: [
          Text(
            'Edit Unit',
            style: AppTokens.poppins(size: 17, weight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _field(_number, 'Unit Number'),
          const SizedBox(height: 10),
          _field(_title, 'Unit Title'),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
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
                    ? const CircularProgressIndicator()
                    : Text('Save', style: AppTokens.poppins()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadNotesSheet extends StatefulWidget {
  const _UploadNotesSheet({required this.subject, required this.unit});

  final Map<String, dynamic> subject;
  final Map<String, dynamic> unit;

  @override
  State<_UploadNotesSheet> createState() => _UploadNotesSheetState();
}

class _UploadNotesSheetState extends State<_UploadNotesSheet> {
  bool _uploading = false;
  double _progress = 0;

  String get _folderPath =>
      '${widget.unit['module_folder'] ?? widget.unit['notes_path'] ?? widget.unit['title']}';

  Future<List<String>> _files() async {
    final list = await AppRepository.listNotesFiles(
      courseCode: '${widget.subject['course_code']}',
      moduleFolder: _folderPath,
    );
    return list.map((e) => e.name.trim()).where((name) {
      if (name.isEmpty) return false;
      final lower = name.toLowerCase();
      if (lower.startsWith('.')) return false;
      if (lower.contains('placeholder')) return false;
      return lower.endsWith('.pdf');
    }).toList();
  }

  Future<void> _pickAndUpload() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (picked == null) return;
    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null) return;

    setState(() {
      _uploading = true;
      _progress = 0.2;
    });

    await AppRepository.uploadNotesPdf(
      courseCode: '${widget.subject['course_code']}',
      moduleFolder: _folderPath,
      fileName: file.name,
      bytes: bytes,
    );

    if (mounted) {
      setState(() {
        _progress = 1;
        _uploading = false;
      });
      // Brief pause to show 100% then reset
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        setState(() {
          _progress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetWrapper(
      child: FutureBuilder<List<String>>(
        future: _files(),
        builder: (context, snapshot) {
          final files = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Upload Notes',
                style: AppTokens.poppins(size: 17, weight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.unit['title']}',
                style: AppTokens.poppins(size: 13, color: AppTokens.muted),
              ),
              const SizedBox(height: 10),
              if (files.isEmpty)
                GlassCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.folder_open_rounded,
                        color: AppTokens.accent,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No notes files yet',
                        style: AppTokens.poppins(
                          size: 14,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Use Upload PDF to add the first file for this unit.',
                        textAlign: TextAlign.center,
                        style: AppTokens.poppins(
                          size: 12,
                          color: AppTokens.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              if (files.isEmpty) const SizedBox(height: 12),
              ...files.map(
                (name) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    child: ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      minLeadingWidth: 28,
                      leading: const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: AppTokens.accent,
                      ),
                      title: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.poppins(size: 13),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              color: AppTokens.accent,
                            ),
                            tooltip: 'View PDF',
                            onPressed: () {
                              final url = Supabase.instance.client.storage
                                  .from('notes-pdfs')
                                  .getPublicUrl(
                                    '${widget.subject['course_code']}/$_folderPath/$name',
                                  );
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PdfViewerPage(url: url, title: name),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                            ),
                            onPressed: () async {
                              await AppRepository.deleteNotesFile(
                                courseCode: '${widget.subject['course_code']}',
                                moduleFolder: _folderPath,
                                fileName: name,
                              );
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              OutlinedButton(
                onPressed: _uploading ? null : _pickAndUpload,
                child: Text('+ Upload PDF', style: AppTokens.poppins()),
              ),
              if (_uploading || _progress > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(
                    value: _progress,
                    color: AppTokens.accent,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AddPastPaperSheet extends StatefulWidget {
  const _AddPastPaperSheet({required this.subject});

  final Map<String, dynamic> subject;

  @override
  State<_AddPastPaperSheet> createState() => _AddPastPaperSheetState();
}

class _AddPastPaperSheetState extends State<_AddPastPaperSheet> {
  final _label = TextEditingController();
  String _type = 'end_semester';
  PlatformFile? _file;
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (picked == null) return;
    setState(() => _file = picked.files.single);
  }

  Future<void> _upload() async {
    if (_file?.bytes == null) return;
    setState(() => _saving = true);
    try {
      final year = DateTime.now().year;
      final courseCode = '${widget.subject['course_code']}';
      final fileName = _file!.name;
      final path = '$courseCode/$fileName';
      await AppRepository.uploadPastPaper(
        filePath: path,
        bytes: _file!.bytes as Uint8List,
      );
      await AppRepository.addPastPaper(
        subjectId: '${widget.subject['id']}',
        year: year,
        type: _type,
        label: _label.text.trim().isEmpty ? fileName : _label.text.trim(),
        filePath: path,
      );
      if (mounted) {
        _label.clear();
        setState(() {
          _file = null;
          _type = 'end_semester';
          _saving = false;
        });
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetWrapper(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Add Past Paper',
            style: AppTokens.poppins(size: 17, weight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          Container(
            decoration: glassDecoration(radius: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              value: _type,
              dropdownColor: AppTokens.sheet,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                  value: 'end_semester',
                  child: Text('end_semester'),
                ),
                DropdownMenuItem(
                  value: 'mid_semester',
                  child: Text('mid_semester'),
                ),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'end_semester'),
            ),
          ),
          const SizedBox(height: 10),
          _field(_label, 'Label'),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _pick,
            child: Text('Choose PDF', style: AppTokens.poppins()),
          ),
          if (_file != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GlassCard(
                child: Text(_file!.name, style: AppTokens.poppins(size: 12)),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTokens.accentGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ElevatedButton(
                onPressed: _saving ? null : _upload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        'Upload Past Paper',
                        style: AppTokens.poppins(weight: FontWeight.w600),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetWrapper extends StatelessWidget {
  const _SheetWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) => ClipRRect(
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
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: PrimaryScrollController(
                    controller: scrollController,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _field(TextEditingController controller, String hint) {
  return TextField(
    controller: controller,
    keyboardType: hint == 'Year' || hint == 'Unit Number'
        ? TextInputType.number
        : TextInputType.text,
    style: AppTokens.poppins(),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppTokens.poppins(color: Colors.white.withOpacity(0.5)),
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
