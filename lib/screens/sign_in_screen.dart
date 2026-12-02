import 'dart:io';
import 'package:insaftelecom/widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:insaftelecom/controllers/dashboard_controller.dart';
import 'package:insaftelecom/controllers/sign_in_controller.dart';
import 'package:insaftelecom/global_controller/page_controller.dart';
import 'package:insaftelecom/global_controller/languages_controller.dart';
import 'package:insaftelecom/routes/routes.dart';

import 'package:insaftelecom/screens/sign_up_screen.dart';
import 'package:insaftelecom/utils/colors.dart';
import 'package:insaftelecom/widgets/authtextfield.dart';
import 'package:url_launcher/url_launcher.dart';

import '../global_controller/font_controller.dart';
import '../widgets/app_social_links_sheet.dart';
import '../widgets/support_contacts_sheet.dart';

class SignInScreen extends StatefulWidget {
  SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  // final Mypagecontroller mypagecontroller = Get.find();

  // final Mypagecontroller mypagecontroller = Get.find();

  final signInController = Get.find<SignInController>();

  final dashboardController = Get.find<DashboardController>();

  final box = GetStorage();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.white, // Status bar background color
        statusBarIconBrightness: Brightness.dark, // For Android
        statusBarBrightness: Brightness.light, // For iOS
      ),
    );
  }

  final Mypagecontroller mypagecontroller = Get.put(Mypagecontroller());
  // Future<bool> showExitPopup() async {
  //   final shouldExit = mypagecontroller.goBack();
  //   if (shouldExit) {
  //     return await showDialog(
  //           context: context,
  //           builder: (context) => AlertDialog(
  //             title: Text(languagesController.tr("EXIT_APP")),
  //             content: Text(languagesController.tr("DO_YOU_WANT_TO_EXIT_APP")),
  //             actions: [
  //               ElevatedButton(
  //                 onPressed: () => Navigator.of(context).pop(false),
  //                 child: Text(languagesController.tr("NO")),
  //               ),
  //               ElevatedButton(
  //                 onPressed: () {
  //                   exit(0);
  //                 },
  //                 child: Text(languagesController.tr("YES")),
  //               ),
  //             ],
  //           ),
  //         ) ??
  //         false;
  //   }
  //   setState(() {}); // Rebuild screen after popping
  //   return false;
  // }

  final String phoneNumber = "+930777005805";
  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    // ignore: deprecated_member_use
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Container(
          height: screenHeight,
          width: screenWidth,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/mywebp.webp'),
              fit: BoxFit.fill,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(top: 220, left: 20, right: 20),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text(languagesController.tr("LANGUAGES")),
                            content: Container(
                              height: 350,
                              width: screenWidth,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount:
                                    languagesController.alllanguagedata.length,
                                itemBuilder: (context, index) {
                                  final data = languagesController
                                      .alllanguagedata[index];
                                  return GestureDetector(
                                    onTap: () {
                                      final languageName = data["name"]
                                          .toString();

                                      final matched = languagesController
                                          .alllanguagedata
                                          .firstWhere(
                                            (lang) =>
                                                lang["name"] == languageName,
                                            orElse: () => {
                                              "isoCode": "en",
                                              "direction": "ltr",
                                            },
                                          );

                                      final languageISO = matched["isoCode"]!;
                                      final languageDirection =
                                          matched["direction"]!;

                                      // Store selected language & direction
                                      languagesController.changeLanguage(
                                        languageName,
                                      );
                                      box.write("language", languageName);
                                      box.write("direction", languageDirection);

                                      // Set locale based on ISO
                                      Locale locale;
                                      switch (languageISO) {
                                        case "fa":
                                          locale = Locale("fa", "IR");
                                          break;
                                        case "ar":
                                          locale = Locale("ar", "AE");
                                          break;
                                        case "ps":
                                          locale = Locale("ps", "AF");
                                          break;
                                        case "tr":
                                          locale = Locale("tr", "TR");
                                          break;
                                        case "bn":
                                          locale = Locale("bn", "BD");
                                          break;
                                        case "en":
                                        default:
                                          locale = Locale("en", "US");
                                      }

                                      // Set app locale
                                      setState(() {
                                        EasyLocalization.of(
                                          context,
                                        )!.setLocale(locale);
                                      });

                                      // Pop dialog
                                      Navigator.pop(context);

                                      print(
                                        "🌐 Language changed to $languageName ($languageISO), Direction: $languageDirection",
                                      );
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(bottom: 5),
                                      height: 45,
                                      width: screenWidth,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          width: 1,
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Center(
                                              child: NText(
                                                text: languagesController
                                                    .alllanguagedata[index]["fullname"]
                                                    .toString(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: NText(
                      text: languagesController.tr("LOGIN"),
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  NText(
                    text: languagesController.tr("ENTER_YOUR_LOGIN_INFO"),
                    fontSize: 12,
                    color: Color(0xffF4F6F8),
                  ),
                  SizedBox(height: 10),
                  Authtextfield(
                    hinttext: languagesController.tr("USERNAME"),
                    controller: signInController.usernameController,
                  ),
                  SizedBox(height: 10),
                  PasswordField(
                    hinttext: languagesController.tr("PASSWORD"),
                    controller: signInController.passwordController,
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      NText(
                        text: languagesController.tr("FORGOT_YOUR_PASSWORD"),
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      SizedBox(width: 8),
                      NText(
                        text: languagesController.tr("PASSWORD_RECOVERY"),
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Obx(
                    () => SinInbutton(
                      width: screenWidth,
                      height: 50,
                      buttonName: signInController.isLoading.value
                          ? languagesController.tr("PLEASE_WAIT")
                          : languagesController.tr("LOGIN"),
                      onpressed: () async {
                        if (signInController.isLoading.value) return;

                        FocusScope.of(context).unfocus();
                        await signInController.signIn();
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      NText(
                        text: languagesController.tr("HAVE_NOT_REGISTERED_YET"),
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => SignUpScreen());
                        },
                        child: NText(
                          text: languagesController.tr("REGISTER"),
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  _buildSupportArea(screenWidth < 370),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openSupport() {
    SupportContactsSheet.show(
      context,
      languageCode: languagesController.selectedlan.value,
    );
  }

  Widget _buildSupportArea(bool compact) {
    const surface = Colors.white;
    final border = const Color(0xFFE4EAF2);

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: _openSupport,
              style: OutlinedButton.styleFrom(
                foregroundColor: Color(0xffFF6A60),
                backgroundColor: surface,
                side: BorderSide(color: border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.support_agent_rounded, size: 21),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      languagesController.tr('CONTACT_SUPPORT'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF31445D),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 13),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: languagesController.tr('FIND_US_ON'),
          child: Material(
            color: surface,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () => AppSocialLinksSheet.show(context),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: border),
                ),
                child: Image.asset(
                  'assets/icons/social-media.png',

                  width: 23,
                  height: 23,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.public_rounded,
                    color: Color(0xffFF6A60),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class languageBox extends StatelessWidget {
  const languageBox({super.key, this.lanName, this.onpressed});
  final String? lanName;
  final VoidCallback? onpressed;

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 50),
      child: GestureDetector(
        onTap: onpressed,
        child: Container(
          margin: EdgeInsets.only(bottom: 6),
          height: 40,
          width: screenWidth,
          decoration: BoxDecoration(
            color: Colors.lightBlue,
            border: Border.all(width: 1, color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              lanName.toString(),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SinInbutton extends StatelessWidget {
  final double width;
  final double height;
  final String? buttonName;
  final VoidCallback? onpressed;

  SinInbutton({
    required this.width,
    required this.height,
    this.buttonName,
    this.onpressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onpressed,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Color(0xffFF6A60),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withOpacity(0.3), Colors.transparent],
                  ),
                ),
                child: Center(
                  child: NText(
                    text: buttonName.toString(),
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  PasswordField({required this.hinttext, this.controller, super.key});

  String hinttext;
  TextEditingController? controller;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  final box = GetStorage();

  bool isvisible = true;

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: screenHeight * 0.065,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(width: 1, color: Colors.grey.shade300),
        color: Color(0xffF9FAFB),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                obscureText: isvisible,
                style: TextStyle(
                  fontFamily: box.read("language").toString() == "Fa"
                      ? Get.find<FontController>().currentFont
                      : null,
                ),
                keyboardType: widget.hinttext.toString() == "Enter amount"
                    ? TextInputType.phone
                    : TextInputType.name,
                controller: widget.controller,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: widget.hinttext,
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontSize: screenHeight * 0.020,
                    fontFamily: box.read("language").toString() == "Fa"
                        ? Get.find<FontController>().currentFont
                        : null,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  isvisible = !isvisible;
                });
              },
              child: Icon(isvisible ? Icons.visibility_off : Icons.visibility),
            ),
          ],
        ),
      ),
    );
  }
}
