import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_feedback.dart';
import '../core/widgets/meta_u_logo.dart';
import '../models/registros_notas.dart';
import '../services/servicio_cursos.dart';
import '../widgets/message_card.dart';
import '../widgets/page_header.dart';

class AcademicHistoryScreen extends StatefulWidget {
  const AcademicHistoryScreen({super.key, required this.service});

  final CoursesService service;

  @override
  State<AcademicHistoryScreen> createState() => _AcademicHistoryScreenState();
}

class _AcademicHistoryScreenState extends State<AcademicHistoryScreen> {
  List<HistoryEntry>? _entries;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_entries == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final entries = await widget.service.loadHistory();
      if (!mounted) {
        return;
      }
      setState(() {
        _entries = entries;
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
        if (_entries == null) {
          _error = message;
        }
      });
      if (_entries != null) {
        AppFeedback.show(context, message: message, type: FeedbackType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;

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
            const PageHeader(title: 'Historial academico'),
            const SizedBox(height: 16),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (entries == null)
              MessageCard(
                icon: Icons.cloud_off_outlined,
                message: _error ?? 'No se pudo cargar el historial academico',
                onRetry: _load,
              )
            else if (entries.isEmpty)
              const MessageCard(
                icon: Icons.history_edu_outlined,
                message: 'Aun no tiene cursos en su historial academico',
              )
            else
              for (final entry in entries)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(
                      Icons.school_outlined,
                      color: AppTheme.accent,
                    ),
                    title: Text(
                      entry.courseName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(entry.courseCode),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          formatNumber(entry.average),
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Promedio',
                          style: TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
