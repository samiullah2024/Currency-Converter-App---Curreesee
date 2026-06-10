import 'package:accordion/accordion.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/widgets/customText.dart';
import 'package:flutter/material.dart';

class FAQs extends StatefulWidget {
  const FAQs({super.key});

  @override
  State<FAQs> createState() => _FAQsState();
}

class _FAQsState extends State<FAQs> {
  final TextEditingController _searchController = TextEditingController();
  static const double _padding = 14;

  // Source FAQ data (title + content)
  final List<Map<String, String>> _faqs = [
    {
      'q': 'How do I create an account in CurrenSee?',
      'a':
      "To create an account, open the app, go to the registration screen and follow the prompts. Provide a valid email and choose a secure password. You'll receive a confirmation email if required."
    },
    {
      'q': 'Can I log in using my social media accounts?',
      'a':
      "Yes. CurrenSee supports social sign-in options for convenience. Use the social login buttons on the sign-in screen to authenticate via supported providers."
    },
    {
      'q': 'How accurate are the exchange rates provided by CurrenSee?',
      'a':
      "We fetch real-time rates from reputable providers. Rates are updated frequently, but market fluctuations can occur — always confirm large transfers with your bank or broker."
    },
    {
      'q': 'How can I access my currency conversion history?',
      'a':
      "Open the app menu and tap 'History'. All your saved conversions are listed there with timestamps, base/target currencies and results."
    },
    {
      'q': 'Where can I find currency news and market trends on CurrenSee?',
      'a':
      "Visit the 'News' section from the main menu to read curated market updates, analysis and headlines relevant to currency markets."
    },
  ];

  String _query = '';

  List<Map<String, String>> get _filteredFaqs {
    if (_query.trim().isEmpty) return _faqs;
    final q = _query.toLowerCase();
    return _faqs
        .where((f) =>
    f['q']!.toLowerCase().contains(q) ||
        f['a']!.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Gradient appGradient = LinearGradient(
      colors: [Color(0xff0f2a8a), Color(0xff2b5df2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    const headerStyle = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    const contentStyle = TextStyle(
      color: Colors.white70,
      fontSize: 14,
      height: 1.4,
    );

    return Scaffold(
      backgroundColor: const Color(0xfff4f7ff),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: appGradient)),
        title: Row(
          children: const [
            Icon(Icons.help_outline, color: Colors.white),
            SizedBox(width: 10),
            Text('FAQs', style: TextStyle(color: Colors.white,fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          const InternetConnection(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + subtitle
                  const Text('Frequently Asked Questions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xff0f2a8a))),
                  const SizedBox(height: 6),
                  const Text('Find quick answers or search to narrow results', style: TextStyle(color: Color(0xff6b7fbf), fontSize: 13)),
                  const SizedBox(height: 16),

                  // Search field
                  Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search, color: Color(0xff0f2a8a)),
                        hintText: 'Search FAQs',
                        hintStyle: const TextStyle(color: Color(0xff9bb0ff)),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                          icon: const Icon(Icons.clear, color: Color(0xff0f2a8a)),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Quick tips row
                  Row(
                    children: [
                      _pill('Account', Icons.person),
                      const SizedBox(width: 8),
                      _pill('Rates', Icons.trending_up),
                      const SizedBox(width: 8),
                      _pill('History', Icons.history),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Accordion container
                  Expanded(
                    child: _filteredFaqs.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.search_off, size: 64, color: Color(0xff9bb0ff)),
                          SizedBox(height: 12),
                          Text('No results found', style: TextStyle(fontSize: 16, color: Color(0xff6b7fbf))),
                          SizedBox(height: 6),
                          Text('Try different keywords or browse the sections above', style: TextStyle(color: Color(0xff9bb0ff))),
                        ],
                      ),
                    )
                        : SingleChildScrollView(
                      child: Accordion(
                        maxOpenSections: 1,
                        headerPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        headerBorderRadius: 12,
                        contentBorderRadius: 12,
                        headerBackgroundColor: const Color(0xff0f2a8a),
                        headerBackgroundColorOpened: const Color(0xff0f2a8a),
                        contentBackgroundColor: const Color(0xff0f2a8a),
                        contentBorderWidth: 0,
                        children: _filteredFaqs.map((faq) {
                          return AccordionSection(
                            isOpen: false,
                            leftIcon: const Icon(Icons.question_mark, color: Colors.white),
                            header: Text(faq['q']!, style: headerStyle),
                            content: Text(faq['a']!, style: contentStyle),
                            contentHorizontalPadding: _padding,
                            contentVerticalPadding: 12,
                          );
                        }).toList(),
                      ),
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

  Widget _pill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xff0f2a8a)),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Color(0xff0f2a8a), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
