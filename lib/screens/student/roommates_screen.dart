import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../dummy_data.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Roommates tab: live suggested matches from Cloud Firestore, and roommate requests.
class RoommatesScreen extends StatefulWidget {
  const RoommatesScreen({super.key});

  @override
  State<RoommatesScreen> createState() => _RoommatesScreenState();
}

class _RoommatesScreenState extends State<RoommatesScreen> {
  String _tab = 'Matches';

  void _showProfile(Roommate roommate) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(roommate.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(roommate.course),
            const SizedBox(height: 8),
            Text('Budget: ${roommate.budget}'),
            Text('Area: ${roommate.area}'),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in roommate.tags) TagChip(tag)]),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _matchCard(Roommate roommate) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: roommate.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roommate.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      roommate.course.isNotEmpty ? roommate.course : 'Registered Student',
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                    Text(
                      roommate.match,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TagChip(roommate.budget),
              TagChip(roommate.area),
              for (final tag in roommate.tags) TagChip(tag),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'View profile',
                  outlined: true,
                  onPressed: () => _showProfile(roommate),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: roommate.requestSent ? 'Request sent' : 'Send request',
                  onPressed: roommate.requestSent
                      ? null
                      : () => setState(() => roommate.requestSent = true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _requestCard(Roommate roommate) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: roommate.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roommate.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      roommate.course,
                      style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              if (roommate.status != 'Pending') StatusChip(roommate.status),
            ],
          ),
          if (roommate.status == 'Pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Reject',
                    outlined: true,
                    color: AppColors.red,
                    onPressed: () => setState(() => roommate.status = 'Rejected'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Accept',
                    onPressed: () => setState(() => roommate.status = 'Accepted'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Roommates',
            subtitle: 'Matched on your budget, area and lifestyle',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['Matches', 'Requests'],
              selected: {_tab},
              onTap: (label) => setState(() => _tab = label),
            ),
          ),
          Expanded(
            child: _tab == 'Requests'
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [for (final roommate in roommateRequests) _requestCard(roommate)],
                  )
                : StreamBuilder<List<Roommate>>(
                    stream: FirebaseService.getRoommatesStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final firestoreRoommates = snapshot.data ?? [];

                      if (firestoreRoommates.isEmpty) {
                        return const Center(
                          child: Text('No registered student roommate profiles in Cloud Firestore.'),
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          for (final roommate in firestoreRoommates) _matchCard(roommate),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
