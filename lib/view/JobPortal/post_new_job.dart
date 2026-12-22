import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mpm/data/response/status.dart';
import 'package:mpm/model/BusinessProfile/BusinessOccupationProfile/BusinessOccupationProfileData.dart';
import 'package:mpm/model/State/StateData.dart';
import 'package:mpm/model/city/CityData.dart';
import 'package:mpm/repository/BusinessProfileRepo/business_occupation_profile_repository/business_occupation_profile_repo.dart';
import 'package:mpm/repository/JobPortal/CreateJobRepo/create_job_repository.dart';
import 'package:mpm/repository/JobPortal/UploadJobProfileDocumentRepo/upload_job_profile_document_repository.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view/JobPortal/register_for_recruiter.dart';
import 'package:mpm/view_model/controller/dashboard/NewMemberController.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class PostNewJob extends StatefulWidget {
  final List<BusinessOccupationProfileData> initialBusinessProfiles;

  const PostNewJob({
    super.key,
    required this.initialBusinessProfiles,
  });

  @override
  State<PostNewJob> createState() => _PostNewJobState();
}

class _PostNewJobState extends State<PostNewJob> {
  final UploadJobProfileDocumentRepository uploadJobProfileDocumentRepository =
      UploadJobProfileDocumentRepository();
  final ImagePicker _picker = ImagePicker();
  final UdateProfileController profileController =
      Get.find<UdateProfileController>();
  final NewMemberController regiController = Get.put(NewMemberController());

  List<BusinessOccupationProfileData> businessProfiles = [];
  File? jobSummaryFile;
  String? selectedBusinessId;
  String? selectedBusinessName;
  bool isSubmittingJob = false;
  bool isLoadingBusiness = false;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController salaryMinController = TextEditingController();
  final TextEditingController salaryMaxController = TextEditingController();
  String salaryVisible = "1";
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController qualificationController = TextEditingController();
  final TextEditingController experienceMinController = TextEditingController();
  final TextEditingController experienceMaxController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();
  final TextEditingController vacancyController = TextEditingController();
  final TextEditingController lastDateController = TextEditingController();
  final TextEditingController internshipPeriodController =
      TextEditingController();

  String selectedOccupationId = "";
  String selectedProfessionId = "";
  String selectedSpecializationId = "";
  String selectedJobType = 'Full-time';
  String selectedWorkMode = 'On-site';
  final List<String> jobTypes = ['Full-time', 'Part-time', 'Internship'];
  final List<String> workModes = ['On-site', 'Work From Home', 'Hybrid'];
  final FocusNode vacancyFocusNode = FocusNode();
  final Color _brandColor =
      ColorHelperClass.getColorFromHex(ColorResources.logo_color);
  final Color _redColor =
      ColorHelperClass.getColorFromHex(ColorResources.red_color);

  @override
  void initState() {
    super.initState();
    businessProfiles = widget.initialBusinessProfiles;
    if (businessProfiles.isEmpty) {
      loadBusinessProfiles();
    }
    _initializeForm();
  }

  Future<void> loadBusinessProfiles() async {
    try {
      setState(() => isLoadingBusiness = true);

      final memberId = profileController.memberId.value;
      final response = await BusinessOccupationProfileRepository()
          .fetchBusinessOccupationProfiles(memberId: memberId);

      if (response.status == true && response.data != null && mounted) {
        setState(() => businessProfiles = response.data!);
      }
    } catch (e) {
      debugPrint("Business Fetch Error: $e");
    } finally {
      if (mounted) setState(() => isLoadingBusiness = false);
    }
  }

  bool _isPostJobFormValid() {
    final hasCompany = _shouldShowCompanyNameInput()
        ? companyController.text.trim().isNotEmpty
        : (selectedBusinessId ?? "").trim().isNotEmpty;

    final hasTitle = titleController.text.trim().isNotEmpty;
    final hasDescription = descriptionController.text.trim().isNotEmpty;
    final hasJobSummary = jobSummaryFile != null;
    final hasState = regiController.state_id.value.trim().isNotEmpty;
    final hasCity = regiController.city_id.value.trim().isNotEmpty;
    final hasJobType = selectedJobType.trim().isNotEmpty;
    final hasWorkMode = selectedWorkMode.trim().isNotEmpty;

    return hasCompany &&
        hasTitle &&
        hasDescription &&
        hasJobSummary &&
        hasState &&
        hasCity &&
        _hasValidVacancyCount() &&
        hasJobType &&
        hasWorkMode &&
        !_hasInvalidMinMax();
  }

