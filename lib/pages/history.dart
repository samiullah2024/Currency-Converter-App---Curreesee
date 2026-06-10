import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/widgets/customText.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class History extends StatefulWidget {
  const History({Key? key}) : super(key: key);

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  User? currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;
  }

  Future<void> _deleteHistory() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('conversion_history')
        .where('user_email', isEqualTo: currentUser?.email)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  String _formatTimestamp(Timestamp? ts) {
    if (ts == null) return '-';
    final dt = ts.toDate().toLocal();
    // Simple, compact formatting without adding a new dependency
    final date = '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$date • $time';
  }

  @override
  Widget build(BuildContext context) {
    final Gradient appGradient = const LinearGradient(
      colors: [Color(0xff0f2a8a), Color(0xff2b5df2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: const Color(0xfff4f7ff),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: appGradient)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text('History', style: TextStyle(color: Colors.white,fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('conversion_history')
                .where('user_email', isEqualTo: currentUser?.email)
                .snapshots(),
            builder: (context, snapshot) {
              final hasData = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
              final isLoading = snapshot.connectionState == ConnectionState.waiting;
              return IconButton(
                onPressed: (isLoading || !hasData)
                    ? null
                    : () {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.warning,
                    animType: AnimType.rightSlide,
                    title: 'Delete All History',
                    desc: 'This will permanently delete all your conversion history. Continue?',
                    btnCancelOnPress: () {},
                    btnOkOnPress: () async {
                      await _deleteHistory();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('History deleted')),
                        );
                      }
                    },
                  ).show();
                },
                icon: const Icon(Icons.delete),
                tooltip: isLoading ? 'Loading...' : (hasData ? 'Delete All History' : 'No History'),
                color: Colors.white,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          const InternetConnection(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                children: [
                  // Summary card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: appGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.blue.shade200.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 6))],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.swap_horiz, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Conversion History', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              SizedBox(height: 4),
                              Text('All your saved conversions', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('conversion_history')
                              .where('user_email', isEqualTo: currentUser?.email)
                              .snapshots(),
                          builder: (context, snapshot) {
                            final count = (snapshot.hasData) ? snapshot.data!.docs.length : 0;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // History list
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('conversion_history')
                          .where('user_email', isEqualTo: currentUser?.email)
                          .orderBy('timestamp', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                        }
                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.history_toggle_off, size: 64, color: Color(0xff9bb0ff)),
                                SizedBox(height: 12),
                                Text('No history yet', style: TextStyle(fontSize: 16, color: Color(0xff6b7fbf))),
                                SizedBox(height: 6),
                                Text('Perform a conversion to see it here', style: TextStyle(fontSize: 13, color: Color(0xff9bb0ff))),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final data = docs[index].data() as Map<String, dynamic>;
                            final amount = data['amount']?.toString() ?? '-';
                            final base = data['base_code'] ?? '-';
                            final target = data['target_code'] ?? '-';
                            final result = data['conversion_result']?.toString() ?? '-';
                            final ts = data['timestamp'] as Timestamp?;
                            return Dismissible(
                              key: ValueKey(docs[index].id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.delete_forever, color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                final res = await AwesomeDialog(
                                  context: context,
                                  dialogType: DialogType.warning,
                                  animType: AnimType.scale,
                                  title: 'Delete Entry',
                                  desc: 'Delete this conversion from history?',
                                  btnCancelOnPress: () {},
                                  btnOkOnPress: () async {
                                    await FirebaseFirestore.instance.collection('conversion_history').doc(docs[index].id).delete();
                                  },
                                ).show();
                                // AwesomeDialog returns void; assume deletion handled in btnOkOnPress
                                // Return false to prevent automatic dismissal because we already deleted the doc manually
                                return false;
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  leading: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.blue.shade100]),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        base.toString(),
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xff0f2a8a)),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '$amount $base → $target',
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xff0f2a8a)),
                                  ),
                                  subtitle: Text(
                                    'Result: $result',
                                    style: const TextStyle(color: Color(0xff6b7fbf)),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(_formatTimestamp(ts), style: const TextStyle(fontSize: 12, color: Color(0xff9bb0ff))),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        onTap: () async {
                                          // Show details dialog
                                          await showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            builder: (ctx) {
                                              return Container(
                                                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                                                padding: const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        const Text('Conversion Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                                        IconButton(
                                                          icon: const Icon(Icons.close),
                                                          onPressed: () => Navigator.of(ctx).pop(),
                                                        )
                                                      ],
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text('Amount: $amount', style: const TextStyle(fontSize: 14)),
                                                    const SizedBox(height: 6),
                                                    Text('From: $base', style: const TextStyle(fontSize: 14)),
                                                    const SizedBox(height: 6),
                                                    Text('To: $target', style: const TextStyle(fontSize: 14)),
                                                    const SizedBox(height: 6),
                                                    Text('Result: $result', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                                    const SizedBox(height: 10),
                                                    Text('Saved: ${_formatTimestamp(ts)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                    const SizedBox(height: 12),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: ElevatedButton.icon(
                                                            style: ElevatedButton.styleFrom(
                                                              backgroundColor: const Color(0xff0f2a8a),
                                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                            ),
                                                            onPressed: () {
                                                              Navigator.of(ctx).pop();
                                                            },
                                                            icon: const Icon(Icons.check),
                                                            label: const Text('Close'),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                        child: const Icon(Icons.more_horiz, size: 20, color: Color(0xff0f2a8a)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
