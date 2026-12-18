// Copyright (c) 2024, the Dart project authors.
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:messages/messages.dart';
import 'package:my_application/src/my_app_messages.g.dart';
import 'package:my_shopping_cart/my_shopping_cart.dart';

void main() {
  runApp(const MainApp());
}

PluralCategory _intlPluralRule(num count, String locale) =>
    intl.Intl.pluralLogic(
      count,
      zero: PluralCategory.zero,
      one: PluralCategory.one,
      two: PluralCategory.two,
      few: PluralCategory.few,
      many: PluralCategory.many,
      other: PluralCategory.other,
      locale: locale,
    );

class _MyAppMessagesDelegate extends LocalizationsDelegate<MyAppMessages> {
  const _MyAppMessagesDelegate();

  static const supportedLocales = [Locale('en', 'US'), Locale('de', 'DE')];

  @override
  bool isSupported(Locale locale) => supportedLocales.contains(locale);

  @override
  Future<MyAppMessages> load(Locale locale) => MyAppMessages.load(
        locale.toString(),
        loader: rootBundle.loadString,
        pluralRule: _intlPluralRule,
      );

  @override
  bool shouldReload(_MyAppMessagesDelegate old) => false;
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Locale _locale = const Locale('en', 'US');
  int _counter = 0;
  late Future<MyShoppingCart> _cartFuture;

  @override
  void initState() {
    super.initState();
    _cartFuture =
        MyShoppingCart.load(_locale.toString(), pluralRule: _intlPluralRule);
  }

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'en'
          ? const Locale('de', 'DE')
          : const Locale('en', 'US');
      _cartFuture =
          MyShoppingCart.load(_locale.toString(), pluralRule: _intlPluralRule);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      supportedLocales: _MyAppMessagesDelegate.supportedLocales,
      localizationsDelegates: const [
        _MyAppMessagesDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: Builder(
        builder: (context) {
          final messages =
              Localizations.of<MyAppMessages>(context, MyAppMessages)!;
          return FutureBuilder<MyShoppingCart>(
            future: _cartFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }
              final cart = snapshot.data!;
              return Scaffold(
                appBar: AppBar(
                  actions: [
                    TextButton(
                      onPressed: _toggleLocale,
                      child: Text(messages.locale),
                    ),
                  ],
                ),
                floatingActionButton: FloatingActionButton(
                  onPressed: () => setState(() => _counter++),
                ),
                body: Center(
                  child: Text(
                    'Currently: ${_sale(messages)}. ${cart.itemsInCart(_counter)}!',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _sale(MyAppMessages messages) {
    return messages.current_sale_name(
      DateTime.now().month < 4 || DateTime.now().month > 10
          ? 'winter'
          : 'summer',
    );
  }
}
