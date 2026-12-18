// Copyright (c) 2024, the Dart project authors.
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

library my_shopping_cart;

import 'package:flutter/services.dart';
import 'package:messages/messages.dart';

import 'src/shopping_cart_messages.g.dart';

class MyShoppingCart {
  MyShoppingCart._(this._messages);

  final ShoppingCartMessages _messages;

  static Future<MyShoppingCart> load(
    String locale, {
    PluralRule pluralRule = defaultPluralRule,
  }) async {
    try {
      final messages = await ShoppingCartMessages.load(
        locale,
        loader: rootBundle.loadString,
        pluralRule: pluralRule,
      );
      return MyShoppingCart._(messages);
    } catch (_) {
      final messages = await ShoppingCartMessages.load(
        'en_US',
        loader: rootBundle.loadString,
        pluralRule: pluralRule,
      );
      return MyShoppingCart._(messages);
    }
  }

  String itemsInCart(int number) => _messages.itemsInCart(number);
}
