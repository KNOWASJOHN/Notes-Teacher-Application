import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class AppRepository {
  AppRepository._();

  static SupabaseClient get _client => Supabase.instance.client;
  static const String _subjectImagesBucket = 'subject-images';

  static String? _resolveSubjectImageUrl(String? rawImage) {
    final value = rawImage?.trim() ?? '';
    if (value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) return value;

    final path = value.contains('/') ? value : 'subjects/$value';
    return _client.storage.from(_subjectImagesBucket).getPublicUrl(path);
  }

  static String? _firstString(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }
    return null;
  }

  static Future<String> fetchRole(String userId) async {
    final data = await _client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .maybeSingle();
    return (data?['role'] as String?) ?? 'student';
  }

  static Future<Map<String, dynamic>?> fetchProfile(String userId) {
    return _client.from('profiles').select().eq('id', userId).maybeSingle();
  }

  static Future<int> countRows(String table) async {
    final rows = await _client.from(table).select('id');
    return (rows as List).length;
  }

  static Future<List<Map<String, dynamic>>> fetchSubjects() async {
    final data = await _client
        .from('subjects')
        .select()
        .order('created_at', ascending: false);
    return (data as List).cast<Map<String, dynamic>>().map((row) {
      final image = _firstString(row, ['image_url', 'image_path']);
      return {
        ...row,
        'image_url': _resolveSubjectImageUrl(image),
        'image_path': image,
      };
    }).toList();
  }

  static Future<void> addSubject({
    required String courseCode,
    required String title,
    required String description,
    String? imageUrl,
  }) async {
    final payload = {
      'course_code': courseCode,
      'title': title,
      'description': description,
    };
    try {
      await _client.from('subjects').insert({
        ...payload,
        'image_url': imageUrl,
      });
    } catch (_) {
      await _client.from('subjects').insert({
        ...payload,
        'image_path': imageUrl,
      });
    }
  }

  static Future<void> updateSubject({
    required String id,
    required String courseCode,
    required String title,
    required String description,
    String? imageUrl,
  }) async {
    final payload = {
      'course_code': courseCode,
      'title': title,
      'description': description,
    };
    try {
      await _client
          .from('subjects')
          .update({...payload, 'image_url': imageUrl})
          .eq('id', id);
    } catch (_) {
      await _client
          .from('subjects')
          .update({...payload, 'image_path': imageUrl})
          .eq('id', id);
    }
  }

  static Future<void> deleteSubject(String id) {
    return _client.from('subjects').delete().eq('id', id);
  }

  static Future<List<Map<String, dynamic>>> fetchUnits(String subjectId) async {
    final data = await _client
        .from('units')
        .select()
        .eq('subject_id', subjectId)
        .order('unit_number');
    return (data as List).cast<Map<String, dynamic>>().map((row) {
      final folder =
          _firstString(row, ['module_folder', 'notes_path', 'title']) ?? 'Unit';
      return {...row, 'module_folder': folder, 'notes_path': folder};
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> fetchUnitsIncludingStorage({
    required String subjectId,
    required String courseCode,
  }) async {
    final units = await fetchUnits(subjectId);
    if (courseCode.trim().isEmpty) return units;

    final existingFolders = <String>{
      for (final unit in units)
        (_firstString(unit, ['module_folder', 'notes_path', 'title']) ?? '')
            .trim()
            .toLowerCase(),
    }..remove('');

    final maxUnitNumber = units
        .map((unit) => int.tryParse('${unit['unit_number'] ?? ''}') ?? 0)
        .fold<int>(0, (max, value) => value > max ? value : max);

    final folders = await _listCourseFolders(courseCode);
    var virtualUnitNumber = maxUnitNumber;
    final merged = [...units];

    for (final folder in folders) {
      final normalized = folder.trim().toLowerCase();
      if (normalized.isEmpty || existingFolders.contains(normalized)) continue;
      virtualUnitNumber += 1;
      merged.add({
        'id': 'bucket:$courseCode/$folder',
        'subject_id': subjectId,
        'unit_number': virtualUnitNumber,
        'title': folder,
        'module_folder': folder,
        'notes_path': folder,
        'is_virtual': true,
      });
    }

    merged.sort((a, b) {
      final aNo = int.tryParse('${a['unit_number'] ?? ''}') ?? 9999;
      final bNo = int.tryParse('${b['unit_number'] ?? ''}') ?? 9999;
      if (aNo != bNo) return aNo.compareTo(bNo);
      return '${a['title'] ?? ''}'.compareTo('${b['title'] ?? ''}');
    });

    return merged;
  }

  static Future<List<String>> _listCourseFolders(String courseCode) async {
    try {
      final entries = await _client.storage
          .from('notes-pdfs')
          .list(path: courseCode);

      final folders = entries
          .map((entry) => entry.name.trim())
          .where((name) => name.isNotEmpty)
          .where(
            (name) =>
                !name.toLowerCase().endsWith('.pdf') && !name.contains('.'),
          )
          .toList();

      folders.sort();
      return folders;
    } catch (_) {
      return const [];
    }
  }

  static Future<Map<String, dynamic>> addUnit({
    required String subjectId,
    required int unitNumber,
    required String title,
    required String moduleFolder,
  }) async {
    dynamic data;
    try {
      data = await _client
          .from('units')
          .insert({
            'subject_id': subjectId,
            'unit_number': unitNumber,
            'title': title,
            'module_folder': moduleFolder,
          })
          .select()
          .single();
    } catch (_) {
      data = await _client
          .from('units')
          .insert({
            'subject_id': subjectId,
            'unit_number': unitNumber,
            'title': title,
            'notes_path': moduleFolder,
          })
          .select()
          .single();
    }
    return data;
  }

  static Future<void> updateUnit({
    required String id,
    required int unitNumber,
    required String title,
    required String moduleFolder,
  }) async {
    try {
      await _client
          .from('units')
          .update({
            'unit_number': unitNumber,
            'title': title,
            'module_folder': moduleFolder,
          })
          .eq('id', id);
    } catch (_) {
      await _client
          .from('units')
          .update({
            'unit_number': unitNumber,
            'title': title,
            'notes_path': moduleFolder,
          })
          .eq('id', id);
    }
  }

  static Future<List<FileObject>> listNotesFiles({
    required String courseCode,
    required String moduleFolder,
  }) {
    return _client.storage
        .from('notes-pdfs')
        .list(path: '$courseCode/$moduleFolder');
  }

  static Future<void> uploadNotesPdf({
    required String courseCode,
    required String moduleFolder,
    required String fileName,
    required Uint8List bytes,
  }) {
    return _client.storage
        .from('notes-pdfs')
        .uploadBinary(
          '$courseCode/$moduleFolder/$fileName',
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
  }

  static Future<void> deleteNotesFile({
    required String courseCode,
    required String moduleFolder,
    required String fileName,
  }) {
    return _client.storage.from('notes-pdfs').remove([
      '$courseCode/$moduleFolder/$fileName',
    ]);
  }

  static Future<List<Map<String, dynamic>>> fetchPastPapers(
    String subjectId,
  ) async {
    final data = await _client
        .from('past_papers')
        .select()
        .eq('subject_id', subjectId)
        .order('year', ascending: false)
        .order('created_at', ascending: false);
    return (data as List).cast<Map<String, dynamic>>().map((row) {
      final path = _firstString(row, ['storage_path', 'file_path']);
      final url =
          _firstString(row, ['file_url']) ??
          (path == null
              ? null
              : _client.storage.from('past-papers').getPublicUrl(path));
      return {...row, 'storage_path': path, 'file_path': path, 'file_url': url};
    }).toList();
  }

  static Future<void> addPastPaper({
    required String subjectId,
    required int year,
    required String type,
    required String label,
    required String filePath,
  }) async {
    final payload = {
      'subject_id': subjectId,
      'year': year,
      'type': type,
      'label': label,
    };
    Object? firstError;
    try {
      await _client.from('past_papers').insert({
        ...payload,
        'storage_path': filePath,
        'file_url': _client.storage.from('past-papers').getPublicUrl(filePath),
      });
      return; // success
    } catch (e) {
      firstError = e;
    }
    // Fallback: try file_path column
    try {
      await _client.from('past_papers').insert({
        ...payload,
        'file_path': filePath,
      });
    } catch (e) {
      // Both failed — rethrow the first (more descriptive) error
      Error.throwWithStackTrace(firstError, StackTrace.current);
    }
  }

  static Future<void> uploadPastPaper({
    required String filePath,
    required Uint8List bytes,
  }) {
    return _client.storage
        .from('past-papers')
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
  }

  static Future<void> deletePastPaper(Map<String, dynamic> paper) async {
    final id = paper['id'];
    final path = _firstString(paper, ['storage_path', 'file_path']);
    if (path != null && path.isNotEmpty) {
      await _client.storage.from('past-papers').remove([path]);
    }
    await _client.from('past_papers').delete().eq('id', id);
  }

  static Future<List<Map<String, dynamic>>> fetchRecentUploads() async {
    final units = await _client
        .from('units')
        .select('id, title, unit_number, created_at')
        .order('created_at', ascending: false)
        .limit(5);

    dynamic papers;
    try {
      papers = await _client
          .from('past_papers')
          .select('id, label, year, type, storage_path, file_url, created_at')
          .order('created_at', ascending: false)
          .limit(5);
    } catch (_) {
      papers = await _client
          .from('past_papers')
          .select('id, label, year, type, file_path, created_at')
          .order('created_at', ascending: false)
          .limit(5);
    }

    final merged = <Map<String, dynamic>>[];

    for (final row in (units as List).cast<Map<String, dynamic>>()) {
      merged.add({
        'title': 'Unit ${row['unit_number']}: ${row['title']}',
        'subtitle': 'Unit upload',
        'file_url': null,
        'created_at': row['created_at'],
      });
    }

    for (final row in (papers as List).cast<Map<String, dynamic>>()) {
      final path = _firstString(row, ['storage_path', 'file_path']);
      final url =
          _firstString(row, ['file_url']) ??
          (path == null
              ? null
              : _client.storage.from('past-papers').getPublicUrl(path));
      merged.add({
        'title': row['label'] ?? 'Past paper',
        'subtitle': '${row['year']} · ${row['type']}',
        'file_url': url,
        'created_at': row['created_at'],
      });
    }

    merged.sort((a, b) {
      final aValue = '${a['created_at'] ?? ''}';
      final bValue = '${b['created_at'] ?? ''}';
      return bValue.compareTo(aValue);
    });
    return merged.take(5).toList();
  }
}
