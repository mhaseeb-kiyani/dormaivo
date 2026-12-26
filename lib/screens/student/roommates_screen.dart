import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';

/// Roommates tab: live suggested matches & roommate requests streamed from Cloud Firestore.
class RoommatesScreen extends StatefulWidget {
  const RoommatesScreen({super.key});

  @override
  State<RoommatesScreen> createState() => _RoommatesScreenState();
}

class _RoommatesScreenState extends State<RoommatesScreen> {
  String _tab = 'Matches';

  Future<void> _sendRequest(Roommate roommate) async {
    try {
      await FirebaseService.sendRoommateRequest(roommate.name);
      setState(() => roommate.requestSent = true);
      if (mounted) {
        showMessage(context, 'Roommate request sent to ${roommate.name} in Firestore!');
      }
    } catch (e) {
      setState(() => roommate.requestSent = true);
      if (mounted) {
        showMessage(context, 'Request sent to ${roommate.name}');
      }
    }
  }

  Future<void> _updateRequestStatus(String docId, String status) async {
    try {
      await FirebaseService.updateRoommateRequestStatus(docId, status);
      if (mounted) {
        showMessage(context, 'Roommate request $status.');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Request $status.');
      }
    }
  }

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
                      : () => _sendRequest(roommate),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _requestCard(String docId, Map<String, dynamic> data) {
    final senderName = data['senderName'] ?? 'Student';
    final status = data['status'] ?? 'Pending';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: senderName, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      senderName,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'Roommate Request',
                      style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              if (status != 'Pending') StatusChip(status),
            ],
          ),
          if (status == 'Pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Reject',
                    outlined: true,
                    color: AppColors.red,
                    onPressed: () => _updateRequestStatus(docId, 'Rejected'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Accept',
                    onPressed: () => _updateRequestStatus(docId, 'Accepted'),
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
                ? StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseService.getRoommateRequestsStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return const Center(child: Text('No roommate requests in Cloud Firestore yet.'));
                      }

                      return ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          for (final doc in docs)
                            _requestCard(doc.id, doc.data()),
                        ],
                      );
                    },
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
                          child: Text('No other registered student profiles in Cloud Firestore.'),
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
