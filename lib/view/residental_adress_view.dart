import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mpm/data/response/status.dart';
import 'package:mpm/model/CheckPinCode/Building.dart';
import 'package:mpm/model/CountryModel/CountryData.dart';
import 'package:mpm/model/State/StateData.dart';
import 'package:mpm/model/city/CityData.dart';
import 'package:mpm/model/documenttype/DocumentTypeModel.dart';
import 'package:mpm/model/membership/MemberShipData.dart';

import 'package:mpm/utils/app_constants.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';

import 'package:mpm/utils/textstyleclass.dart';
import 'package:mpm/view_model/controller/register/register_view_model.dart';

class PesidentalAdressView extends StatefulWidget {
  const PesidentalAdressView({super.key});

  @override
  State<PesidentalAdressView> createState() => _PesidentalAdressViewState();
}

class _PesidentalAdressViewState extends State<PesidentalAdressView> {
  String? _selectedDocs;
  final regiController = Get.put(RegisterController());

  File? _image; // Store the selected image
  final ImagePicker _picker = ImagePicker();
  int activeStep2 = 2;
  var fal = false.obs;
  List<XFile>? _mediaFileList;
  GlobalKey<FormState> _formKeyLogin = GlobalKey<FormState>();

  late FocusNode _pincodeFocusNode;
  late final List<TextEditingController> _addressControllers;
  bool _ignoreBuildingChange = false;

  bool _addressFieldsFilled() {
    final pincode = regiController.pincodeController.value.text.trim();
    final flatNo = regiController.housenoController.value.text.trim();
    final buildingName = regiController.buildingController.value.text.trim();
    final address = regiController.addressMemberController.value.text.trim();
    final area = regiController.areaController.value.text.trim();
    final zone = regiController.zoneController.value.text.trim();
    final buildingSelected = regiController.selectBuilding.value.trim();
    final buildingReady = buildingSelected.isNotEmpty &&
        (buildingSelected != 'other' || buildingName.isNotEmpty);

    final locationReady = regiController.countryNotFound.value
        ? regiController.cityController.value.text.trim().isNotEmpty &&
            regiController.stateController.value.text.trim().isNotEmpty &&
            regiController.countryController.value.text.trim().isNotEmpty
        : regiController.city_id.value.trim().isNotEmpty &&
            regiController.state_id.value.trim().isNotEmpty &&
            regiController.country_id.value.trim().isNotEmpty;

    return pincode.length == 6 &&
        flatNo.isNotEmpty &&
        buildingReady &&
        address.isNotEmpty &&
        area.isNotEmpty &&
        zone.isNotEmpty &&
        locationReady &&
        regiController.selectMemberShipType.value.trim().isNotEmpty &&
        regiController.saraswaniOptionId.value.trim().isNotEmpty &&
        regiController.selectDocumentType.value.trim().isNotEmpty &&
        regiController.userdocumentImage.value.trim().isNotEmpty;
  }

  void _refreshSubmit() {
    if (mounted) setState(() {});
  }

  void _onBuildingChanged(String value) {
    if (_ignoreBuildingChange) return;

    final query = value.trim().toLowerCase();
    final exact = regiController.checkPinCodeList.where((building) {
      final name =
          (building.buildingName ?? '').toString().trim().toLowerCase();
      return building.id?.toString() != 'other' && name == query;
    });

    if (exact.isNotEmpty) {
      regiController.selectBuilding(exact.first.id.toString());
      regiController.isBuilding.value = false;
    } else if (value.trim().isNotEmpty) {
      regiController.selectBuilding('other');
      regiController.isBuilding.value = true;
    } else {
      regiController.selectBuilding('');
      regiController.isBuilding.value = false;
    }
    _refreshSubmit();
  }

  void _selectBuildingSuggestion(Building building) {
    final name = (building.buildingName ?? '').toString();
    _ignoreBuildingChange = true;
    regiController.buildingController.value.text = name;
    regiController.buildingController.value.selection =
        TextSelection.collapsed(offset: name.length);
    _ignoreBuildingChange = false;
    regiController.selectBuilding(building.id.toString());
    regiController.isBuilding.value = false;
    FocusScope.of(context).unfocus();
    _refreshSubmit();
  }

