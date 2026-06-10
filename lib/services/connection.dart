import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class InternetConnection extends StatefulWidget {
  const InternetConnection({super.key});

  @override
  State<InternetConnection> createState() => _InternetConnectionState();
}

class _InternetConnectionState extends State<InternetConnection> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool isConnected = true;
  bool _isDialogShowing = false; // Dialog duplication se bachne ke liye

  @override
  void initState() {
    super.initState();
    // WidgetsBinding use karein taake build khatam hone ke baad check chale
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startStreaming();
      checkInternet();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  Future<void> checkInternet() async {
    try {
      final List<ConnectivityResult> result = await Connectivity().checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      debugPrint("Connectivity Check Error: $e");
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    // Agar mobile par hain aur internet nahi hai
    bool hasNoConnection = result.contains(ConnectivityResult.none) && result.length == 1;

    if (hasNoConnection) {
      if (mounted && !_isDialogShowing) {
        setState(() => isConnected = false);
        showDialogBox();
      }
    } else {
      if (mounted) {
        setState(() => isConnected = true);
        if (_isDialogShowing) {
          Navigator.of(context, rootNavigator: true).pop();
          _isDialogShowing = false;
        }
      }
    }
  }

  void showDialogBox() {
    _isDialogShowing = true;
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('No Internet'),
        content: const Text('Please check your internet connection!'),
        actions: [
          CupertinoButton(
            child: const Text('Retry', style: TextStyle(color: Color(0xff2945FF))),
            onPressed: () {
              _isDialogShowing = false;
              Navigator.pop(context);
              checkInternet();
            },
          )
        ],
      ),
    );
  }

  void startStreaming() {
    _subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      _updateConnectionStatus(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}