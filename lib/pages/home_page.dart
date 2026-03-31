import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../theme/app_tokens.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> _subjects;

  @override
  void initState() {
    super.initState();
    _subjects = AppRepository.fetchSubjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Home', style: AppTokens.title(size: 18)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _subjects,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final subject = items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: ListTile(
                    title: Text('${subject['title'] ?? ''}', style: AppTokens.poppins(weight: FontWeight.w600)),
                    subtitle: Text('${subject['course_code'] ?? ''}', style: AppTokens.poppins(size: 12, color: AppTokens.muted)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
