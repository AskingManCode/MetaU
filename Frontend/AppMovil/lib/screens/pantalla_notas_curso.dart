import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_feedback.dart';
import '../core/widgets/meta_u_logo.dart';
import '../models/registros_curso.dart';
import '../models/registros_notas.dart';
import '../services/servicio_cursos.dart';
import '../widgets/message_card.dart';
import '../widgets/page_header.dart';

class CourseGradesScreen extends StatefulWidget {
  const CourseGradesScreen({
    super.key,
    required this.service,
    required this.course,
  });

  final CoursesService service;
  final CourseEnrollment course;

  @override
  State<CourseGradesScreen> createState() => _CourseGradesScreenState();
}

class _CourseGradesScreenState extends State<CourseGradesScreen> {
  CourseGrades? _grades;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_grades == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final grades = await widget.service.loadGrades(widget.course);
      if (!mounted) {
        return;
      }
      setState(() {
        _grades = grades;
        _error = null;
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) {
        return;
      }
      final message = CoursesService.describeError(error);
      setState(() {
        _isLoading = false;
        if (_grades == null) {
          _error = message;
        }
      });
      if (_grades != null) {
        AppFeedback.show(context, message: message, type: FeedbackType.error);
      }
    }
  }

  String get _subtitle {
    final course = widget.course;
    if (course.groupNumber.isNotEmpty) {
      return 'Grupo ${course.groupNumber}';
    }
    return 'Grupo ${course.groupId}';
  }

  List<Widget> _buildContent(CourseGrades grades) {
    if (!grades.hasBreakdown) {
      return [
        const MessageCard(
          icon: Icons.rule_folder_outlined,
          message: 'El profesor aun no ha cargado el desglose de rubros de este curso',
        ),
      ];
    }

    return [
      Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.analytics_outlined, color: AppTheme.accent),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Promedio actual',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                grades.hasGrades ? formatNumber(grades.average) : '-',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      const SectionTitle('Rubros'),
      const SizedBox(height: 8),
      for (final item in grades.items)
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.grade_outlined, color: AppTheme.accent),
            title: Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('Porcentaje ${formatNumber(item.percentage)}%'),
            trailing: Text(
              item.grade == null ? 'Sin nota' : formatNumber(item.grade!),
              style: TextStyle(
                color: item.grade == null ? Colors.black54 : AppTheme.primary,
                fontSize: item.grade == null ? 14 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      if (!grades.hasGrades)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Aun no hay notas registradas en este curso',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final grades = _grades;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        title: const MetaULogo(),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const PageHeader(title: 'Notas'),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.menu_book_outlined,
                  color: AppTheme.accent,
                ),
                title: Text(
                  widget.course.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_subtitle),
              ),
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (grades == null)
              MessageCard(
                icon: Icons.cloud_off_outlined,
                message: _error ?? 'No se pudieron cargar las notas',
                onRetry: _load,
              )
            else
              ..._buildContent(grades),
          ],
        ),
      ),
    );
  }
}
