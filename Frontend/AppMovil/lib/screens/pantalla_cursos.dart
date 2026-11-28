import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_feedback.dart';
import '../models/registros_curso.dart';
import '../models/dashboard_records.dart';
import '../services/servicio_cursos.dart';
import '../widgets/message_card.dart';
import '../widgets/page_header.dart';
import 'pantalla_detalle_curso.dart';
import 'placeholder_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, this.coursesService});

  final CoursesService? coursesService;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final _searchController = TextEditingController();
  List<CourseEnrollment> _courses = [];
  AcademicPeriod? _period;
  String? _error;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final service = widget.coursesService;
    if (service == null) {
      return;
    }

    if (!_hasLoaded) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final result = await service.loadCurrentCourses();
      if (!mounted) {
        return;
      }
      setState(() {
        _period = result.period;
        _courses = result.courses;
        _hasLoaded = true;
        _isLoading = false;
        _error = null;
      });
      final warning = result.auditWarning;
      if (warning != null) {
        AppFeedback.show(context, message: warning, type: FeedbackType.warning);
      }
    } on Exception catch (error) {
      if (!mounted) {
        return;
      }
      final message = CoursesService.describeError(error);
      setState(() {
        _isLoading = false;
        if (!_hasLoaded) {
          _error = message;
        }
      });
      if (_hasLoaded) {
        AppFeedback.show(context, message: message, type: FeedbackType.error);
      }
    }
  }

  String _fold(String value) {
    const from = '\u00e1\u00e9\u00ed\u00f3\u00fa\u00fc\u00f1';
    const to = 'aeiouun';
    var result = value.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      result = result.replaceAll(from[i], to[i]);
    }
    return result;
  }

  List<CourseEnrollment> get _filtered {
    final query = _fold(_query.trim());
    if (query.isEmpty) {
      return _courses;
    }
    return _courses
        .where(
          (course) => _fold(
            '${course.displayName} ${course.groupNumber} ${course.professor} ${course.schedule}',
          ).contains(query),
        )
        .toList();
  }

  String _formatDate(DateTime date) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  void _openDetail(CourseEnrollment course) {
    final service = widget.coursesService;
    if (service == null) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(service: service, course: course),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.coursesService == null) {
      return const PlaceholderScreen(
        title: 'Mis cursos',
        icon: Icons.menu_book_outlined,
      );
    }

    final period = _period;
    final filtered = _filtered;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeader(title: 'Mis cursos'),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (!_hasLoaded)
            MessageCard(
              icon: Icons.cloud_off_outlined,
              message: _error ?? 'No se pudieron cargar los cursos',
              onRetry: _load,
            )
          else if (period == null)
            const MessageCard(
              icon: Icons.event_busy_outlined,
              message: 'No hay un periodo activo en este momento',
            )
          else ...[
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.event_outlined,
                  color: AppTheme.accent,
                ),
                title: const Text(
                  'Periodo actual',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${_formatDate(period.startDate)} al ${_formatDate(period.endDate)}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar por curso grupo o profesor',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar busqueda',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                          });
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            if (_courses.isEmpty)
              const MessageCard(
                icon: Icons.menu_book_outlined,
                message: 'No esta matriculado en cursos del periodo actual',
              )
            else if (filtered.isEmpty)
              const MessageCard(
                icon: Icons.search_off_outlined,
                message: 'No se encontraron cursos con esa busqueda',
              )
            else
              for (final course in filtered)
                _CourseCard(course: course, onTap: () => _openDetail(course)),
          ],
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onTap});

  final CourseEnrollment course;
  final VoidCallback onTap;

  String get _subtitle {
    final parts = [
      if (course.groupNumber.isNotEmpty) 'Grupo ${course.groupNumber}',
      if (course.professor.isNotEmpty) course.professor,
    ];
    return parts.isEmpty ? 'Sin detalle disponible' : parts.join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: const Icon(Icons.menu_book_outlined, color: AppTheme.accent),
        title: Text(
          course.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(_subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
