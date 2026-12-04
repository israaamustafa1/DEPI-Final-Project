import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'cosmic_theme.dart';
class ChallengeNotificationsScreen extends StatelessWidget {
  final String currentUserId;

  const ChallengeNotificationsScreen({super.key, required this.currentUserId});

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _stream() {
    return FirebaseFirestore.instance
        .collection('notifications')
        .where('receiverId', isEqualTo: currentUserId)
        .snapshots()
        .map((snap) {
      final docs = snap.docs.where((d) {
        final type = (d.data()['type'] ?? '') as String;
        return type.startsWith('challenge_');
      }).toList();
      docs.sort((a, b) {
        final ta = a.data()['createdAt'];
        final tb = b.data()['createdAt'];
        final da = ta is Timestamp ? ta.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
        final db = tb is Timestamp ? tb.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
        return db.compareTo(da);
      });
      return docs;
    });
  }

  Future<void> _markAllRead(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final d in docs) {
      if (d.data()['isRead'] != true) {
        batch.update(d.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: CosmicTheme.backgroundDecoration(),
        child: SafeArea(
          child: StreamBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
            stream: _stream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text('Something went wrong: ${snapshot.error}',
                      style: CosmicTheme.subtitle(context)),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!;
              if (docs.isEmpty) {
                return Center(
                  child: Text('No notifications yet',
                      style: CosmicTheme.subtitle(context)),
                );
              }
              return Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _markAllRead(docs),
                      child: const Text('Mark all as read'),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final data = docs[i].data();
                        final unread = data['isRead'] != true;
                        final type = (data['type'] ?? '') as String;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            if (unread) {
                              docs[i].reference.update({'isRead': true});
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CosmicTheme.cardSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  type == 'challenge_completed'
                                      ? Icons.emoji_events
                                      : Icons.flash_on,
                                  color: CosmicTheme.starGold,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    (data['message'] ?? '') as String,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                if (unread)
                                  const Icon(Icons.circle,
                                      size: 10, color: CosmicTheme.starPink),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
