import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:houzi_package/common/constants.dart';
import 'package:houzi_package/files/hive_storage_files/hive_storage_manager.dart';
import 'package:houzi_package/files/hooks_files/hooks_configurations.dart';
import 'package:houzi_package/files/property_manager_files/property_manager.dart';
import 'package:houzi_package/models/form_related/houzi_form_page.dart';
import 'package:houzi_package/models/form_related/houzi_form_page.dart';
import 'package:houzi_package/models/listing_related/check_user_verified.dart';
import 'package:houzi_package/pages/home_screen_drawer_menu_pages/properties.dart';
import 'package:houzi_package/providers/state_providers/user_log_provider.dart';
import 'package:houzi_package/pages/home_screen_drawer_menu_pages/user_related/user_signin.dart';
import 'package:houzi_package/widgets/app_bar_widget.dart';
import 'package:houzi_package/widgets/button_widget.dart';
import 'package:houzi_package/widgets/data_loading_widget.dart';
import 'package:houzi_package/widgets/dialog_box_widget.dart';
import 'package:houzi_package/widgets/form_widgets/form_page_widget.dart';
import 'package:houzi_package/widgets/no_result_error_widget.dart';
import 'package:houzi_package/widgets/toast_widget.dart';
import 'package:provider/provider.dart';
import 'package:houzi_package/files/generic_methods/utility_methods.dart';

import 'package:houzi_package/api_management/api_handlers/api_manager.dart';
import 'package:houzi_package/models/api/api_response.dart';

import '../main_screen_pages/my_home_page.dart';


class QuickAddPropertyV2 extends StatefulWidget {

  @override
  _QuickAddPropertyV2State createState() => _QuickAddPropertyV2State();
}

class _QuickAddPropertyV2State extends State<QuickAddPropertyV2> {

  bool isLoggedIn = false;

  String nonce = "";
  String baseCurrency = '';
  String imageNonce = "";
  String _responsMessage = '';

  // String _defaultCurrency = '';
  final formKey = GlobalKey<FormState>();

  List<HouziFormItem> _formItemsList = [];
  List<dynamic> _addPropertyDataMapsList = [];

  final ApiManager _apiManager = ApiManager();

  Map<String, dynamic> addPropertyDataMap = {
    ADD_PROPERTY_ACTION: 'add_property',
    ADD_PROPERTY_USER_HAS_NO_MEMBERSHIP: 'no',
    ADD_PROPERTY_MULTI_UNITS: '${0}',
    ADD_PROPERTY_FLOOR_PLANS_ENABLE: '0',
  };

  late Future<bool> _userVerifiedFuture;

  @override
  void initState() {
  super.initState();
  // dynamic _defaultCurrency = HiveStorageManager.readDefaultCurrencyInfoData() ?? "\$";
  // final  _multiCurrency = HiveStorageManager.readMultiCurrencyDataMaps() as Map? ?? {};
  // Debug prints
  // print("[Currency] Raw multi-currency: $_multiCurrency");
   
  // Filter out empty keys from multi-currency map
  // validCurrencies = _multiCurrency.values.where((k) => k.isNotEmpty).toList().cast<String>();
  // baseCurrency = HiveStorageManager.readBaseCurrency().toString() ?? 'USD';
  
   // Debug print
  
 
 // Set initial currency in data map
//  addPropertyDataMap[ADD_PROPERTY_CURRENCY] = _defaultCurrency;
    _formItemsList = readQuickAddPropertyConfigFile();
    
    fetchNonce();
    _userVerifiedFuture = checkUserVerified();
  }

  @override
  void dispose() {
    nonce = "";
    imageNonce = "";
    // _defaultCurrency = '';
    _formItemsList = [];
    _addPropertyDataMapsList = [];
    addPropertyDataMap = {};

    super.dispose();
  }

