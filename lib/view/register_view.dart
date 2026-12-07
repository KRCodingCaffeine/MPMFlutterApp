import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mpm/data/response/status.dart';
import 'package:mpm/model/search/SearchData.dart';
import 'package:mpm/utils/app_constants.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/utils/textstyleclass.dart';
import 'package:mpm/view_model/controller/register/register_view_model.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final regiController = Get.put(RegisterController());
  int activeStep = 0;
  int activeStep2 = 0;
  int reachedStep = 0;
  int upperBound = 5;
  double progress = 0.2;

  TextEditingController lmCodeCOntroller = TextEditingController();
  TextEditingController otpCOntroller = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  Timer? _searchDebounce;
  bool _ignoreSearchChange = false;
  String _lastCheckedOtp = '';

  @override
  void dispose() {
    _searchDebounce?.cancel();
    lmCodeCOntroller.dispose();
    otpCOntroller.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _onNameOrCodeChanged(String value) {
    if (_ignoreSearchChange) return;

    _searchDebounce?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      regiController.memberList.clear();
      regiController.setRxMemberRequest(Status.IDLE);
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      regiController.checkLMcode(query);
    });
  }

  String _memberLabel(SearchData member) {
    final name = [
      member.firstName,
      member.middleName,
      member.lastName,
    ].where((part) => (part ?? '').trim().isNotEmpty).join(' ');
    final code = (member.memberCode ?? '').trim();
    if (code.isNotEmpty && name.isNotEmpty) return '$code - $name';
    if (name.isNotEmpty) return name;
    return code;
  }

  void _selectSuggestion(SearchData member) {
    final label = _memberLabel(member);
    _ignoreSearchChange = true;
    lmCodeCOntroller.text = label;
    lmCodeCOntroller.selection =
        TextSelection.collapsed(offset: label.length);
    _ignoreSearchChange = false;

    regiController.memberList.clear();
    regiController.setRxMemberRequest(Status.IDLE);
    regiController.selectMember(member);
    regiController.lmCodeValue.value = (member.memberCode ?? '').toString();

    otpCOntroller.clear();
    _lastCheckedOtp = '';
    Get.snackbar(
      'OTP',
      'OTP is sending',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor:
          ColorHelperClass.getColorFromHex(ColorResources.red_color),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    regiController.sendProposerOtp(member);
    _otpFocusNode.requestFocus();
  }

  void _onOtpChanged(String value) {
    final otp = value.trim();
    if (otp.length < 4) {
      _lastCheckedOtp = '';
      return;
    }
    if (otp.length == 4 && otp != _lastCheckedOtp) {
      _lastCheckedOtp = otp;
      regiController.checkOtp(otp, context);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    regiController.getGender();
    regiController.getMaritalStatus();
    regiController.getBloodGroup();
    regiController.getDocumentType();
    regiController.getMemberShip();
    regiController.getMemberSalutation();
    regiController.getCountry();
    regiController.getState();
    regiController.getCity();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        bottomNavigationBar: Container(
          margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
          height: 50,
          child: Padding(
            padding: const EdgeInsets.only(left: 6.0, right: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 160,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorHelperClass.getColorFromHex(
                        ColorResources.red_color),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Back to Login',
                      style: TextStyleClass.white16style),
                ),
              ),
            ),
          ),
        ),
        backgroundColor: Colors.grey[100],
        body: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.only(top: 50),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                Container(
                  margin: EdgeInsets.zero,
                  child: Align(
                    alignment: Alignment
                        .topCenter,
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 100,
                      height: 100,
                      fit: BoxFit
                          .cover,
                    ),
                  ),
                ),
                Text(AppConstants.welcome_mpm,
                    style: TextStyleClass.black20style),
                const SizedBox(
                  height: 5,
                ),
                const Text(
                  'New Membership',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      const Padding(
                        padding: EdgeInsets.only(left: 5, top: 20),
                        child: Align(
                          alignment: Alignment
                              .centerLeft,
                          child: Text(
                            'Proposer',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 5, right: 5),
                          child: Material(
                          color: Colors.white,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: lmCodeCOntroller,
                                keyboardType: TextInputType.text,
                                onChanged: _onNameOrCodeChanged,
                                decoration: InputDecoration(
                                  hintText: 'Name / LM Code *',
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 20,
                                  ),
                                  suffixIcon: Obx(() {
                                    if (regiController
                                            .rxStatusMemberLoading.value !=
                                        Status.LOADING) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color:
                                              ColorHelperClass.getColorFromHex(
                                            ColorResources.red_color,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              Obx(() {
                                final status =
                                    regiController.rxStatusMemberLoading.value;
                                final members = regiController.memberList;
                                final hasQuery =
                                    lmCodeCOntroller.text.trim().length >= 2;

                                if (!hasQuery ||
                                    status == Status.IDLE ||
                                    status == Status.LOADING) {
                                  return const SizedBox.shrink();
                                }

                                if (status == Status.ERROR || members.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text('No member available'),
                                    ),
                                  );
                                }

                                return ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxHeight: 220),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    itemCount: members.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final member = members[index];
                                      return ListTile(
                                        dense: true,
                                        title: Text(_memberLabel(member)),
                                        onTap: () => _selectSuggestion(member),
                                      );
                                    },
                                  ),
                                );
                              }),
                            ],
                          ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // OTP Validation
                      SizedBox(
                        width: double.infinity,
                        child: Container(
                          margin: const EdgeInsets.only(left: 5, right: 5),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: TextFormField(
                            controller: otpCOntroller,
                            focusNode: _otpFocusNode,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: _onOtpChanged,
                            decoration: const InputDecoration(
                              hintText: AppConstants.enterotppro,
                              counterText: '',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