  String? _vacancyCountError() {
    final text = vacancyController.text.trim();
    if (text.isEmpty) return null;

    final count = int.tryParse(text);
    if (count == null || count <= 0) {
      return "Number of vacancies cannot be zero";
    }
    return null;
  }

  bool _hasValidVacancyCount() {
    final count = int.tryParse(vacancyController.text.trim());
    return count != null && count > 0;
  }

  double? _parseRangeValue(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '').trim();
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  String? _maximumLowerThanMinimumError(String minimum, String maximum) {
    final minValue = _parseRangeValue(minimum);
    final maxValue = _parseRangeValue(maximum);
    if (minValue == null || maxValue == null) return null;
    if (maxValue < minValue) {
      return "Maximum cannot be lower than minimum";
    }
    return null;
  }

  bool _hasInvalidMinMax() {
    final salaryError = salaryVisible == "1"
        ? _maximumLowerThanMinimumError(
            salaryMinController.text,
            salaryMaxController.text,
          )
        : null;
    final experienceError = _maximumLowerThanMinimumError(
      experienceMinController.text,
      experienceMaxController.text,
    );
    return salaryError != null || experienceError != null;
  }

  String _getSelectedCityName() {
    final selectedCityId = regiController.city_id.value;

    if (selectedCityId.isEmpty) return locationController.text.trim();

    final selectedCity = regiController.cityList.firstWhereOrNull(
      (city) => city.id.toString() == selectedCityId,
    );

    return selectedCity?.cityName?.trim() ?? locationController.text.trim();
  }

  bool _shouldShowCompanyNameInput() {
    if (businessProfiles.isEmpty) return true;

    if (selectedBusinessId == null || selectedBusinessId!.isEmpty) {
      return !businessProfiles.any(
        (business) => (business.businessName ?? "").trim().isNotEmpty,
      );
    }

    final selectedBusiness = businessProfiles.firstWhereOrNull(
      (business) =>
          business.memberBusinessOccupationProfileId == selectedBusinessId,
    );

    return (selectedBusiness?.businessName ?? "").trim().isEmpty;
  }

  Future<String> _getLoggedInMemberId() async {
    final session = await SessionManager.getSession();
    final sessionMemberId = session?.memberId?.toString().trim() ?? "";

    if (sessionMemberId.isNotEmpty) return sessionMemberId;

    return profileController.memberId.value.trim();
  }

