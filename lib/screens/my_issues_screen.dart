import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import '../models/issue_model.dart';
import '../services/issue_service.dart';

/*
backend should
Replace dummyIssues with:
IssueService().getMyIssues(userId)
Replace currentUserId with:
AuthService().currentUserId
*/
class MyIssuesScreen extends StatelessWidget {
  const MyIssuesScreen({super.key});

  // Dummy user id (will come from AuthService later)
  final String currentUserId = 'user1';

  // Dummy issues list
//   List<Issue> get dummyIssues => [
//     Issue(
//       issueId: '1',
//       title: 'Broken Projector',
//       description: 'Projector not working in Lab 2',
//       category: 'Infrastructure',
//       location: 'IT Block - Lab 2',
//       status: 'Reported',
//       imageUrl: '',
//       reportedBy: 'user1',
//       anonymous: false,
//     ),
//     Issue(
//       issueId: '2',
//       title: 'WiFi not working',
//       description: 'Internet is down',
//       category: 'Technology',
//       location: 'Library',
//       status: 'Resolved',
//       imageUrl: '',
//       reportedBy: 'user1',
//       anonymous: false,
//     ),
//     Issue(
//       issueId: '3',
//       title: 'AC not cooling',
//       description: 'Air conditioning not working properly',
//       category: 'Infrastructure',
//       location: 'Room 304',
//       status: 'In Progress',
//       imageUrl: '',
//       reportedBy: 'user1',
//       anonymous: true,
//     ),
//   ];

  final IssueService dummyIssues = IssueService();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final myIssues = dummyIssues
        .where((issue) => issue.reportedBy == currentUserId)
        .toList();

    // Count by status
    final reportedCount = myIssues.where((i) => i.status == 'Reported').length;
    final inProgressCount = myIssues
        .where((i) => i.status == 'In Progress')
        .length;
    final resolvedCount = myIssues.where((i) => i.status == 'Resolved').length;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        actions: [ThemeToggleButton(), const SizedBox(width: 8)],
        elevation: 0,
        scrolledUnderElevation: 3,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.person,
                size: 20,
                color: colorScheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'My Issues',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: myIssues.isEmpty
          ? _buildEmptyState(context)
          : Column(
              children: [
                // Stats Overview
                _buildStatsOverview(
                  context,
                  reportedCount: reportedCount,
                  inProgressCount: inProgressCount,
                  resolvedCount: resolvedCount,
                ),

                // Issues List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: 32,
                    ),
                    itemCount: myIssues.length,
                    itemBuilder: (context, index) {
                      final issue = myIssues[index];
                      return _buildIssueCard(context, issue, index);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatsOverview(
    BuildContext context, {
    required int reportedCount,
    required int inProgressCount,
    required int resolvedCount,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withOpacity(0.5),
            colorScheme.tertiaryContainer.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              context,
              label: 'Pending',
              count: reportedCount,
              icon: Icons.pending_outlined,
              color: isDark ? Colors.red.shade300 : Colors.red.shade700,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: colorScheme.outlineVariant.withOpacity(0.5),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              label: 'Active',
              count: inProgressCount,
              icon: Icons.update,
              color: isDark ? Colors.orange.shade300 : Colors.orange.shade700,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: colorScheme.outlineVariant.withOpacity(0.5),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              label: 'Resolved',
              count: resolvedCount,
              icon: Icons.check_circle_outline,
              color: isDark ? Colors.green.shade300 : Colors.green.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: color.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildIssueCard(BuildContext context, Issue issue, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Status-based left border color
    Color getStatusAccentColor() {
      switch (issue.status) {
        case 'Resolved':
          return isDark ? Colors.green.shade400 : Colors.green.shade600;
        case 'In Progress':
          return isDark ? Colors.orange.shade400 : Colors.orange.shade600;
        default: // Reported
          return isDark ? Colors.red.shade400 : Colors.red.shade600;
      }
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(20 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: getStatusAccentColor(), width: 4),
            top: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
              width: 1,
            ),
            right: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
              width: 1,
            ),
            bottom: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
              width: 1,
            ),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Could navigate to issue details
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status chip - prominent placement
                Row(
                  children: [
                    Expanded(child: _buildStatusChip(context, issue.status)),
                    if (issue.anonymous)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_off,
                              size: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Anonymous',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Title - bold and prominent
                Text(
                  issue.title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                if (issue.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      issue.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                // Category and Location
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildInfoChip(
                      context,
                      icon: _getCategoryIcon(issue.category),
                      label: issue.category,
                    ),
                    _buildInfoChip(
                      context,
                      icon: Icons.location_on,
                      label: '${issue.location.latitude}, ${issue.location.longitude}',
                      isPrimary: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case 'Resolved':
        backgroundColor = isDark ? Colors.green.shade800 : Colors.green.shade50;
        textColor = isDark ? Colors.green.shade100 : Colors.green.shade900;
        icon = Icons.check_circle;
        break;
      case 'In Progress':
        backgroundColor = isDark
            ? Colors.orange.shade800
            : Colors.orange.shade50;
        textColor = isDark ? Colors.orange.shade100 : Colors.orange.shade900;
        icon = Icons.update;
        break;
      default: // Reported
        backgroundColor = isDark ? Colors.red.shade800 : Colors.red.shade50;
        textColor = isDark ? Colors.red.shade100 : Colors.red.shade900;
        icon = Icons.pending;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            status,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    bool isPrimary = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPrimary
            ? colorScheme.primaryContainer.withOpacity(0.5)
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPrimary
              ? colorScheme.primary.withOpacity(0.3)
              : colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isPrimary
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isPrimary
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Infrastructure':
        return Icons.construction;
      case 'Cleanliness':
        return Icons.cleaning_services;
      case 'Safety':
        return Icons.shield;
      case 'Technology':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inbox_outlined,
                size: 80,
                color: colorScheme.onTertiaryContainer.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'No Issues Yet',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You haven\'t reported any issues yet.\nWhen you do, they\'ll appear here.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Theme Toggle Button - Add at bottom of home_screen.dart or any screen
class ThemeToggleButton extends StatefulWidget {
  const ThemeToggleButton({super.key});

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return IconButton(
      icon: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _animation.value * 3.14159,
            child: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          );
        },
      ),
      onPressed: () {
        _controller.forward(from: 0.0);
        // This correctly accesses MyApp.of() from main.dart
        MyApp.of(context)?.toggleTheme();
      },
      tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
    );
  }
}
