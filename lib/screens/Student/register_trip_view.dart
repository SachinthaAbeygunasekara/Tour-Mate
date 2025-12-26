import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:intl/intl.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/payment/payment_response.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_messages.dart';
import 'package:tourmate/widgets/common/common_text_widgets.dart';
import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../cloud_service/push_service.dart';
import '../../models/Trip/trip_detail_data.dart';
import '../../models/all_student_data.dart';
import '../../models/response/trip_user_response.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_images.dart';
import '../../utils/common_data.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';
import 'package:http/http.dart' as http;

class RegisterTripView extends BaseView {
  TripDetails? tripDetails;

  RegisterTripView({super.key, this.tripDetails});

  @override
  _PersonalInfoViewState createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends BaseViewState<RegisterTripView> {
  TextEditingController specialRequestController = TextEditingController();
  bool conditionValue = false;
  LocalDataSource _appSharedData = LocalDataSource();
  Map<String, dynamic>? intentPaymentData;
  String _amount = "1500";
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Register New Trip",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<TripDataService>(
          builder: (_, tripDataService, __) {
            return tripDataService.isLoading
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
                                horizontal: 5.w, vertical: 2.h),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TitleTextWidget(
                                          title: "Terms & Conditions",
                                          size: 12.sp,
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        ListView.builder(
                                          physics:
                                              NeverScrollableScrollPhysics(),
                                          shrinkWrap: true,
                                          itemCount: AppCommonData
                                              .termsAndConditions.length,
                                          itemBuilder: (context, index) {
                                            final category = AppCommonData
                                                .termsAndConditions.keys
                                                .elementAt(index);
                                            final points = AppCommonData
                                                .termsAndConditions[category]!;

                                            return ExpansionTile(
                                              title: TitleTextWidget(
                                                title: category,
                                                size: 13.sp,
                                              ),
                                              children: points
                                                  .map((point) => ListTile(
                                                        title: SubTitleWidget(
                                                          title: point,
                                                        ),
                                                      ))
                                                  .toList(),
                                            );
                                          },
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: 1.5.h, top: 1.5.h, left: 2.w, right: 2.w),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Transform.scale(
                                  scale: 1.2,
                                  child: Checkbox(
                                    value: conditionValue,
                                    onChanged: (value) {
                                      setState(() {
                                        conditionValue = !conditionValue;
                                      });
                                    },
                                  ),
                                ),
                                Flexible(
                                    child: SubTitleWidget(
                                  title: AppMessages.readTermsMsg,
                                )),
                              ],
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            CommonButton(
                                buttonType: conditionValue == true
                                    ? ButtonType.ENABLED
                                    : ButtonType.DISABLED,
                                buttonLabel: "Pay LKR $_amount to Register",
                                width: double.maxFinite,
                                onTap: conditionValue == true
                                    ? () {
                                        _paymentSheet(
                                            double.parse(_amount), "LKR");
                                      }
                                    : () {}),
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

  void _updateFireStoreSendPush(TripDataService tripDataService,
      BuildContext context, Map<String, dynamic>? intentPaymentData) {
    tripDataService.addPayment(
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        },
        paymentResponse: PaymentResponse(
          tripId: widget.tripDetails?.tripId,
          studentId: _userData?.id,
          amount: _amount,
          clientSecret: intentPaymentData?["client_secret"],
          date: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        ),
        onSuccess: () {
          PushNotificationService.pushNotificationToTopic(
              topic: UserRoleType.ADMIN.name,
              title: "Payment Received",
              body:
                  "${_userData?.registerDetails?.firstName} has successfully paid for ${widget.tripDetails?.title}");
        });

    tripDataService.registerNewTrip(
        tripId: widget.tripDetails?.tripId,
        userId: _userData?.id,
        onSuccess: () async {
          await NotificationService.instance
              .subscribeToTopic(widget.tripDetails?.tripId ?? "");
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
                    title: "New Trip Member",
                    body:
                        "${_userData?.registerDetails?.firstName} has registered for the ${widget.tripDetails?.title}");
              }
            }
          }

          NotificationService.instance.showNotification(RemoteMessage(
            notification: RemoteNotification(
                android: AndroidNotification(
                  channelId: AppCommonData.androidChannel,
                ),
                title:
                    "${widget.tripDetails?.title} Joined! Let the Fun Begin!",
                body:
                    "Your trip has been confirmed. View trip details and start planning!"),
          ));

          ///Notification for mother
          if (_userData?.userType == UserRoleType.STUDENT.name) {
            PushNotificationService.pushNotificationToTopic(
                topic: _userData?.id,
                title: "Your child has registered for a trip",
                body:
                    "${_userData?.registerDetails?.firstName} has registered for the ${widget.tripDetails?.title}");
          }

          if (mounted) {
            Navigator.pop(context);
          }
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
          Navigator.pop(context);
        });
  }

  Future<void> _paymentSheet(double amount, String currency) async {
    try {
      intentPaymentData = await makePaymentIntent(amount, currency);

      await Stripe.instance
          .initPaymentSheet(
              paymentSheetParameters: SetupPaymentSheetParameters(
                  allowsDelayedPaymentMethods: true,
                  paymentIntentClientSecret:
                      intentPaymentData?["client_secret"],
                  style: ThemeMode.system,
                  merchantDisplayName: "TourMate"))
          .then(
        (value) {
          log("Stripe ${value}");
        },
      );

      showPaymentSheet();
    } catch (error) {
      print(error);
    }
  }

  Future<Map<String, dynamic>?> makePaymentIntent(
      double amount, String currency) async {
    try {
      Map<String, dynamic>? paymentInfo = {
        "amount": (amount.toInt() * 100).toString(),
        "currency": currency,
        "payment_method_types[]": "card"
      };

      String url = "https://api.stripe.com/v1/payment_intents";
      var responseFromStrip =
          await http.post(Uri.parse(url), body: paymentInfo, headers: {
        "Authorization": "Bearer ${AppCommonData.stripeSecretKey}",
        "Content-Type": "application/x-www-form-urlencoded"
      });

      log("Stripe Response ${responseFromStrip.body}");

      return jsonDecode(responseFromStrip.body);
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<void> showPaymentSheet() async {
    final _tripProvider = Provider.of<TripDataService>(context, listen: false);
    try {
      await Stripe.instance.presentPaymentSheet().then(
        (value) {
          _updateFireStoreSendPush(_tripProvider, context, intentPaymentData);
          intentPaymentData = null;
        },
      ).onError((error, sTrace) {
        log(" error $sTrace");
      });
    } on StripeException catch (error) {
      log("Stripe error $error");
      ToastUtils.showCustomToast(
          context, "Payment not successful", ToastStatus.ERROR);
    } catch (error) {
      print(error);
    }
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {});
    }
  }
}