  List<Building> _matchingBuildings(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return [];
    return regiController.checkPinCodeList.where((building) {
      final name =
          (building.buildingName ?? '').toString().trim().toLowerCase();
      return building.id?.toString() != 'other' && name.contains(needle);
    }).toList();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _pincodeFocusNode = FocusNode();

    regiController.pincodeController.value.addListener(() {
      final text = regiController.pincodeController.value.text;
      if (text.length == 6) {
        _performPincodeSearch(text, regiController);
        _pincodeFocusNode.unfocus();
      }
    });
    _addressControllers = [
      regiController.pincodeController.value,
      regiController.housenoController.value,
      regiController.buildingController.value,
      regiController.addressMemberController.value,
      regiController.areaController.value,
      regiController.zoneController.value,
      regiController.cityController.value,
      regiController.stateController.value,
      regiController.countryController.value,
    ];
    for (final controller in _addressControllers) {
      controller.addListener(_refreshSubmit);
    }
  }

  @override
  void dispose() {
    for (final controller in _addressControllers) {
      controller.removeListener(_refreshSubmit);
    }
    _pincodeFocusNode.dispose();
    super.dispose();
  }

  void _performPincodeSearch(String pincode, RegisterController controller) {
    if (pincode.isNotEmpty && pincode.length == 6) {
      print("Auto-searching pincode: $pincode");
      controller.zoneController.value.text = "";
      controller.getCheckPinCode(pincode);
    } else {
      Get.snackbar(
        "Error",
        "Please enter a valid 6-digit pincode",
        backgroundColor:
            ColorHelperClass.getColorFromHex(ColorResources.red_color),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        bottomNavigationBar: Container(
          margin:
              const EdgeInsets.only(bottom: 20, left: 20, right: 20, top: 10),
          height: 50,
          child: Padding(
            padding: const EdgeInsets.only(left: 6.0, right: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 130,
                  child: Container(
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
                      child: Text(AppConstants.back,
                          style: TextStyleClass.white16style),
                    ),
                  ),
                ),
                Obx(() {
                  final canSubmit =
                      _addressFieldsFilled() && !regiController.loading.value;
                  return SizedBox(
                    width: 130,
                    child: ElevatedButton(
                      onPressed: canSubmit
                          ? () {
                              if (_formKeyLogin.currentState!.validate()) {
                                void showErrorSnackbar(String message) {
                                  Get.snackbar(
                                    "Error",
                                    message,
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.TOP,
                                  );
                                }

                                if (regiController.selectBuilding.value == '') {
                                  showErrorSnackbar("Select Building Name");
                                  return;
                                }
                                if (regiController.selectDocumentType.value ==
                                    '') {
                                  showErrorSnackbar("Select Document Type");
                                  return;
                                }
                                if (regiController.userdocumentImage.value ==
                                    '') {
                                  showErrorSnackbar("Select Document Image");
                                  return;
                                }
                                if (regiController.selectMemberShipType.value ==
                                    '') {
                                  showErrorSnackbar("Select MemberShip Type");
                                  return;
                                }
                                regiController.userRegister(
                                  regiController.lmCodeValue.value,
                                  context,
                                );
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorHelperClass.getColorFromHex(
                            ColorResources.red_color),
                        disabledBackgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: regiController.loading.value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              AppConstants.submit,
                              style: TextStyleClass.white16style,
                            ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        body: Container(
          height: screenHeight,
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      margin: EdgeInsets.zero,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        AppConstants.welcome_mpm,
                        style: TextStyleClass.black20style,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'New Membership',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Form(
                      key: _formKeyLogin,
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 5, top: 20),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Residential Info',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Pincode
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(left: 5, right: 5),
                            child: TextFormField(
                              focusNode: _pincodeFocusNode,
                              keyboardType: TextInputType.number,
                              controller:
                                  regiController.pincodeController.value,
                              maxLength: 6,
                              decoration: InputDecoration(
                                labelText: 'Pin Code *',
                                counterText: '', // Remove character counter
                                border: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black),
                                ),
                                enabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.black),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.black38, width: 1),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 20),
                                labelStyle:
                                    const TextStyle(color: Colors.black),
                                hintText: 'Enter 6-digit pincode',
                                suffixIcon: Obx(() {
                                  // Show loading indicator when searching
                                  if (regiController.rxStatusBuilding.value ==
                                      Status.LOADING) {
                                    return const Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }),
                              ),
                              onChanged: (value) {
                                // Show loading state when user is typing (optional)
                                if (value.length == 6) {
                                  // This will trigger the listener we added in initState
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 20),

                          _buildEditableField(
                            'Flat No *',
                            regiController.housenoController.value,
                            'Enter Flat No',
                            '',
                          ),
                          const SizedBox(height: 20),

                          Padding(
                            padding: const EdgeInsets.only(left: 5, right: 5),
                            child: Material(
                              color: Colors.white,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(color: Colors.black),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    controller:
                                        regiController.buildingController.value,
                                    keyboardType: TextInputType.text,
                                    onChanged: _onBuildingChanged,
                                    decoration: const InputDecoration(
                                      labelText: 'Building Name *',
                                      labelStyle:
                                          TextStyle(color: Colors.black),
                                      hintText: 'Enter Building Name',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 20,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter building name';
                                      }
                                      return null;
                                    },
                                  ),
                                  Obx(() {
                                    final query = regiController
                                        .buildingController.value.text
                                        .trim();
                                    if (query.isEmpty) {
                                      return const SizedBox.shrink();
                                    }

                                    final selectedId =
                                        regiController.selectBuilding.value;
                                    final selected = regiController
                                        .checkPinCodeList
                                        .where((building) =>
                                            building.id?.toString() ==
                                            selectedId);
                                    if (selectedId != 'other' &&
                                        selected.isNotEmpty &&
                                        (selected.first.buildingName ?? '')
                                                .toString()
                                                .trim()
                                                .toLowerCase() ==
                                            query.toLowerCase()) {
                                      return const SizedBox.shrink();
                                    }

                                    final matches = _matchingBuildings(query);
                                    if (matches.isEmpty) {
                                      return const Padding(
                                        padding:
                                            EdgeInsets.fromLTRB(20, 0, 20, 12),
                                        child: Text(
                                          'This building name is not in the list. Enter the building name.',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 13,
                                          ),
                                        ),
                                      );
                                    }

                                    return ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxHeight: 220),
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        padding: EdgeInsets.zero,
                                        itemCount: matches.length,
                                        separatorBuilder: (_, __) =>
                                            const Divider(height: 1),
                                        itemBuilder: (context, index) {
                                          final building = matches[index];
                                          return ListTile(
                                            dense: true,
                                            title: Text(
                                              (building.buildingName ?? '')
                                                  .toString(),
                                            ),
                                            onTap: () =>
                                                _selectBuildingSuggestion(
                                                    building),
                                          );
                                        },
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          _buildEditableField(
                            'Address *',
                            regiController.addressMemberController.value,
                            'Enter Address',
                            '',
                          ),
                          const SizedBox(height: 20),

                          Obx(() {
                            return _buildEditableField(
                              'Area *',
                              regiController.areaController.value,
                              'Enter Area Name',
                              '',
                              readOnly: regiController.countryNotFound.value,
                            );
                          }),
                          const SizedBox(height: 20),

                          _buildEditableField(
                            "Mandal Zone *",
                            regiController.zoneController.value,
                            "Mandal Zone *",
                            "",
                            readOnly: true,
                          ),

                          Obx(() {
                            return Visibility(
                              visible: regiController.countryNotFound.value,
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  // City
                                  _buildEditableField(
                                    'City *',
                                    regiController.cityController.value,
                                    'Enter City Name',
                                    '',
                                    readOnly: true,
                                  ),
                                  const SizedBox(height: 20),
                                  // State
                                  SizedBox(
                                    width: double.infinity,
                                    child: _buildEditableField(
                                      'State *',
                                      regiController.stateController.value,
                                      'Enter State Name',
                                      '',
                                      readOnly: true,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  // Country
                                  SizedBox(
                                    width: double.infinity,
                                    child: _buildEditableField(
                                      'Country *',
                                      regiController.countryController.value,
                                      'Enter Country Name',
                                      '',
                                      readOnly: true,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          Obx(() {
                            return Visibility(
                              visible:
                                  regiController.countryNotFound.value == false,
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  // City Dropdown
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(
                                        left: 5, right: 5),
                                    child: Row(
                                      children: [
                                        Obx(() {
                                          if (regiController
                                                  .rxStatusCityLoading.value ==
                                              Status.LOADING) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 22),
                                              child: SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            );
                                          } else if (regiController
                                                  .rxStatusCityLoading.value ==
                                              Status.ERROR) {
                                            return const Center(
                                              child:
                                                  Text('Failed to load city'),
                                            );
                                          } else if (regiController
                                              .cityList.isEmpty) {
                                            return const Center(
                                              child: Text('No City available'),
                                            );
                                          } else {
                                            final selectedCity =
                                                regiController.city_id.value;
                                            return Expanded(
                                              child: InputDecorator(
                                                decoration: InputDecoration(
                                                  labelText:
                                                      selectedCity.isNotEmpty
                                                          ? 'City *'
                                                          : null,
                                                  border:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  enabledBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  focusedBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black38,
                                                        width: 1),
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20),
                                                  labelStyle: const TextStyle(
                                                      color: Colors.black),
                                                ),
                                                child: DropdownButton<String>(
                                                  dropdownColor: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  isExpanded: true,
                                                  underline: Container(),
                                                  hint: const Text(
                                                    'Select City *',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  value: selectedCity.isNotEmpty
                                                      ? selectedCity
                                                      : null,
                                                  items: regiController.cityList
                                                      .map((city) {
                                                    return DropdownMenuItem<
                                                        String>(
                                                      value: city.id.toString(),
                                                      child: Text(
                                                          city.cityName ??
                                                              'Unknown'),
                                                    );
                                                  }).toList(),
                                                  onChanged:
                                                      (String? newValue) {
                                                    if (newValue != null) {
                                                      regiController
                                                          .setSelectedCity(
                                                              newValue);
                                                    }
                                                  },
                                                ),
                                              ),
                                            );
                                          }
                                        }),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // State Dropdown
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(
                                        left: 5, right: 5),
                                    child: Row(
                                      children: [
                                        Obx(() {
                                          if (regiController
                                                  .rxStatusStateLoading.value ==
                                              Status.LOADING) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 22),
                                              child: SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            );
                                          } else if (regiController
                                                  .rxStatusStateLoading.value ==
                                              Status.ERROR) {
                                            return const Center(
                                              child:
                                                  Text('Failed to load state'),
                                            );
                                          } else if (regiController
                                              .stateList.isEmpty) {
                                            return const Center(
                                              child: Text('No State available'),
                                            );
                                          } else {
                                            final selectedState =
                                                regiController.state_id.value;
                                            return Expanded(
                                              child: InputDecorator(
                                                decoration: InputDecoration(
                                                  labelText:
                                                      selectedState.isNotEmpty
                                                          ? 'State *'
                                                          : null,
                                                  border:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  enabledBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  focusedBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black38,
                                                        width: 1),
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20),
                                                  labelStyle: const TextStyle(
                                                      color: Colors.black),
                                                ),
                                                child: DropdownButton<String>(
                                                  dropdownColor: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  isExpanded: true,
                                                  underline: Container(),
                                                  hint: const Text(
                                                    'Select State *',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  value:
                                                      selectedState.isNotEmpty
                                                          ? selectedState
                                                          : null,
                                                  items: regiController
                                                      .stateList
                                                      .map((state) {
                                                    return DropdownMenuItem<
                                                        String>(
                                                      value:
                                                          state.id.toString(),
                                                      child: Text(
                                                          state.stateName ??
                                                              'Unknown'),
                                                    );
                                                  }).toList(),
                                                  onChanged:
                                                      (String? newValue) {
                                                    if (newValue != null) {
                                                      regiController
                                                          .setSelectedState(
                                                              newValue);
                                                    }
                                                  },
                                                ),
                                              ),
                                            );
                                          }
                                        }),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Country Dropdown
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(
                                        left: 5, right: 5),
                                    child: Row(
                                      children: [
                                        Obx(() {
                                          if (regiController
                                                  .rxStatusCountryLoading
                                                  .value ==
                                              Status.LOADING) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10, horizontal: 22),
                                              child: SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            );
                                          } else if (regiController
                                                  .rxStatusCountryLoading
                                                  .value ==
                                              Status.ERROR) {
                                            return const Center(
                                              child: Text(
                                                  'Failed to load country'),
                                            );
                                          } else if (regiController
                                              .countryList.isEmpty) {
                                            return const Center(
                                              child:
                                                  Text('No Country available'),
                                            );
                                          } else {
                                            final selectedCountry =
                                                regiController.country_id.value;
                                            return Expanded(
                                              child: InputDecorator(
                                                decoration: InputDecoration(
                                                  labelText:
                                                      selectedCountry.isNotEmpty
                                                          ? 'Country *'
                                                          : null,
                                                  border:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  enabledBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black),
                                                  ),
                                                  focusedBorder:
                                                      const OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: Colors.black38,
                                                        width: 1),
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20),
                                                  labelStyle: const TextStyle(
                                                      color: Colors.black),
                                                ),
                                                child: DropdownButton<String>(
                                                  dropdownColor: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  isExpanded: true,
                                                  underline: Container(),
                                                  hint: const Text(
                                                    'Select Country *',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  value:
                                                      selectedCountry.isNotEmpty
                                                          ? selectedCountry
                                                          : null,
                                                  items: regiController
                                                      .countryList
                                                      .map((country) {
                                                    return DropdownMenuItem<
                                                        String>(
                                                      value:
                                                          country.id.toString(),
                                                      child: Text(
                                                          country.countryName ??
                                                              'Unknown'),
                                                    );
                                                  }).toList(),
                                                  onChanged:
                                                      (String? newValue) {
                                                    if (newValue != null) {
                                                      regiController
                                                          .setSelectedCountry(
                                                              newValue);
                                                    }
                                                  },
                                                ),
                                              ),
                                            );
                                          }
                                        }),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 20),

                          // Membership
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(left: 5, right: 5),
                            child: Row(
                              children: [
                                Obx(() {
                                  if (!fal.value) {
                                    regiController.getMemberShip();
                                    fal.value = true;
                                  }

                                  final status = regiController
                                      .rxStatusMemberShipTYpe.value;

                                  if (status == Status.LOADING) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 22),
                                      child: SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    );
                                  }

                                  String? message;
                                  if (status == Status.ERROR) {
                                    message = 'No Data';
                                  } else if (regiController
                                      .memberShipList.isEmpty) {
                                    message =
                                        'No Membership available under 18';
                                  }

                                  if (message != null) {
                                    return Expanded(
                                      child: InputDecorator(
                                        decoration: const InputDecoration(
                                          labelText: 'Membership *',
                                          border: OutlineInputBorder(),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors.black38,
                                                width: 1),
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 16),
                                          labelStyle:
                                              TextStyle(color: Colors.black),
                                        ),
                                        child: Text(
                                          message,
                                          style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    );
                                  }

                                  // Normal Dropdown UI
                                  final selectedMember =
                                      regiController.selectMemberShipType.value;
                                  return Expanded(
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: selectedMember.isNotEmpty
                                            ? 'Membership *'
                                            : null,
                                        border: const OutlineInputBorder(
                                          borderSide:
                                              BorderSide(color: Colors.black),
                                        ),
                                        enabledBorder: const OutlineInputBorder(
                                          borderSide:
                                              BorderSide(color: Colors.black),
                                        ),
                                        focusedBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Colors.black38, width: 1),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 20),
                                        labelStyle: const TextStyle(
                                            color: Colors.black),
                                      ),
                                      child: DropdownButton<String>(
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        isExpanded: true,
                                        underline: Container(),
                                        hint: const Text(
                                          'Membership *',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        value: selectedMember.isNotEmpty
                                            ? selectedMember
                                            : null,
                                        items: regiController.memberShipList
                                            .map((ms) {
                                          return DropdownMenuItem<String>(
                                            value: ms.id.toString(),
                                            child: Text(
                                                "${ms.membershipName ?? 'Unknown'} - Rs ${ms.price ?? '0'}"),
                                          );
                                        }).toList(),
                                        onChanged: (String? newValue) {
                                          if (newValue != null) {
                                            regiController
                                                .selectMemberShipType(newValue);
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Saraswani Option
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(left: 5, right: 5),
                            child: Row(
                              children: [
                                Obx(() {
                                  if (regiController.rxStatusLoading.value ==
                                      Status.LOADING) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 22),
                                      child: SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    );
                                  } else if (regiController
                                          .rxStatusLoading.value ==
                                      Status.ERROR) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 22),
                                      child: Text(
                                          'Failed to load Saraswani options'),
                                    );
                                  } else if (regiController
                                      .saraswaniOptionList.isEmpty) {
                                    return const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child:
                                          Text('No Saraswani option available'),
                                    );
                                  } else {
                                    // Check if selected membership is "Non Member"
                                    bool isNonMember = false;
                                    if (regiController.selectMemberShipType
                                        .value.isNotEmpty) {
                                      final selectedMembership = regiController
                                          .memberShipList
                                          .firstWhere(
                                        (ms) =>
                                            ms.id.toString() ==
                                            regiController
                                                .selectMemberShipType.value,
                                        orElse: () => MemberShipData(),
                                      );
                                      isNonMember = (selectedMembership
                                                  .membershipName
                                                  ?.toLowerCase() ??
                                              '') ==
                                          'non member';
                                    }

                                    // Filter options based on membership type
                                    final filteredOptions = isNonMember
                                        ? regiController.saraswaniOptionList
                                            .where((option) => (option
                                                        .saraswaniOption
                                                        ?.toLowerCase() ??
                                                    '')
                                                .contains('soft'))
                                        : regiController.saraswaniOptionList;

                                    final selectedOption =
                                        regiController.saraswaniOptionId.value;
                                    return Expanded(
                                      child: InputDecorator(
                                        decoration: InputDecoration(
                                          labelText: selectedOption.isNotEmpty
                                              ? 'Saraswani Option *'
                                              : null,
                                          border: const OutlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          enabledBorder:
                                              const OutlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder:
                                              const OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors.black38,
                                                width: 1),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 20, vertical: 4),
                                          labelStyle: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        child: DropdownButton<String>(
                                          dropdownColor: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          isExpanded: true,
                                          underline: Container(),
                                          hint: const Text(
                                            'Saraswani Option *',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          value: selectedOption.isNotEmpty
                                              ? selectedOption
                                              : null,
                                          items: filteredOptions.map((option) {
                                            return DropdownMenuItem<String>(
                                              value: option.id.toString(),
                                              child: Text(option.saraswaniOption
                                                      ?.toString() ??
                                                  'Unknown'),
                                            );
                                          }).toList(),
                                          onChanged: (String? newValue) {
                                            if (newValue != null) {
                                              regiController.saraswaniOptionId
                                                  .value = newValue;
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  }
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Address Proof
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(left: 5, right: 5),
                            child: Row(
                              children: [
                                Obx(() {
                                  if (regiController.rxStatusDocument.value ==
                                      Status.LOADING) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 22),
                                      child: SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    );
                                  } else if (regiController
                                          .rxStatusDocument.value ==
                                      Status.ERROR) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 22),
                                      child: Text('No Data'),
                                    );
                                  } else if (regiController
                                      .documntTypeList.isEmpty) {
                                    return const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No Address Proof available'),
                                    );
                                  } else {
                                    final selectedProof =
                                        regiController.selectDocumentType.value;
                                    return Expanded(
                                      child: InputDecorator(
                                        decoration: InputDecoration(
                                          labelText: selectedProof.isNotEmpty
                                              ? 'Address Proof *'
                                              : null,
                                          border: const OutlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          enabledBorder:
                                              const OutlineInputBorder(
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder:
                                              const OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: Colors.black38,
                                                width: 1),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 20),
                                          labelStyle: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        child: DropdownButton<String>(
                                          dropdownColor: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          isExpanded: true,
                                          underline: Container(),
                                          hint: const Text(
                                            'Address Proof *',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          value: selectedProof.isNotEmpty
                                              ? selectedProof
                                              : null,
                                          items: regiController.documntTypeList
                                              .map((doc) {
                                            return DropdownMenuItem<String>(
                                              value: doc.id.toString(),
                                              child: Text(doc.documentType
                                                      ?.toString() ??
                                                  'Unknown'),
                                            );
                                          }).toList(),
                                          onChanged: (String? newValue) {
                                            if (newValue != null) {
                                              regiController
                                                  .setDocumentType(newValue);
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  }
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          if (_image == null)
                            ElevatedButton(
                              onPressed: () => _showAddressProofPicker(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    ColorHelperClass.getColorFromHex(
                                        ColorResources.red_color),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              child: const SizedBox(
                                width: double.infinity,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Text(
                                    "Upload Address Proof *",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          else
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 180,
                                height: 140,
                                child: Stack(
                                  children: [
                                    GestureDetector(
                                      onTap: () =>
                                          _showAddressProofPicker(context),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          _image!,
                                          width: 450,
                                          height: 450,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _image = null;
                                          });
                                          regiController
                                              .userdocumentImage.value = '';
                                        },
                                        child: const CircleAvatar(
                                          radius: 12,
                                          backgroundColor: Colors.black54,
                                          child: Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),

                          // Terms and Condition
                          Container(
                            width: double.infinity,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Obx(() => Checkbox(
                                      value: regiController.isChecked.value,
                                      onChanged: regiController.toggleCheckbox,
                                    )),
                                Text(
                                  'Accept Terms and Condition ',
                                  style: TextStyleClass.red12style,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller,
      String hintText, String validationMessage,
      {bool obscureText = false, bool readOnly = false}) {
    return Container(
      margin: const EdgeInsets.only(left: 5, right: 5),
      child: TextFormField(
        keyboardType: TextInputType.text,
        controller: controller,
        obscureText: obscureText,
        readOnly: readOnly,
        style: const TextStyle(color: Colors.black), // Text color set to black
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
              color: Colors.black), // Label text color set to black
          hintText: hintText,
          hintStyle: const TextStyle(
              color: Colors.black54), // Slightly dimmed black for hint text
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black38, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 20,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return validationMessage;
          }
          return null;
        },
      ),
    );
  }

  void _showAddressProofPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewPadding.bottom + 10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Upload Address Proof',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.close,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading:
                      const Icon(Icons.camera_alt, color: Colors.redAccent),
                  title: const Text('Take a Picture'),
                  onTap: () async {
                    Navigator.pop(context);
                    final picked = await _picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 70,
                    );
                    if (picked != null) {
                      setState(() {
                        _image = File(picked.path);
                      });
                      regiController.userdocumentImage.value = picked.path;
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image, color: Colors.orange),
                  title: const Text('Choose from Gallery'),
                  onTap: () async {
                    Navigator.pop(context);
                    final picked = await _picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 70,
                    );
                    if (picked != null) {
                      setState(() {
                        _image = File(picked.path);
                      });
                      regiController.userdocumentImage.value = picked.path;
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