  Future<bool> checkUserVerified() async {
    try {
      bool isVerificationEnabled = HiveStorageManager.readIsUserVerificationEnable() ?? false;

      if (!isVerificationEnabled) {
        print("User verification system is disabled, continuing...");
        return true;
      }

      print("User verification system is enabled, checking verification status...");

      ApiResponse<CheckUserVerifiedModel?> response = await _apiManager.checkUserVerification();
      if (response.success && response.result != null) {
        CheckUserVerifiedModel verificationData = response.result!;
        // print("Verification check successful: ${verificationData.message}");
        // print("Verification required: ${verificationData.verificationRequired}");

        if (verificationData.verificationRequired && !verificationData.isVerified) {
          // print(verificationData.message);
          _responsMessage = verificationData.message;
        UtilityMethods.printAttentionMessage("User Verification Status: ${verificationData.isVerified}\n$_responsMessage");

          // print("_responsMessage: $_responsMessage");
          return false;
        }

        return true;

      } else {
        /// API call failed
        print("Failed to check user verification: ${response.message}");

        return false;
      }

    } catch (e) {
      print("Error checking user verification: $e");

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _userVerifiedFuture,
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBarWidget(
              appBarTitle:
                 UtilityMethods.getLocalizedString("add_property"),
              onBackPressed: () => Navigator.pop(context),
            ),
            body: loadingIndicatorWidget(),
          );
        }
        bool isUserVerified = snapshot.data ?? false;
        return GestureDetector(
          onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
          child: Consumer<UserLoggedProvider>(builder: (context,login,child) {
              isLoggedIn = login.isLoggedIn!;

              return Scaffold(
                appBar: AppBarWidget(
                  appBarTitle: UtilityMethods.getLocalizedString("add_property"),
                ),
                body: Stack(
                  children: [
                    /// If The Verification is disabled or User is Verified, It will Show [true].
                    ///  Don't get confused with it!.
                  if(isUserVerified) ...  [SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: Column(
                        children: [
                          AddPropertyFormWidget(
                          infoDataMap: addPropertyDataMap,
                          formStateKey: formKey,
                          formSectionFieldsList: [],
                          formItemsFieldsList: _formItemsList,
                          listener: (dataMap) {
                            if (mounted) {
                              setState(() {
                                addPropertyDataMap.addAll(dataMap);
                              });
                            }
                          },
                        ),

                          AddPropertyButtonWidget(
                            onPressed: (){
                              if (HooksConfigurations.addPropertyActionHook != null) {
                                HooksConfigurations.addPropertyActionHook(
                                  context: context,
                                  addPropertyNonce: nonce,
                                  uploadImagesNonce: imageNonce,
                                  addPropertyDataMap: addPropertyDataMap,
                                  defaultAddPropertyFunc: () => startAddPropertyProcess(context),
                                );
                              } else {
                                if (formKey.currentState!.validate()) {
                                  formKey.currentState!.save();
                                  startAddPropertyProcess(context);
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),],
                    /// If User is not verified and Verification is enabled, It will Show [false].
                    /// But We are using ! Operator to reverse the condition and show the widget.
                    /// So, It will show the widget when User is not verified and Verification is enabled.
                    /// Don't get confused with it!.
                    if (!isUserVerified) userCannotAddProperty(),
                  ],
                ),
              );
            }
          ),
        );
      }
    );
  }

  List<HouziFormItem> readQuickAddPropertyConfigFile() {
    List<HouziFormItem> configList = [];
    String addPropertyConfigData = HiveStorageManager.readQuickAddPropertyConfigurations() ?? "";
    if (addPropertyConfigData.isNotEmpty) {
      List<dynamic> tempList = jsonDecode(addPropertyConfigData) ?? [];
      if (tempList.isNotEmpty) {
        configList = List<HouziFormItem>.from(tempList.map<HouziFormItem>((item) =>
            _apiManager.parseFormItemJson(item)).toList());;
      }
    }
    return configList;
  }
  Widget loadingIndicatorWidget() {
    return Container(
      height: (MediaQuery.of(context).size.height) / 2,
      margin: const EdgeInsets.only(top: 50),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 80,
        height: 20,
        child: BallBeatLoadingWidget(),
      ),
    );
  }
  Widget userCannotAddProperty() {
    return NoResultErrorWidget(
      headerErrorText: UtilityMethods.getLocalizedString("cannot_add_property"),
      bodyErrorText: _responsMessage,
      buttonText: 'Go Back',
      onButtonPressed: () {
        Navigator.pop(context); // Navigate back to previous screen
      },
    );
  }

  fetchNonce() async {
    ApiResponse response = await _apiManager.fetchAddPropertyNonceResponse();
    if (response.success) {
      nonce = response.result;
    }

    response = await _apiManager.fetchAddImageNonceResponse();
    if (response.success) {
      imageNonce = response.result;
    }
  }

  startAddPropertyProcess(BuildContext context) {
    /// Assigning current time in milliseconds as Local Id to the Property.
    if (mounted) {
      setState(() {
        addPropertyDataMap[ADD_PROPERTY_LOCAL_ID] = '${DateTime.now().millisecondsSinceEpoch}';
      });
    }

    if (isLoggedIn == true) {
      /// Assigning the Nonces, Login and Pending status to the Property.
      if(mounted) {
        setState(() {
          addPropertyDataMap[ADD_PROPERTY_NONCE] = nonce;
          addPropertyDataMap[ADD_PROPERTY_IMAGE_NONCE] = imageNonce;
          addPropertyDataMap[ADD_PROPERTY_LOGGED_IN] = 'login_true';
          addPropertyDataMap[ADD_PROPERTY_UPLOAD_STATUS] = ADD_PROPERTY_UPLOAD_STATUS_PENDING;
        });
      }

      /// Storing Property Data Map to Storage:
      // print("addPropertyDataMap:$addPropertyDataMap");
      _addPropertyDataMapsList.add(addPropertyDataMap);
      HiveStorageManager.storeAddPropertiesDataMaps(_addPropertyDataMapsList);

      /// Upload Property:
      PropertyManager().uploadProperty();

      /// Your Property is being uploaded Toast:
      _showToast(context, UtilityMethods.getLocalizedString("your_property_is_being_uploaded"));

      // /// Pop() the page and go back to Home Page.
      // Navigator.of(context).pop();

      /// Replace() the page with Properties and show uploading progress.
      UtilityMethods.navigateToRouteByReplacement(
        context: context,
        builder: (context) => Properties(showUploadingProgress: true),
      );

    } else if (isLoggedIn == false) {
      print("Logged in value: $isLoggedIn");

      /// Assigning the Login status to the Property.
      if (mounted) {
        setState(() {
          addPropertyDataMap[ADD_PROPERTY_LOGGED_IN] = 'login_false';
        });
      }

      /// Storing Property Data Map to Storage:
      _addPropertyDataMapsList.add(addPropertyDataMap);
      HiveStorageManager.storeAddPropertiesDataMaps(_addPropertyDataMapsList);

      _userNotLoggedInDialog(context);
    }
  }

  _showToast(BuildContext context, String msg) {
    ShowToastWidget(
      buildContext: context,
      text: msg,
    );
  }

  Future _userNotLoggedInDialog(BuildContext context) {
    return ShowDialogBoxWidget(
      context,
      title: UtilityMethods.getLocalizedString("you_are_not_logged_in"),
      textAlign: TextAlign.center,
      content: ButtonWidget(
        text: UtilityMethods.getLocalizedString("login"),
        onPressed: () {
          Route route = MaterialPageRoute(
            builder: (context) => UserSignIn(
                  (String closeOption) {
                if (closeOption == CLOSE) {
                  Navigator.pop(context);
                }
              },
            ),
          );
          Navigator.pushReplacement(context, route);
        },
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 20),
      elevation: 5,
    );
  }
}

class AddPropertyButtonWidget extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final void Function() onPressed;

  const AddPropertyButtonWidget({
    super.key,
    required this.onPressed,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      child: ButtonWidget(
        text: UtilityMethods.getLocalizedString("add_property"),
        onPressed: onPressed,
      ),
    );
  }
}
