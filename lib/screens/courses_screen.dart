import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/course_provider.dart';
import '../models/course_model.dart';
import 'course_form_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  static const _bg = Color(0xFF0A0E2A);
  static const _card = Color(0xFF1A1F4E);
  static const _accent = Color(0xFF3D5AF1);

  final _searchCtrl = TextEditingController();
  bool _searchVisible = false;

  @override
  void initState() {
    super.initState();
    // Fetch on first open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCourses();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── ADD ────────────────────────────────────────────────────────────────────
  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const CourseFormScreen()),
    );
    if (result != null && mounted) {
      final ok = await context.read<CourseProvider>().addCourse(
            title: result['title']!,
            body: result['body']!,
          );
      if (mounted) {
        _showSnack(
          ok ? 'Course added!' : context.read<CourseProvider>().errorMessage,
          ok ? Colors.green : Colors.redAccent,
        );
      }
    }
  }

  // ── EDIT ───────────────────────────────────────────────────────────────────
  Future<void> _navigateToEdit(CourseModel course) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)),
    );
    if (result != null && mounted) {
      final ok = await context.read<CourseProvider>().updateCourse(
            course.copyWith(title: result['title'], body: result['body']),
          );
      if (mounted) {
        _showSnack(
          ok ? 'Course updated!' : context.read<CourseProvider>().errorMessage,
          ok ? Colors.green : Colors.redAccent,
        );
      }
    }
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
  Future<void> _confirmDelete(CourseModel course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Delete Course',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Delete "${course.title}"?\nThis cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final ok = await context.read<CourseProvider>().deleteCourse(course.id);
      if (mounted) {
        _showSnack(
          ok ? 'Course deleted.' : context.read<CourseProvider>().errorMessage,
          ok ? Colors.orange : Colors.redAccent,
        );
      }
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, duration: const Duration(seconds: 2)),
    );
  }

  void _toggleSearch() {
    setState(() {
      _searchVisible = !_searchVisible;
      if (!_searchVisible) {
        _searchCtrl.clear();
        context.read<CourseProvider>().clearSearch();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CourseProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: _bg,
          appBar: AppBar(
            backgroundColor: _card,
            iconTheme: const IconThemeData(color: Colors.white),
            title: _searchVisible
                ? TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search courses...',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                    ),
                    onChanged: provider.search,
                  )
                : const Text('Courses', style: TextStyle(color: Colors.white)),
            actions: [
              IconButton(
                icon: Icon(
                  _searchVisible ? Icons.close : Icons.search,
                  color: Colors.white,
                ),
                onPressed: _toggleSearch,
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: provider.isLoading
                    ? null
                    : () => provider.fetchCourses(forceRefresh: true),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: provider.isLoading ? null : _navigateToAdd,
            backgroundColor: _accent,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Course', style: TextStyle(color: Colors.white)),
          ),
          body: Column(
            children: [
              // Offline banner
              if (provider.isOffline)
                Container(
                  width: double.infinity,
                  color: Colors.orange.shade800,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Offline — showing cached data',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              // Loading bar
              if (provider.isLoading)
                LinearProgressIndicator(color: _accent, backgroundColor: _card),
              // Body
              Expanded(child: _buildBody(provider)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(CourseProvider provider) {
    // Initial full-screen loader
    if (provider.status == CourseStatus.loading && provider.courses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF3D5AF1)),
            SizedBox(height: 16),
            Text('Loading courses...', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    // Error with no data
    if (provider.status == CourseStatus.error && provider.courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                provider.isOffline ? Icons.wifi_off : Icons.error_outline,
                color: provider.isOffline ? Colors.orange : Colors.redAccent,
                size: 60,
              ),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => provider.fetchCourses(forceRefresh: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D5AF1)),
              ),
            ],
          ),
        ),
      );
    }

    // Empty state (search no results)
    if (provider.courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              provider.searchQuery.isNotEmpty
                  ? Icons.search_off
                  : Icons.library_books_outlined,
              color: Colors.white24,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              provider.searchQuery.isNotEmpty
                  ? 'No courses match "${provider.searchQuery}"'
                  : 'No courses yet. Tap + to add one.',
              style: const TextStyle(color: Colors.white38),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Pull-to-refresh list
    return RefreshIndicator(
      color: const Color(0xFF3D5AF1),
      backgroundColor: const Color(0xFF1A1F4E),
      onRefresh: () => provider.fetchCourses(forceRefresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: provider.courses.length,
        itemBuilder: (_, i) {
          final course = provider.courses[i];
          return _CourseCard(
            course: course,
            onEdit: () => _navigateToEdit(course),
            onDelete: () => _confirmDelete(course),
          );
        },
      ),
    );
  }
}

// ── COURSE CARD ───────────────────────────────────────────────────────────────
class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  static const _card = Color(0xFF1A1F4E);
  static const _accent = Color(0xFF3D5AF1);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withOpacity(0.35)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: _accent.withOpacity(0.2),
          child: Text(
            '#${course.id < 0 ? "new" : course.id}',
            style: const TextStyle(
                color: _accent, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          course.title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            course.body,
            style:
                const TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.lightBlueAccent),
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
