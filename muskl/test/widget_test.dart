import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:muskl/main.dart';

void main() {
  testWidgets('MUSKL app opens on its splash screen', (tester) async {
    await tester.pumpWidget(const MusklApp());

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/muskl_logo_transparent.png',
      ),
      findsOneWidget,
    );
  });
}
