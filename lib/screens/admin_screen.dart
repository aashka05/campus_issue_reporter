import 'package:campuscare/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/issue_model.dart';
import '../constants/app_constants.dart';
import '../services/issue_service.dart';

/*
Replace issues list with Firestore stream
On dropdown change: IssueService().updateIssueStatus(issueId, newStatus);
*/
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

late AnimationController _controller;
late Animation<double> _animation;

List<Issue> issues = []; // REQUIRED


class _AdminScreenState extends State<AdminScreen>
 with SingleTickerProviderStateMixin {
  // Dummy issues list which admin would be able to see (all):
//   List<Issue> issues = [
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
//       title: 'Washroom cleanliness',
//       description: 'Needs cleaning',
//       category: 'Cleanliness',
//       location: 'Ground Floor',
//       status: 'In Progress',
//       imageUrl: '',
//       reportedBy: 'user2',
//       anonymous: true,
//     ),
//     Issue(
//       issueId: '3',
//       title: 'Library AC not working',
//       description: 'Temperature control issue',
//       category: 'Infrastructure',
//       location: 'Main Library',
//       status: 'Resolved',
//       imageUrl: '',
//       reportedBy: 'user3',
//       anonymous: false,
//     ),
//   ];

   @override
     void initState() {
       super.initState();
       _controller = AnimationController(
         duration: const Duration(milliseconds: 300),
         vsync: this,
       );
       _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
        fetchIssues();
     }
     Future<void> fetchIssues() async {
       final snapshot = await FirebaseFirestore.instance
           .collection('issues')
           .get();

       setState(() {
        issues = snapshot.docs
                .map<Issue>((doc) => Issue.fromFirestore(doc))
                .toList();
       });
     }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Counting issues by their status
    final reportedCount = issues.where((i) => i.status == 'Reported').length;
    final inProgressCount = issues
        .where((i) => i.status == 'In Progress')
        .length;
    final resolvedCount = issues.where((i) => i.status == 'Resolved').length;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        actions: [ThemeToggleButton(), const SizedBox(width: 8)],
        elevation: 0,
        scrolledUnderElevation: 2,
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
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.admin_panel_settings,
                size: 20,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Admin Panel',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Dashboard Statistics
          _buildDashboardStats(
            context,
            total: issues.length,
            reported: reportedCount,
            inProgress: inProgressCount,
            resolved: resolvedCount,
          ),

          // Issues List
          Expanded(
            child: issues.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: issues.length,
                    itemBuilder: (context, index) {
                      final issue = issues[index];
                      return _buildIssueCard(context, issue, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardStats(
    BuildContext context, {
    required int total,
    required int reported,
    required int inProgress,
    required int resolved,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'Overview',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  label: 'Total Issues',
                  value: total.toString(),
                  icon: Icons.list_alt,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  context,
                  label: 'Pending',
                  value: reported.toString(),
                  icon: Icons.error_outline,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  context,
                  label: 'Active',
                  value: inProgress.toString(),
                  icon: Icons.sync,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  context,
                  label: 'Resolved',
                  value: resolved.toString(),
                  icon: Icons.check_circle_outline,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    Color? color,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveColor = color ?? colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: effectiveColor),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: effectiveColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIssueCard(BuildContext context, Issue issue, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: colorScheme.outline.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'ID: ${issue.id}',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (issue.anonymous)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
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
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                _buildStatusBadge(context, issue.status),
              ],
            ),
          ),

          // Content section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  issue.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                if (issue.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      issue.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),

                // Metadata grid
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildMetadataItem(
                          context,
                          icon: Icons.category_outlined,
                          label: 'Category',
                          value: issue.category,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: _buildMetadataItem(
                          context,
                          icon: Icons.location_on_outlined,
                          label: 'Location',
                          value: '${issue.location.latitude}, ${issue.location.longitude}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant, width: 1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  'Update Status',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                _buildStatusDropdown(context, issue, index),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color backgroundColor;
    Color textColor;

    switch (status) {
      case 'Resolved':
        backgroundColor = isDark
            ? Colors.green.shade900
            : Colors.green.shade100;
        textColor = isDark ? Colors.green.shade200 : Colors.green.shade900;
        break;
      case 'In Progress':
        backgroundColor = isDark
            ? Colors.orange.shade900
            : Colors.orange.shade100;
        textColor = isDark ? Colors.orange.shade200 : Colors.orange.shade900;
        break;
      default: // Reported
        backgroundColor = isDark ? Colors.red.shade900 : Colors.red.shade100;
        textColor = isDark ? Colors.red.shade200 : Colors.red.shade900;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: textColor,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(BuildContext context, Issue issue, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outline, width: 1.5),
      ),
      child: DropdownButton<String>(
        value: issue.status,
        items: issueStatus
            .map(
              (status) => DropdownMenuItem(
                value: status,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    status,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: (newStatus) {
          setState(() {
            issues[index] = Issue(
              id: issue.id,
              title: issue.title,
              description: issue.description,
              category: issue.category,
              location: issue.location,
              status: newStatus!,
              imageUrl: issue.imageUrl,
              createdBy: issue.createdBy,
              anonymous: issue.anonymous,
            );
          });
        },
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: colorScheme.onSurface),
        dropdownColor: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
    );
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
            Icon(
              Icons.check_circle_outline,
              size: 80,
              color: colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No Issues to Review',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'All issues have been addressed.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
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
