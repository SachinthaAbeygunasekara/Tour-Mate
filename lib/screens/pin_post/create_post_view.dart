import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/cloud_service/notification_service.dart';
import 'package:tourmate/models/all_student_data.dart';
import 'package:tourmate/models/request/create_post_request.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_messages.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/widgets/common/common_text_widgets.dart';
import '../../cloud_service/local_storage.dart';
import '../../cloud_service/push_service.dart';
import '../../models/response/trip_user_response.dart';
import '../../services/Post/post_service.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_images.dart';
import '../../utils/enums.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';

class CreatePostView extends BaseView {
  String? tripId;

  CreatePostView({super.key, this.tripId});

  @override
  _CreatePostState createState() => _CreatePostState();
}

class _CreatePostState extends BaseViewState<CreatePostView> {
  TextEditingController textController = TextEditingController();
  List<XFile?>? imageList;
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  Widget buildView(BuildContext context) {
    final postService = Provider.of<PostService>(context);
    return Scaffold(
      floatingActionButton: postService.isLoading != true
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryColor,
              child: const Icon(
                Icons.check,
                color: AppColors.primaryBackgroundColor,
              ),
              onPressed: () {
                (textController.text.isNotEmpty ||
                        (imageList != null && imageList!.isNotEmpty))
                    ? _imageUploadCall(postService)
                    : ToastUtils.showCustomToast(
                        context, AppMessages.emptyPostError, ToastStatus.ERROR);
              })
          : null,
      appBar: postService.isLoading != true
          ? const CommonAppBar(
              title: "Create Post",
            )
          : null,
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<PostService>(
          builder: (_, postService, __) {
            return postService.isLoading
                ? Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        child: PageLoadingWidget(
                          pageLoading: AppImages.walking,
                        ),
                      ),
                      Align(
                          alignment: Alignment.center,
                          child: PageLoadingWidget()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ///personal
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 2.h),
                            child: Column(
                              children: [
                                TextFormField(
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  onChanged: (va) {},
                                  maxLines: null,
                                  controller: textController,
                                  decoration: InputDecoration(
                                    hintText: "Type Here...",
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                    labelStyle: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12.sp,
                                    ),
                                    border: const OutlineInputBorder(
                                        borderSide: BorderSide.none),
                                    focusedBorder: const OutlineInputBorder(
                                        borderSide: BorderSide.none),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primaryBackgroundColor,
                                  ),
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Visibility(
                                    visible: imageList != null &&
                                        imageList!.isNotEmpty,
                                    child: ListView.builder(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: imageList?.length,
                                      itemBuilder: (context, index) => Column(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              setState(() {
                                                imageList?.removeAt(index);
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  side: const BorderSide(
                                                      color: AppColors
                                                          .primaryColor,
                                                      width: 1),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          5.w),
                                                ),
                                                backgroundColor: AppColors
                                                    .scaffoldBackground),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.close,
                                                  color: AppColors.primaryColor,
                                                ),
                                                SizedBox(width: 3.w),
                                                SubTitleWidget(
                                                  title: "Remove",
                                                  color: AppColors.primaryColor,
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          Container(
                                            height: MediaQuery.sizeOf(context)
                                                    .height /
                                                2.5,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        2.5.w),
                                                image: DecorationImage(
                                                  fit: BoxFit.cover,
                                                  image: FileImage(File(
                                                      imageList![index]!.path)),
                                                )),
                                          ),
                                          SizedBox(
                                            height: 2.h,
                                          )
                                        ],
                                      ),
                                    ))
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: 1.5.h, top: 1.5.h, left: 3.w),
                        child: Row(
                          children: [
                            IconButton(
                                onPressed: () async {
                                  XFile? image = await selectCamera();
                                  if (image != null) {
                                    if (imageList != null &&
                                        imageList!.isNotEmpty) {
                                      imageList?.add(image);
                                    } else {
                                      imageList = [];
                                      imageList?.add(image);
                                    }
                                  }
                                  setState(() {});
                                },
                                icon: const Icon(
                                  FontAwesomeIcons.camera,
                                  color: AppColors.primaryBackgroundColor,
                                )),
                            SizedBox(
                              width: 3.w,
                            ),
                            IconButton(
                                onPressed: () async {
                                  List<XFile?>? selectedImageList =
                                      await pickMultiImage();
                                  if (selectedImageList != null &&
                                      selectedImageList.isNotEmpty) {
                                    if (imageList != null &&
                                        imageList!.isNotEmpty) {
                                      imageList?.addAll(selectedImageList);
                                    } else {
                                      imageList = selectedImageList;
                                    }
                                  }
                                  setState(() {});
                                },
                                icon: const Icon(
                                  FontAwesomeIcons.image,
                                  color: AppColors.primaryBackgroundColor,
                                )),
                          ],
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  void _imageUploadCall(PostService postService) {
    if (imageList != null && imageList!.isNotEmpty) {
      postService.uploadImage(
          imageFiles: imageList,
          onSuccess: () {
            _nextPostCall(postService);
            print(postService.imageUrls);
          },
          onFail: (error) {
            ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
          });
    } else {
      _nextPostCall(postService);
    }
  }

  void _nextPostCall(PostService postService) {
    postService.createPost(
        postDetails: PostDetails(
            tripId: widget.tripId,
            postId: generateRandomId(10),
            userId: _userData?.id,
            postTime: DateTime.now().toString(),
            imgUrlList: imageList != null && imageList!.isNotEmpty
                ? postService.imageUrls
                : null,
            textPost: textController.text,
            pinPost: false,
            status: true),
        onSuccess: () {
          final tripDataProvider =
              Provider.of<TripDataService>(context, listen: false);

          if (tripDataProvider.tripDetailsWithUser != null &&
              tripDataProvider.tripDetailsWithUser!.tripMembersDetails !=
                  null) {
            for (TripMembersDetail? tripMembersDetail
                in tripDataProvider.tripDetailsWithUser!.tripMembersDetails!) {
              if (tripMembersDetail?.id != _userData?.id) {
                PushNotificationService.pushNotificationToToken(
                    userToken: tripMembersDetail?.token,
                    title: "New Post!",
                    body:
                        "${_userData?.registerDetails?.firstName} has shared a new post. See what they're talking about");
              } else {
                NotificationService.instance.showNotification(RemoteMessage(
                  notification: RemoteNotification(
                      android: AndroidNotification(
                        channelId: AppCommonData.androidChannel,
                      ),
                      title: "New Post Created!",
                      body:
                          "Congratulations! Your new post is now visible to others."),
                ));
              }
            }
          }

          ///Notification for mother
          if (_userData?.userType == UserRoleType.STUDENT.name) {
            PushNotificationService.pushNotificationToTopic(
                topic: _userData?.id,
                title: "New Post from Your Child!",
                body:
                    "${_userData?.registerDetails?.firstName} has shared a new post. See what they're talking about");
          }
          Navigator.pop(context);
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {});
    }
  }
}
