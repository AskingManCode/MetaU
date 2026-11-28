import 'package:flutter/material.dart';

import '../core/widgets/meta_u_logo.dart';
import '../models/registros_curso.dart';
import '../services/servicio_cursos.dart';
import '../widgets/page_header.dart';
import 'pantalla_historial_academico.dart';
import 'pantalla_notas_curso.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.service,
    required this.course,
  });

  final CoursesService service;
  final CourseEnrollment course;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.service.registerDetailConsult(widget.course);
  }

  void _openGrades() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CourseGradesScreen(service: widget.service, course: widget.course),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AcademicHistoryScreen(service: widget.service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        title: const MetaULogo(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PageHeader(title: course.displayName),
          const SizedBox(height: 16),
          const SectionTitle('Detalle del curso'),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(label: 'Codigo del curso', value: course.courseId),
                  _DetailRow(label: 'Curso', value: course.displayName),
                  _DetailRow(label: 'Grupo', value: course.groupNumber),
                  _DetailRow(label: 'Profesor', value: course.professor),
                  _DetailRow(label: 'Horario', value: course.schedule),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Enlaces rapidos'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _openGrades,
                icon: const Icon(Icons.grade_outlined),
                label: const Text('Notas'),
              ),
              OutlinedButton.icon(
                onPressed: _openHistory,
                icon: const Icon(Icons.history_edu_outlined),
                label: const Text('Historial'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
