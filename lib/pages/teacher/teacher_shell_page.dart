import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';
import 'teacher_dashboard_page.dart';
import 'teacher_subjects_page.dart';
import 'teacher_upload_page.dart';

class TeacherShellPage extends StatefulWidget {
  const TeacherShellPage({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  State<TeacherShellPage> createState() => _TeacherShellPageState();
}

class _TeacherShellPageState extends State<TeacherShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TeacherDashboardPage(profile: widget.profile),
      const TeacherSubjectsPage(),
      const TeacherUploadPage(),
    ];

    final items = const [
      (Icons.grid_view_rounded, 'Dashboard'),
      (Icons.menu_book_rounded, 'Subjects'),
      (Icons.upload_file_rounded, 'Upload'),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTokens.scaffold,
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            currentIndex: _index,
            onTap: (value) => setState(() => _index = value),
            type: BottomNavigationBarType.fixed,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            selectedLabelStyle: AppTokens.poppins(
              size: 10,
              color: AppTokens.accent,
            ),
            unselectedLabelStyle: AppTokens.poppins(
              size: 10,
              color: Colors.white.withOpacity(0.35),
            ),
            selectedItemColor: AppTokens.accent,
            unselectedItemColor: Colors.white.withOpacity(0.35),
            items: List.generate(items.length, (i) {
              final selected = i == _index;
              final icon = Icon(items[i].$1);
              return BottomNavigationBarItem(
                icon: selected
                    ? ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTokens.accentGradient.createShader(bounds),
                        child: icon,
                      )
                    : icon,
                label: items[i].$2,
              );
            }),
          ),
        ),
      ),
    );
  }
}
