import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/widgets/customText.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeedBack extends StatefulWidget {
  const FeedBack({super.key});

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> with SingleTickerProviderStateMixin {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  bool _isSubmitting = false;
  static const int _maxChars = 500;

  late final AnimationController _starAnimController;
  late final Animation<double> _starScaleAnim;

  @override
  void initState() {
    super.initState();
    _starAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      lowerBound: 0.0,
      upperBound: 0.08,
    );
    _starScaleAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _starAnimController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _starAnimController.dispose();
    super.dispose();
  }

  void _setRating(int value) {
    setState(() {
      _rating = value;
    });
    _starAnimController.forward().then((_) => _starAnimController.reverse());
  }

  // --- FIREBASE LOGIC ADDED HERE ---
  Future<void> _submitFeedback() async {
    final text = _feedbackController.text.trim();
    if (_rating == 0 && text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a rating or write some feedback')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // SharedPreferences se email nikalna
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userEmail = prefs.getString('user_email');

      // Firestore mein data bhejna
      await FirebaseFirestore.instance.collection('user_feedback').add({
        'email': userEmail ?? 'Unknown User',
        'rating': _rating,
        'feedback_text': text,
        'app_version': '1.0.3',
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // Success UI logic (as requested, keeping same)
      setState(() => _isSubmitting = false);
      _feedbackController.clear();
      _setRating(0);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for your feedback!')),
      );
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Widget _buildStar(int index) {
    final filled = index <= _rating;
    final Color unfilledColor = Colors.grey.shade300;
    final Color filledColor = Colors.amber.shade600;

    return GestureDetector(
      onTap: () => _setRating(index),
      child: ScaleTransition(
        scale: _starScaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: filled ? filledColor.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            filled ? Icons.star : Icons.star_border,
            size: 36,
            color: filled ? filledColor : unfilledColor,
            semanticLabel: '$index star${index > 1 ? 's' : ''}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Gradient appGradient = LinearGradient(
      colors: [Color(0xff0f2a8a), Color(0xff2b5df2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: const Color(0xfff4f7ff),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: appGradient)),
        title: const Text('Feedback', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          const InternetConnection(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.feedback, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text('We value your feedback', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                    SizedBox(height: 4),
                                    Text('Help us improve CurrenSee', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(child: Text('v1.0.3', style: TextStyle(color: Colors.white70, fontSize: 12))),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('How did we do?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xff0f2a8a))),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
                          ),
                          child: Center(
                            child: Wrap(
                              spacing: 0,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: List.generate(5, (i) => _buildStar(i + 1)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('Care to share more about it?', style: TextStyle(fontSize: 14, color: Color(0xff6b7fbf))),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 6))],
                          ),
                          child: TextField(
                            controller: _feedbackController,
                            maxLines: 6,
                            maxLength: _maxChars,
                            textInputAction: TextInputAction.newline,
                            decoration: const InputDecoration(
                              hintText: 'Type your feedback here...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                _feedbackController.text.isEmpty ? 'Optional: add details to help us improve' : 'Thanks — your details help us improve',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _feedbackController,
                              builder: (_, value, __) {
                                final remaining = _maxChars - value.text.length;
                                return Text(
                                  '$remaining chars left',
                                  style: TextStyle(color: remaining < 30 ? Colors.redAccent : Colors.grey.shade600, fontSize: 12),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isSubmitting ? null : _submitFeedback,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff0f2a8a),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 6,
                                ),
                                child: _isSubmitting
                                    ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                                    SizedBox(width: 12),
                                    Text('Submitting...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                  ],
                                )
                                    : const Text('SUBMIT FEEDBACK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                  _feedbackController.clear();
                                  _setRating(0);
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: Colors.grey.shade300),
                                  backgroundColor: Colors.white,
                                ),
                                child: const Text('CLEAR', style: TextStyle(color: Color(0xff0f2a8a), fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('PUBLIC FEEDBACK', style: TextStyle(color: Color(0xff0f2a8a), fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}