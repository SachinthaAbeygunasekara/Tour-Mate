import 'dart:io';
import 'dart:math';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/image_cropper.dart';

abstract class BaseView extends StatefulWidget {
  const BaseView({super.key});
}

abstract class BaseViewState<Page extends BaseView> extends State<Page> {
  Widget buildView(BuildContext context);

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SafeArea(
          left: false,
          right: false,
          top: false,
          bottom: false,
          minimum: const EdgeInsets.only(bottom: 0),
          child: buildView(context)),
    );
  }

  Future<File?> showCamera() async {
    try {
      final pictureFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
      );

      if (pictureFile != null) {
        final CroppedFile? cropped = await AppImageCropper()
            .getCroppedImage(PickedFile(pictureFile.path), context);
        if (cropped != null) {
          final photo = File(cropped.path);
          return photo;
        }
        return null;
      }
    } on PlatformException {}
    return null;
  }

  Future<File?> showGallery() async {
    try {
      final pictureFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (pictureFile != null) {
        final CroppedFile? cropped = await AppImageCropper()
            .getCroppedImage(PickedFile(pictureFile.path), context);
        if (cropped != null) {
          final photo = File(cropped.path);
          return photo;
        }
        return null;
      }
    } on PlatformException {}
    return null;
  }

  Future<List<XFile?>>? pickMultiImage() async {
    final pictureFileList =
        await ImagePicker().pickMultiImage(imageQuality: 20);

    return pictureFileList;
  }

  Future<XFile?> selectCamera() async {
    try {
      final pictureFile = await ImagePicker()
          .pickImage(source: ImageSource.camera, imageQuality: 20);

      if (pictureFile != null) {
        return pictureFile;
      }
    } on PlatformException {}
    return null;
  }

  String generateRandomId(int length) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  String formatTimeAgo(String? timestampString) {
    if (timestampString != null) {
      DateTime timestamp = DateTime.parse(timestampString);
      return timeago.format(timestamp, locale: 'en');
    } else {
      return "";
    }
  }

  String greeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning!';
    }
    if (hour < 17) {
      return 'Good Afternoon!';
    }
    return 'Good Evening!';
  }
}
