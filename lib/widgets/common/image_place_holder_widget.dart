import 'package:flutter/material.dart';

class ImageErrorWidget extends StatelessWidget {
  const ImageErrorWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.error,
      color: Colors.red,
    );
  }
}

class IamgePlaceHolderWdget extends StatelessWidget {
  const IamgePlaceHolderWdget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(
      color: Colors.red,
    );
  }
}