  String _cleanNumberForApi(String value, {String fallback = "0"}) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '').trim();
    return cleaned.isEmpty ? fallback : cleaned;
  }

  Future<void> _submitJob() async {
    if (!_isPostJobFormValid()) return;

    final locationName = _getSelectedCityName();
    final loggedInMemberId = await _getLoggedInMemberId();

    final body = {
      "member_id": loggedInMemberId,
      "member_business_occupation_profile_id": selectedBusinessId ?? "0",
      "company_name": companyController.text.trim(),
      "title": titleController.text.trim(),
      "description": descriptionController.text.trim(),
      "occupation_id":
          selectedOccupationId.isEmpty ? "0" : selectedOccupationId,
      "occupation_profession_id":
          selectedProfessionId.isEmpty ? "0" : selectedProfessionId,
      "occupation_specialization_id":
          selectedSpecializationId.isEmpty ? "0" : selectedSpecializationId,
      "location": locationName,
      "city_id": regiController.city_id.value,
      "area_name": areaController.text.trim().isEmpty
          ? null
          : areaController.text.trim(),
      "salary_min": salaryVisible == "1"
          ? _cleanNumberForApi(salaryMinController.text)
          : "0",
      "salary_max": salaryVisible == "1"
          ? _cleanNumberForApi(salaryMaxController.text)
          : "0",
      "salary_visible": salaryVisible,
      "experience_min_years": _cleanNumberForApi(experienceMinController.text),
      "experience_max_years": _cleanNumberForApi(experienceMaxController.text),
      "no_of_vacancy": _cleanNumberForApi(vacancyController.text),
      "last_apply_date": _formatDateForApi(lastDateController.text),
      "work_type": _getWorkType(),
      "work_mode": _getWorkMode(),
      "status": "published",
      "created_by": loggedInMemberId,
    };

    setState(() => isSubmittingJob = true);

    try {
      final response = await CreateJobRepository().createJob(body);

      if (response.status == true) {
        final createdJobId = response.data?.jobId?.trim() ?? "";

        if (jobSummaryFile != null &&
            createdJobId.isNotEmpty &&
            loggedInMemberId.isNotEmpty) {
          final uploadResponse =
              await uploadJobProfileDocumentRepository.uploadJobProfileDocument(
            memberId: loggedInMemberId,
            jobId: createdJobId,
            filePath: jobSummaryFile!.path,
          );

          if (uploadResponse.status != true) {
            throw Exception(uploadResponse.message.isNotEmpty
                ? uploadResponse.message
                : "Job saved, but failed to upload job description");
          }
        } else if (jobSummaryFile != null && createdJobId.isEmpty) {
          throw Exception(
              "Job saved, but job id was missing for job description upload");
        } else if (jobSummaryFile != null && loggedInMemberId.isEmpty) {
          throw Exception(
              "Job saved, but member id was missing for job description upload");
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? "Job saved successfully"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        Navigator.pop(context, true);
      } else {
        throw Exception(response.message ?? "Failed to save job");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to save job: $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => isSubmittingJob = false);
    }
  }

  String _formatDateForApi(String date) {
    try {
      if (date.isEmpty) return "";
      final parts = date.split('/');
      if (parts.length == 3) {
        return "${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}";
      }
      return date;
    } catch (e) {
      return date;
    }
  }

  String _getWorkType() {
    switch (selectedJobType) {
      case "Full-time":
        return "full_time";
      case "Part-time":
        return "part_time";
      case "Internship":
        return "internship";
      default:
        return "full_time";
    }
  }

  String _getWorkMode() {
    switch (selectedWorkMode) {
      case "On-site":
        return "onsite";
      case "Work From Home":
        return "remote";
      case "Hybrid":
        return "hybrid";
      default:
        return "onsite";
    }
  }

  void _initializeForm() {
    titleController.clear();
    companyController.clear();
    locationController.clear();
    areaController.clear();
    salaryMinController.clear();
    salaryMaxController.clear();
    descriptionController.clear();
    qualificationController.clear();
    experienceMinController.clear();
    experienceMaxController.clear();
    internshipPeriodController.clear();
    skillsController.clear();
    vacancyController.clear();
    lastDateController.clear();

    selectedOccupationId = "";
    selectedProfessionId = "";
    selectedSpecializationId = "";
    selectedBusinessId = null;
    selectedBusinessName = null;
    jobSummaryFile = null;

    Future.delayed(Duration.zero, () async {
      regiController.setSelectedState("");
      regiController.setSelectedCity("");
      regiController.setCity(<CityData>[]);
      if (regiController.stateList.isEmpty) {
        await regiController.getState();
      }
      if (mounted) setState(() {});
    });
    areaController.clear();
    selectedJobType = "Full-time";
    selectedWorkMode = "On-site";
  }

  Widget _buildForm() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildRecruiterHint(),
          if (isLoadingBusiness) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 2),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                if (_shouldShowCompanyNameInput())
                  _buildTextField(
                    "Company Name *",
                    controller: companyController,
                    hint: "Enter company / business name",
                    onChanged: (_) => setState(() {}),
                  )
                else
                  _buildBusinessDropdown(
                    label: "Company Name *",
                    selectedValue: selectedBusinessId ?? "",
                  ),
                _buildTextField(
                  "Job Title *",
                  controller: titleController,
                  hint: "e.g. Software Engineer",
                  onChanged: (_) => setState(() {}),
                ),
                _buildTextField(
                  "Brief Job Description *",
                  controller: descriptionController,
                  hint: "Enter responsibilities and requirements",
                  maxLines: 4,
                  onChanged: (_) => setState(() {}),
                ),
                _buildStateDropdown(
                  label: "State *",
                  onSelectionChanged: () => setState(() {}),
                ),
                _buildCityDropdown(
                  label: "City *",
                  onSelectionChanged: () => setState(() {}),
                ),
                _buildAreaFieldForSelectedCity(),
                _buildDropdown(
                  label: "Salary Visible *",
                  items: const ["Yes", "No"],
                  selectedValue: salaryVisible == "1" ? "Yes" : "No",
                  onChanged: (val) {
                    setState(() {
                      salaryVisible = val == "Yes" ? "1" : "0";
                      if (salaryVisible == "0") {
                        salaryMinController.clear();
                        salaryMaxController.clear();
                      }
                    });
                  },
                ),
                if (salaryVisible == "1") ...[
                  _buildTextField(
                    "Salary Minimum",
                    controller: salaryMinController,
                    hint: "e.g. 25000",
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                  _buildTextField(
                    "Salary Maximum",
                    controller: salaryMaxController,
                    hint: "e.g. 50000",
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) => setState(() {}),
                    errorText: _maximumLowerThanMinimumError(
                      salaryMinController.text,
                      salaryMaxController.text,
                    ),
                  ),
                ],
                _buildTextField(
                  "Minimum Experience (Years)",
                  controller: experienceMinController,
                  hint: "e.g. 1",
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                _buildTextField(
                  "Maximum Experience (Years)",
                  controller: experienceMaxController,
                  hint: "e.g. 5",
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (_) => setState(() {}),
                  errorText: _maximumLowerThanMinimumError(
                    experienceMinController.text,
                    experienceMaxController.text,
                  ),
                ),
                _buildTextField(
                  "Number of Vacancies *",
                  controller: vacancyController,
                  hint: "e.g. 3",
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  focusNode: vacancyFocusNode,
                  onChanged: (value) {
                    setState(() {});
                    if (value.length == 2) {
                      FocusScope.of(context).unfocus();
                    }
                  },
                  errorText: _vacancyCountError(),
                ),
                themedDatePickerField(
                  context: context,
                  label: "Last Date to Apply",
                  hint: "Select last application date",
                  controller: lastDateController,
                  onChanged: () => setState(() {}),
                ),
                _buildDropdown(
                  label: "Job Type *",
                  items: jobTypes,
                  selectedValue: selectedJobType,
                  onChanged: (val) {
                    setState(() {
                      selectedJobType = val;
                      if (selectedJobType != "Internship") {
                        internshipPeriodController.clear();
                      }
                    });
                  },
                ),
                if (selectedJobType == "Internship")
                  _buildTextField(
                    "Internship Time Period",
                    controller: internshipPeriodController,
                    hint: "e.g. 3 Months",
                    onChanged: (_) => setState(() {}),
                  ),
                _buildDropdown(
                  label: "Work Mode *",
                  items: workModes,
                  selectedValue: selectedWorkMode,
                  onChanged: (val) {
                    setState(() => selectedWorkMode = val);
                  },
                ),
                buildJobSummaryUploadField(
                  context: context,
                  file: jobSummaryFile,
                  buttonText: "Upload Job Description *",
                  onPick: () {
                    _showImagePicker(context, (file) {
                      setState(() => jobSummaryFile = file);
                    });
                  },
                  onRemove: () {
                    setState(() => jobSummaryFile = null);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecruiterHint() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const RegisterForRecruiter(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF4FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBFD3F5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade800, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Complete recruiter registration first",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Before publishing this vacancy, please update Register for Recruiter. Confirm whether you are hiring personally or nominating company staff so applications are directed to the authorised contact.",
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Tap to update recruiter registration",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.blue.shade800),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    String? errorText,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
      errorText: errorText,
      errorMaxLines: 2,
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _redColor, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: Colors.black87),
    );
  }

  Widget _buildBottomSubmitBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: (isSubmittingJob || !_isPostJobFormValid())
                    ? null
                    : () async {
                        await _submitJob();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorHelperClass.getColorFromHex(
                    ColorResources.red_color,
                  ),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isSubmittingJob
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Submit",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label, {
    int maxLines = 1,
    TextEditingController? controller,
    ValueChanged<String>? onChanged,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    FocusNode? focusNode,
    TextInputAction textInputAction = TextInputAction.next,
    String? errorText,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: maxLines,
        onChanged: onChanged,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        decoration: _fieldDecoration(
          label: label,
          hint: hint,
          errorText: errorText,
        ),
      ),
    );
  }

  Widget _buildAreaFieldForSelectedCity() {
    return _buildTextField(
      "Area",
      controller: areaController,
      hint: "Enter area name",
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InputDecorator(
        decoration: _fieldDecoration(label: label),
        isEmpty: selectedValue.isEmpty,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            isExpanded: true,
            value: selectedValue.isEmpty ? null : selectedValue,
            items: items.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessDropdown({
    required String label,
    required String selectedValue,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InputDecorator(
        decoration: _fieldDecoration(label: label),
      isEmpty: selectedValue.isEmpty,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(10),
          isExpanded: true,
          value: selectedValue.isEmpty ? null : selectedValue,
          items: businessProfiles.map((business) {
            return DropdownMenuItem<String>(
              value: business.memberBusinessOccupationProfileId,
              child: Text(
                business.businessName ?? "",
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val == null) return;

            String? businessCityName;
            setState(() {
              selectedBusinessId = val;
              final business = businessProfiles.firstWhere(
                (b) => b.memberBusinessOccupationProfileId == val,
              );
              selectedBusinessName = business.businessName;
              companyController.text = business.businessName ?? "";
              if (business.addresses != null &&
                  business.addresses!.isNotEmpty) {
                businessCityName = business.addresses!.first.cityName;
              }
            });
            _selectStateAndCityByName(businessCityName);
          },
        ),
      ),
      ),
    );
  }

  Future<void> _selectStateAndCityByName(String? cityName) async {
    final name = cityName?.trim() ?? "";
    if (name.isEmpty) return;

    await regiController.getCity();
    final city = regiController.cityList.firstWhereOrNull(
      (item) => (item.cityName ?? "").trim().toLowerCase() == name.toLowerCase(),
    );
    final stateId = city?.stateId?.toString().trim() ?? "";
    final cityId = city?.id?.toString().trim() ?? "";
    if (stateId.isEmpty || cityId.isEmpty) return;

    regiController.setSelectedState(stateId);
    await regiController.getCityByState(stateId);
    regiController.setSelectedCity(cityId);
    areaController.clear();
    if (mounted) setState(() {});
  }

  Widget _buildStateDropdown({
    required String label,
    VoidCallback? onSelectionChanged,
  }) {
    return Obx(() {
      if (regiController.rxStatusStateLoading.value == Status.LOADING &&
          regiController.stateList.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(color: Colors.redAccent),
            ),
          ),
        );
      }

      if (regiController.rxStatusStateLoading.value == Status.ERROR &&
          regiController.stateList.isEmpty) {
        return const Text("Failed to load state");
      }

      if (regiController.stateList.isEmpty) {
        return const Text("No state available");
      }

      final selectedState = regiController.state_id.value;
      final hasSelectedState = regiController.stateList.any(
        (state) => state.id.toString() == selectedState,
      );

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: _fieldDecoration(label: label),
          isEmpty: !hasSelectedState,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
              isExpanded: true,
              value: hasSelectedState ? selectedState : null,
              items: regiController.stateList.map((StateData state) {
                return DropdownMenuItem<String>(
                  value: state.id.toString(),
                  child: Text(state.stateName ?? "Unknown"),
                );
              }).toList(),
              onChanged: (val) async {
                if (val == null) return;
                regiController.setSelectedState(val);
                regiController.setSelectedCity("");
                areaController.clear();
                onSelectionChanged?.call();
                await regiController.getCityByState(val);
                onSelectionChanged?.call();
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCityDropdown({
    required String label,
    VoidCallback? onSelectionChanged,
  }) {
    return Obx(() {
      final hasState = regiController.state_id.value.trim().isNotEmpty;
      final isLoadingCities = hasState &&
          regiController.rxStatusCityLoading.value == Status.LOADING;
      final cities = hasState && !isLoadingCities
          ? regiController.cityList.toList()
          : <CityData>[];
      final selectedCity = regiController.city_id.value;
      final hasSelectedCity =
          cities.any((city) => city.id.toString() == selectedCity);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InputDecorator(
              decoration: _fieldDecoration(label: label),
              isEmpty: !hasSelectedCity,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  isExpanded: true,
                  hint: Text(
                    hasState ? "Select city" : "Select state first",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                  value: hasSelectedCity ? selectedCity : null,
                  items: cities.map((CityData city) {
                    return DropdownMenuItem<String>(
                      value: city.id.toString(),
                      child: Text(city.cityName ?? "Unknown"),
                    );
                  }).toList(),
                  onChanged: cities.isEmpty
                      ? null
                      : (val) {
                          if (val != null) {
                            regiController.setSelectedCity(val);
                            areaController.clear();
                            onSelectionChanged?.call();
                          }
                        },
                ),
              ),
            ),
          ),
          if (isLoadingCities)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          if (hasState &&
              regiController.rxStatusCityLoading.value == Status.ERROR)
            const Padding(
              padding: EdgeInsets.only(bottom: 14, left: 4),
              child: Text(
                "Failed to load city",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      );
    });
  }

  Widget themedDatePickerField({
    required BuildContext context,
    required String label,
    required String hint,
    required TextEditingController controller,
    VoidCallback? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        readOnly: true,
        controller: controller,
        decoration: _fieldDecoration(label: label, hint: hint).copyWith(
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        onTap: () async {
          DateTime now = DateTime.now();
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: now,
            firstDate: now,
            lastDate: DateTime(now.year + 5),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: ColorHelperClass.getColorFromHex(
                      ColorResources.red_color,
                    ),
                  ),
                ),
                child: child!,
              );
            },
          );

          if (picked != null) {
            controller.text = "${picked.day.toString().padLeft(2, '0')}/"
                "${picked.month.toString().padLeft(2, '0')}/"
                "${picked.year}";
            if (onChanged != null) onChanged();
          }
        },
      ),
    );
  }

  Widget buildJobSummaryUploadField({
    required BuildContext context,
    required File? file,
    required String buttonText,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    String? errorText,
    bool markUploaded = false,
  }) {
    bool isUploaded = file != null || markUploaded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (file != null)
          Stack(
            children: [
              Container(
                height: 180,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(file, fit: BoxFit.cover),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: GestureDetector(
                  onTap: onRemove,
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onPick,
            icon: Icon(isUploaded ? Icons.check_circle : Icons.upload_file),
            label: Text(isUploaded ? "$buttonText Uploaded" : buttonText),
            style: ElevatedButton.styleFrom(
              backgroundColor: isUploaded
                  ? Colors.green
                  : ColorHelperClass.getColorFromHex(ColorResources.red_color),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        if (errorText != null && errorText.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Text(
            "Upload a clear image of the job description. JPG or PNG recommended.",
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
      ],
    );
  }

  void _showImagePicker(
    BuildContext context,
    Function(File) onFilePicked,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "Upload Job Description",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading:
                      const Icon(Icons.camera_alt, color: Colors.redAccent),
                  title: const Text("Take a Picture"),
                  onTap: () async {
                    Navigator.pop(context);
                    final picked = await _picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 70,
                    );
                    if (picked != null) {
                      onFilePicked(File(picked.path));
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image, color: Colors.redAccent),
                  title: const Text("Choose from Gallery"),
                  onTap: () async {
                    Navigator.pop(context);
                    final picked = await _picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 70,
                    );
                    if (picked != null) {
                      onFilePicked(File(picked.path));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: _brandColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Post New Job",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _buildForm(),
      bottomNavigationBar: _buildBottomSubmitBar(),
    );
  }

  @override
  void dispose() {
    vacancyFocusNode.dispose();
    titleController.dispose();
    companyController.dispose();
    locationController.dispose();
    areaController.dispose();
    salaryMinController.dispose();
    salaryMaxController.dispose();
    descriptionController.dispose();
    qualificationController.dispose();
    experienceMinController.dispose();
    experienceMaxController.dispose();
    skillsController.dispose();
    vacancyController.dispose();
    lastDateController.dispose();
    internshipPeriodController.dispose();
    super.dispose();
  }
}
