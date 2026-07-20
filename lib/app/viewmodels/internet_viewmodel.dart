import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class InternetViewModel extends ChangeNotifier {

  bool _hasInternet = true;

  bool get hasInternet => _hasInternet;

  StreamSubscription? _connectivitySubscription;

  InternetViewModel() {
    init();
  }

  void init() async {

    /// CHECK AWAL
    _hasInternet = await InternetConnection().hasInternetAccess;
    notifyListeners();

    /// REALTIME CEPAT
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((event) async {

      /// JIKA TIDAK ADA KONEKSI SAMA SEKALI
      if (event.contains(ConnectivityResult.none)) {

        if (_hasInternet) {
          _hasInternet = false;
          notifyListeners();
        }

      } else {

        /// VALIDASI ADA INTERNET BENERAN
        final result = await InternetConnection().hasInternetAccess;

        if (_hasInternet != result) {
          _hasInternet = result;
          notifyListeners();
        }

      }

    });

  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}