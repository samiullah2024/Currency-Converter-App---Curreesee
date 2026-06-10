import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:currensee/pages/faqs.dart';
import 'package:currensee/pages/feedback.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/services/notification-helper.dart';
import 'package:http/http.dart' as http;
import 'package:currensee/pages/history.dart';
import 'package:currensee/pages/login.dart';
import 'package:currensee/pages/news.dart';
import 'package:currensee/widgets/customText.dart';
import 'package:currensee/widgets/drawer_list.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String? convertedResult;
  bool isLoading = false;
  final auth = FirebaseAuth.instance;

  final List<String> items = [
    'AED','ALL','AFN','AMD','ANG','AOA','ARS','AUD','AWG','AZN','BAM','BBD','BDT','BGN','BHD','BIF','BMD','BND','BOB','BRL','BSD','BTN','BWP','BYN','BZD','CAD','CDF','CHF','CLP','CNY','COP','CRC','CUP','CVE','CZK','DJF','DKK','DOP','DZD','EGP','ERN','ETB','EUR','FJD','FKP','FOK','GBP','GEL','GGP','GHS','GIP','GMD','GNF','GTQ','GYD','HKD','HNL','HRK','HTG','HUF','IDR','ILS','IMP','INR','IQD','IRR','ISK','JEP','JMD','JOD','JPY','KES','KGS','KHR','KID','KMF','KRW','KWD','KYD','KZT','LAK','LBP','LKR','LRD','LSL','LYD','MAD','MDL','MGA','MKD','MMK','MNT','MOP','MRU','MUR','MVR','MWK','MXN','MYR','MZN','NAD','NGN','NIO','NOK','NPR','NZD','OMR','PAB','PEN','PGK','PHP','PKR','PLN','PYG','QAR','RON','RSD','RUB','RWF','SAR','SBD','SCR','SDG','SEK','SGD','SHP','SLE','SOS','SRD','SSP','STN','SYP','SZL','THB','TJS','TMT','TND','TOP','TRY','TTD','TVD','TWD','TZS','UAH','UGX','USD','UYU','UZS','VES','VND','VUV','WST','XAF','XCD','XDR','XOF','XPF','YER','ZAR','ZMW','ZWL',
  ];

  // Expanded Country Mapping
  final Map<String, String> currencyToCountry = {
    'AED': 'United Arab Emirates, Dubai, UAE',
    'AFN': 'Afghanistan',
    'ALL': 'Albania',
    'AMD': 'Armenia',
    'ANG': 'Netherlands Antilles',
    'AOA': 'Angola',
    'ARS': 'Argentina',
    'AUD': 'Australia',
    'AWG': 'Aruba',
    'AZN': 'Azerbaijan',
    'BAM': 'Bosnia and Herzegovina',
    'BBD': 'Barbados',
    'BDT': 'Bangladesh',
    'BGN': 'Bulgaria',
    'BHD': 'Bahrain',
    'BIF': 'Burundi',
    'BMD': 'Bermuda',
    'BND': 'Brunei',
    'BOB': 'Bolivia',
    'BRL': 'Brazil',
    'BSD': 'Bahamas',
    'BTN': 'Bhutan',
    'BWP': 'Botswana',
    'BYN': 'Belarus',
    'BZD': 'Belize',
    'CAD': 'Canada',
    'CDF': 'Congo',
    'CHF': 'Switzerland',
    'CLP': 'Chile',
    'CNY': 'China',
    'COP': 'Colombia',
    'CRC': 'Costa Rica',
    'CUP': 'Cuba',
    'CVE': 'Cape Verde',
    'CZK': 'Czech Republic',
    'DJF': 'Djibouti',
    'DKK': 'Denmark',
    'DOP': 'Dominican Republic',
    'DZD': 'Algeria',
    'EGP': 'Egypt',
    'ERN': 'Eritrea',
    'ETB': 'Ethiopia',
    'EUR': 'European Union, France, Germany, Italy, Spain',
    'FJD': 'Fiji',
    'FKP': 'Falkland Islands',
    'GBP': 'United Kingdom, UK, England, London',
    'GEL': 'Georgia',
    'GHS': 'Ghana',
    'GIP': 'Gibraltar',
    'GMD': 'Gambia',
    'GNF': 'Guinea',
    'GTQ': 'Guatemala',
    'GYD': 'Guyana',
    'HKD': 'Hong Kong',
    'HNL': 'Honduras',
    'HRK': 'Croatia',
    'HTG': 'Haiti',
    'HUF': 'Hungary',
    'IDR': 'Indonesia',
    'ILS': 'Israel',
    'INR': 'India',
    'IQD': 'Iraq',
    'IRR': 'Iran',
    'ISK': 'Iceland',
    'JMD': 'Jamaica',
    'JOD': 'Jordan',
    'JPY': 'Japan',
    'KES': 'Kenya',
    'KGS': 'Kyrgyzstan',
    'KHR': 'Cambodia',
    'KMF': 'Comoros',
    'KRW': 'South Korea',
    'KWD': 'Kuwait',
    'KYD': 'Cayman Islands',
    'KZT': 'Kazakhstan',
    'LAK': 'Laos',
    'LBP': 'Lebanon',
    'LKR': 'Sri Lanka',
    'LRD': 'Liberia',
    'LSL': 'Lesotho',
    'LYD': 'Libya',
    'MAD': 'Morocco',
    'MDL': 'Moldova',
    'MGA': 'Madagascar',
    'MKD': 'Macedonia',
    'MMK': 'Myanmar',
    'MNT': 'Mongolia',
    'MOP': 'Macau',
    'MRU': 'Mauritania',
    'MUR': 'Mauritius',
    'MVR': 'Maldives',
    'MWK': 'Malawi',
    'MXN': 'Mexico',
    'MYR': 'Malaysia',
    'MZN': 'Mozambique',
    'NAD': 'Namibia',
    'NGN': 'Nigeria',
    'NIO': 'Nicaragua',
    'NOK': 'Norway',
    'NPR': 'Nepal',
    'NZD': 'New Zealand',
    'OMR': 'Oman',
    'PAB': 'Panama',
    'PEN': 'Peru',
    'PGK': 'Papua New Guinea',
    'PHP': 'Philippines',
    'PKR': 'Pakistan',
    'PLN': 'Poland',
    'PYG': 'Paraguay',
    'QAR': 'Qatar',
    'RON': 'Romania',
    'RSD': 'Serbia',
    'RUB': 'Russia',
    'RWF': 'Rwanda',
    'SAR': 'Saudi Arabia, KSA',
    'SBD': 'Solomon Islands',
    'SCR': 'Seychelles',
    'SDG': 'Sudan',
    'SEK': 'Sweden',
    'SGD': 'Singapore',
    'SLE': 'Sierra Leone',
    'SOS': 'Somalia',
    'SRD': 'Suriname',
    'SSP': 'South Sudan',
    'STN': 'Sao Tome and Principe',
    'SYP': 'Syria',
    'SZL': 'Swaziland',
    'THB': 'Thailand',
    'TJS': 'Tajikistan',
    'TMT': 'Turkmenistan',
    'TND': 'Tunisia',
    'TOP': 'Tonga',
    'TRY': 'Turkey',
    'TTD': 'Trinidad and Tobago',
    'TWD': 'Taiwan',
    'TZS': 'Tanzania',
    'UAH': 'Ukraine',
    'UGX': 'Uganda',
    'USD': 'United States, USA, America',
    'UYU': 'Uruguay',
    'UZS': 'Uzbekistan',
    'VES': 'Venezuela',
    'VND': 'Vietnam',
    'VUV': 'Vanuatu',
    'WST': 'Samoa',
    'ZAR': 'South Africa',
    'ZMW': 'Zambia',
  };

  String? selectedValue;
  String? selectedValue2;

  final TextEditingController AmountEditingController = TextEditingController();
  final TextEditingController TotextEditingController = TextEditingController();
  final TextEditingController FromtextEditingController = TextEditingController();

  String? userEmail;
  String? userName;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  Timer? _notificationTimer;

  String _getFlagUrl(String code) {
    String countryCode = code.substring(0, 2).toUpperCase();
    return "https://flagsapi.com/$countryCode/flat/64.png";
  }

  @override
  void initState() {
    super.initState();
    getUserEmail();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnim = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    _notificationTimer = Timer.periodic(const Duration(minutes: 20), (timer) {
      NotificationHelper.pushNotification(
        title: 'Currency Update',
        body: 'Check the latest exchange rates now!',
      );
    });
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    FromtextEditingController.dispose();
    TotextEditingController.dispose();
    AmountEditingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildCurrencyDropdown({required String? value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xffE0E0E0),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: value != null
                  ? Image.network(
                _getFlagUrl(value),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag, size: 18, color: Colors.white),
              )
                  : const Icon(Icons.public, size: 20, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value ?? 'Select',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: value == null ? Colors.grey : const Color(0xff2B348B)
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: Color(0xff2B348B)),
        ],
      ),
    );
  }

  Future<void> getUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedEmail = prefs.getString('user_email');

    if (storedEmail != null) {
      FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: storedEmail)
          .get()
          .then((snap) {
        if (mounted && snap.size > 0) {
          setState(() {
            userName = snap.docs[0]['username'];
            userEmail = storedEmail;
          });
        }
      });
    }
  }

  Future<void> convertCurrency(String base, String target, double amount) async {
    setState(() {
      isLoading = true;
    });

    var url = 'https://v6.exchangerate-api.com/v6/535d6913da28f3252e2fd68c/pair/$base/$target/$amount';
    try {
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          convertedResult = (data['conversion_result'] as num).toStringAsFixed(2);
          isLoading = false;
        });
        saveToFirestore(base, target, amount, data['conversion_result']);
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  void saveToFirestore(String base, String target, double amount, dynamic result) {
    if (userEmail != null) {
      FirebaseFirestore.instance.collection('conversion_history').add({
        'user_email': userEmail,
        'base_code': base,
        'target_code': target,
        'amount': amount,
        'conversion_result': result,
        'timestamp': DateTime.now(),
      });
    }
  }

  Future<void> _openCurrencyPicker({required String title, required TextEditingController searchController, required void Function(String) onSelected}) async {
    searchController.clear();
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          final query = searchController.text.trim().toLowerCase();

          final filteredItems = query.isEmpty
              ? items
              : items.where((code) {
            final lowerCode = code.toLowerCase();
            final countryName = currencyToCountry[code]?.toLowerCase() ?? "";
            return lowerCode.contains(query) || countryName.contains(query);
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.8,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                    const SizedBox(height: 15),
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff0f2a8a))),
                    const SizedBox(height: 15),
                    TextField(
                      controller: searchController,
                      onChanged: (v) => setModalState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search code or country...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: const Color(0xfff6f9ff),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final code = filteredItems[index];
                          final countryDisplayName = currencyToCountry[code] ?? "";

                          return ListTile(
                            leading: CircleAvatar(
                              radius: 15,
                              backgroundImage: NetworkImage(_getFlagUrl(code)),
                              backgroundColor: Colors.grey[200],
                            ),
                            title: Text(code, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: countryDisplayName.isNotEmpty
                                ? Text(countryDisplayName.split(',')[0], style: const TextStyle(fontSize: 12, color: Colors.grey))
                                : Text("Currency Code: $code", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            onTap: () => Navigator.pop(context, code),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        });
      },
    );
    if (chosen != null) onSelected(chosen);
  }

  Future<void> _onConvertPressed() async {
    final text = AmountEditingController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an amount')));
      return;
    }
    final amount = double.tryParse(text);
    if (amount == null) return;
    if (selectedValue == null || selectedValue2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select both currencies')));
      return;
    }
    await convertCurrency(selectedValue!, selectedValue2!, amount);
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
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: appGradient)),
        title: Row(
          children: [
            ScaleTransition(
              scale: _pulseAnim,
              child: Container(
                width: 40, height: 40,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Center(child: Icon(Icons.currency_exchange, color: Color(0xff0f2a8a))),
              ),
            ),
            const SizedBox(width: 12),
            const Text('CurrenSee', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _buildDrawer(appGradient),
      body: Stack(
        children: [
          const InternetConnection(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: appGradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff0f2a8a).withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  '● Live Rates',
                                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Real-time Converter',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Convert over 160+ currencies instantly with the most accurate market rates.',
                                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.auto_graph, color: Colors.white, size: 35),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Amount', style: TextStyle(color: Color(0xff989898), fontSize: 13)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildCurrencyDropdown(
                              value: selectedValue,
                              onTap: () => _openCurrencyPicker(
                                title: 'From',
                                searchController: FromtextEditingController,
                                onSelected: (v) => setState(() => selectedValue = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: AmountEditingController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                decoration: InputDecoration(
                                  hintText: "Enter Amount",
                                  filled: true,
                                  fillColor: const Color(0xffF2F2F2),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Divider(color: Color(0xffF2F2F2), thickness: 1.5),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    final tmp = selectedValue;
                                    selectedValue = selectedValue2;
                                    selectedValue2 = tmp;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(color: Color(0xff2B348B), shape: BoxShape.circle),
                                  child: const Icon(Icons.swap_vert, color: Colors.white, size: 22),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Text('Converted Amount', style: TextStyle(color: Color(0xff989898), fontSize: 13)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildCurrencyDropdown(
                              value: selectedValue2,
                              onTap: () => _openCurrencyPicker(
                                title: 'To',
                                searchController: TotextEditingController,
                                onSelected: (v) => setState(() => selectedValue2 = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                decoration: BoxDecoration(color: const Color(0xffF2F2F2), borderRadius: BorderRadius.circular(10)),
                                child: Text(
                                  convertedResult ?? '---',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (selectedValue != null && selectedValue2 != null && convertedResult != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Indicative Exchange Rate', style: TextStyle(color: Color(0xffA0A0A0), fontSize: 14)),
                          const SizedBox(height: 6),
                          Text(
                            '1 $selectedValue = ${ (double.parse(convertedResult!) / (double.tryParse(AmountEditingController.text) ?? 1)).toStringAsFixed(4) } $selectedValue2',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _onConvertPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff0f2a8a),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                          : const Text('CONVERT NOW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  Widget _buildDrawer(Gradient grad) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(gradient: grad),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.transparent),
              accountName: MyText(userName ?? 'Guest', Colors.white, 20),
              accountEmail: MyText(userEmail ?? '', Colors.white, 14),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(userName != null ? userName![0].toUpperCase() : 'U', style: const TextStyle(color: Color(0xff0f2a8a), fontSize: 24, fontWeight: FontWeight.bold)),
              ),
            ),
            drawerList('History', Icons.history, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const History()))),
            drawerList('News', Icons.stacked_line_chart, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NewsPage()))),
            drawerList('Feedback', Icons.feedback, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FeedBack()))),
            drawerList('FAQs', Icons.question_mark, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FAQs()))),
            const Spacer(),
            drawerList('Log out', Icons.logout, () async {
              await auth.signOut();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}