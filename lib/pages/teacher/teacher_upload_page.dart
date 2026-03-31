import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../data/app_repository.dart';
import '../../theme/app_tokens.dart';

class TeacherUploadPage extends StatefulWidget {
  const TeacherUploadPage({super.key});

  @override
  State<TeacherUploadPage> createState() => _TeacherUploadPageState();
}

class _TeacherUploadPageState extends State<TeacherUploadPage> {
  Map<String, dynamic>? _subject;
  String _type = 'unit';
  Map<String, dynamic>? _unit;
  final _moduleFolder = TextEditingController();
  final _label = TextEditingController();
  String _examType = 'end_semester';
  PlatformFile? _file;
  bool _uploading = false;
  bool _success = false;

  @override
  void dispose() {
    _moduleFolder.dispose();
    _label.dispose();
    super.dispose();
  }

  Future<void> _pickSubject() async {
    final subjects = await AppRepository.fetchSubjects();
    if (!mounted) return;
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: AppTokens.sheet,
      builder: (_) => Material(
        color: AppTokens.sheet,
        child: ListView(
          children: subjects
              .map(
                (s) => ListTile(
                  title: Text('${s['title']}', style: AppTokens.poppins()),
                  subtitle: Text(
                    '${s['course_code']}',
                    style: AppTokens.poppins(size: 12, color: AppTokens.muted),
                  ),
                  onTap: () => Navigator.pop(context, s),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _subject = selected;
        _unit = null;
        _moduleFolder.clear();
      });
    }
  }

  Future<void> _pickUnit() async {
    if (_subject == null) return;
    final units = await AppRepository.fetchUnitsIncludingStorage(
      subjectId: '${_subject!['id']}',
      courseCode: '${_subject!['course_code'] ?? ''}',
    );
    if (units.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No units found for this subject yet.',
            style: AppTokens.poppins(),
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: AppTokens.sheet,
      builder: (_) => Material(
        color: AppTokens.sheet,
        child: ListView(
          children: units
              .map(
                (u) => ListTile(
                  title: Text('${u['title']}', style: AppTokens.poppins()),
                  subtitle: Text(
                    'Unit ${u['unit_number'] ?? '-'}',
                    style: AppTokens.poppins(size: 12, color: AppTokens.muted),
                  ),
                  onTap: () => Navigator.pop(context, u),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _unit = selected;
        _moduleFolder.text =
            '${selected['module_folder'] ?? selected['notes_path'] ?? selected['title']}';
      });
    }
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (picked == null) return;
    setState(() => _file = picked.files.single);
  }

  Future<void> _upload() async {
    if (_subject == null || _file?.bytes == null) return;
    setState(() {
      _uploading = true;
      _success = false;
    });

    final bytes = _file!.bytes as Uint8List;

    try {
      if (_type == 'unit') {
        if (_unit == null) {
          setState(() => _uploading = false);
          return;
        }
        await AppRepository.uploadNotesPdf(
          courseCode: '${_subject!['course_code']}',
          moduleFolder: _moduleFolder.text.trim(),
          fileName: _file!.name,
          bytes: bytes,
        );
      } else {
        final year = DateTime.now().year;
        final path = '${_subject!['course_code']}/${_file!.name}';
        await AppRepository.uploadPastPaper(filePath: path, bytes: bytes);
        await AppRepository.addPastPaper(
          subjectId: '${_subject!['id']}',
          year: year,
          type: _examType,
          label: _label.text.trim().isEmpty ? _file!.name : _label.text.trim(),
          filePath: path,
        );
      }
      if (mounted) {
        setState(() {
          _uploading = false;
          _success = true;
          _file = null;
          _label.clear();
        });
        // Auto-dismiss banner and reset form after 1.5 s
        Timer(const Duration(milliseconds: 1500), () {
          if (!mounted) return;
          setState(() {
            _success = false;
            _subject = null;
            _unit = null;
            _type = 'unit';
            _examType = 'end_semester';
            _moduleFolder.clear();
          });
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _uploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 8),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canUpload = _type == 'unit'
        ? _subject != null && _unit != null && _file != null
        : _subject != null && _file != null;
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Quick Upload', style: AppTokens.title()),
                const SizedBox(height: 4),
                Text(
                  'Upload files directly to a subject',
                  style: AppTokens.poppins(size: 13, color: AppTokens.muted),
                ),
                const SizedBox(height: 16),
                _pickerTile(
                  label: _subject == null
                      ? 'Select a subject →'
                      : '${_subject!['title']}',
                  onTap: _pickSubject,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _togglePill(
                        'Unit Notes',
                        _type == 'unit',
                        () => setState(() => _type = 'unit'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _togglePill(
                        'Past Papers',
                        _type == 'paper',
                        () => setState(() => _type = 'paper'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_type == 'unit') ...[
                  _pickerTile(
                    label: _unit == null
                        ? 'Select unit →'
                        : '${_unit!['title']}',
                    onTap: _pickUnit,
                  ),
                  const SizedBox(height: 10),
                  _field(_moduleFolder, 'Module folder name'),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _togglePill(
                          'End Semester',
                          _examType == 'end_semester',
                          () => setState(() => _examType = 'end_semester'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _togglePill(
                          'Mid Semester',
                          _examType == 'mid_semester',
                          () => setState(() => _examType = 'mid_semester'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _field(_label, 'Label'),
                ],
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickFile,
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                        width: 1.5,
                      ),
                      color: _file == null
                          ? Colors.transparent
                          : Colors.white.withOpacity(0.06),
                    ),
                    child: Center(
                      child: _file == null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  color: AppTokens.accent,
                                  size: 40,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to choose a PDF',
                                  style: AppTokens.poppins(size: 14),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTokens.accent,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '${_file!.name} (${((_file!.size) / 1024).toStringAsFixed(1)} KB)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTokens.poppins(),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 56,
                  child: Opacity(
                    opacity: canUpload ? 1 : 0.4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppTokens.accentGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: canUpload && !_uploading ? _upload : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: _uploading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Upload',
                                style: AppTokens.poppins(
                                  size: 16,
                                  weight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_success)
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: GlassCard(
                  child: Text(
                    '✓ Uploaded successfully',
                    style: AppTokens.poppins(
                      color: const Color(0xFF4CAF50),
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _togglePill(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: active ? AppTokens.accentGradient : null,
          color: active ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(
          label,
          style: AppTokens.poppins(
            color: active ? Colors.white : Colors.white.withOpacity(0.35),
            size: 12,
          ),
        ),
      ),
    );
  }

  Widget _pickerTile({required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: glassDecoration(radius: 16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTokens.poppins(size: 14))),
            const Icon(Icons.chevron_right_rounded, color: AppTokens.accent),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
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
}
