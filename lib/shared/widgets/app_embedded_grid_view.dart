import 'package:flutter/material.dart';

class AppEmbeddedGridView extends StatelessWidget {
  const AppEmbeddedGridView({
    super.key,
    required this.itemCount,
    required this.gridDelegate,
    required this.itemBuilder,
  });

  final int itemCount;
  final SliverGridDelegate gridDelegate;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      key: key,
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: itemCount,
      gridDelegate: gridDelegate,
      itemBuilder: itemBuilder,
    );
  }
}
