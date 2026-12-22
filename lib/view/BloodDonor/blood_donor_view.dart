import 'package:flutter/material.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view/BloodDonor/add_donnar.dart';
import 'package:url_launcher/url_launcher.dart';

class BloodDonor {
  const BloodDonor({
    required this.name,
    required this.mobile,
    required this.bloodGroup,
    required this.zone,
  });

  final String name;
  final String mobile;
  final String bloodGroup;
  final String zone;
}

class BloodDonorView extends StatefulWidget {
  const BloodDonorView({super.key});

  @override
  State<BloodDonorView> createState() => _BloodDonorViewState();
}

class _BloodDonorViewState extends State<BloodDonorView> {
  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  static const List<String> zones = [
    'Andheri',
    'Bandra',
    'Borivali',
    'Chembur',
    'Dadar',
    'Ghatkopar',
    'Goregaon',
    'Kandivali',
    'Malad',
    'Mulund',
    'Thane',
    'Vile Parle',
  ];

  final List<BloodDonor> _donors = [
    const BloodDonor(name: 'Rahul Maheshwari', mobile: '9820011122', bloodGroup: 'O+', zone: 'Andheri'),
    const BloodDonor(name: 'Priya Somani', mobile: '9876543210', bloodGroup: 'B+', zone: 'Ghatkopar'),
    const BloodDonor(name: 'Amit Rathi', mobile: '9811122233', bloodGroup: 'A+', zone: 'Borivali'),
    const BloodDonor(name: 'Neha Kabra', mobile: '9765432109', bloodGroup: 'AB+', zone: 'Dadar'),
    const BloodDonor(name: 'Vikas Lohia', mobile: '9898989898', bloodGroup: 'O-', zone: 'Malad'),
    const BloodDonor(name: 'Sneha Bang', mobile: '9700012345', bloodGroup: 'A-', zone: 'Mulund'),
    const BloodDonor(name: 'Karan Jaju', mobile: '9922334455', bloodGroup: 'B-', zone: 'Thane'),
    const BloodDonor(name: 'Anjali Daga', mobile: '9810098765', bloodGroup: 'AB-', zone: 'Chembur'),
    const BloodDonor(name: 'Rohit Mohta', mobile: '9887766554', bloodGroup: 'O+', zone: 'Kandivali'),
    const BloodDonor(name: 'Pooja Heda', mobile: '9755566677', bloodGroup: 'B+', zone: 'Vile Parle'),
    const BloodDonor(name: 'Suresh Ladha', mobile: '9833344455', bloodGroup: 'A+', zone: 'Goregaon'),
    const BloodDonor(name: 'Meera Soni', mobile: '9900011223', bloodGroup: 'O+', zone: 'Bandra'),
  ];

  _DonorScreen _screen = _DonorScreen.options;
  _NeedRequest? _needRequest;

  Future<void> _openList() async {
    final request = await showModalBottomSheet<_NeedRequest>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _NeedBloodSheet(bloodGroups: bloodGroups),
    );
    if (!mounted || request == null) return;
    setState(() {
      _needRequest = request;
      _screen = _DonorScreen.list;
    });
  }

  Future<void> _openAdd() async {
    final result = await Navigator.push<AddDonnarResult>(
      context,
      MaterialPageRoute(builder: (_) => const AddDonnarView()),
    );
    if (!mounted || result == null) return;
    setState(() {
      _donors.insert(
        0,
        BloodDonor(
          name: result.name,
          mobile: result.mobile,
          bloodGroup: result.bloodGroup,
          zone: result.zone,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Added as a blood donor'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _backToOptions() => setState(() {
        _screen = _DonorScreen.options;
        _needRequest = null;
      });

  @override
  Widget build(BuildContext context) {
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);

    return PopScope(
      canPop: _screen == _DonorScreen.options,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToOptions();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: AppBar(
          backgroundColor: logoColor,
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(
            _screen == _DonorScreen.list ? 'Blood donors' : 'Blood Donor',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (_screen == _DonorScreen.options) {
                Navigator.pop(context);
              } else {
                _backToOptions();
              }
            },
          ),
        ),
        body: switch (_screen) {
          _DonorScreen.options => _DonorOptions(
              donorCount: _donors.length,
              onList: _openList,
              onAdd: () {
                _openAdd();
              },
            ),
          _DonorScreen.list => _DonorList(
              donors: _donors,
              zones: zones,
              bloodGroups: bloodGroups,
              needRequest: _needRequest,
              onAdd: () {
                _openAdd();
              },
            ),
        },
      ),
    );
  }
}

enum _DonorScreen { options, list }

class _NeedRequest {
  const _NeedRequest({
    required this.bloodGroup,
    required this.hospitalName,
    required this.hospitalLocation,
  });

  final String bloodGroup;
  final String hospitalName;
  final String hospitalLocation;
}

class _NeedBloodSheet extends StatefulWidget {
  const _NeedBloodSheet({required this.bloodGroups});

  final List<String> bloodGroups;

  @override
  State<_NeedBloodSheet> createState() => _NeedBloodSheetState();
}

class _NeedBloodSheetState extends State<_NeedBloodSheet> {
  final _hospitalNameController = TextEditingController();
  final _hospitalLocationController = TextEditingController();
  String? _bloodGroup;

  @override
  void dispose() {
    _hospitalNameController.dispose();
    _hospitalLocationController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloodGroup = _bloodGroup;
    final hospitalName = _hospitalNameController.text.trim();
    final hospitalLocation = _hospitalLocationController.text.trim();

    if (bloodGroup == null || hospitalName.isEmpty || hospitalLocation.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter blood group, hospital name and hospital location')),
      );
      return;
    }

    Navigator.pop(
      context,
      _NeedRequest(
        bloodGroup: bloodGroup,
        hospitalName: hospitalName,
        hospitalLocation: hospitalLocation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Blood needed',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _bloodGroup,
                    decoration: const InputDecoration(
                      labelText: 'Which blood group is needed? *',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.bloodGroups
                        .map((group) => DropdownMenuItem(value: group, child: Text(group)))
                        .toList(),
                    onChanged: (value) => setState(() => _bloodGroup = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hospitalNameController,
                    decoration: const InputDecoration(
                      labelText: 'Hospital name *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hospitalLocationController,
                    decoration: const InputDecoration(
                      labelText: 'Hospital location *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: logoColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Show donors'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonorOptions extends StatelessWidget {
  const _DonorOptions({
    required this.donorCount,
    required this.onList,
    required this.onAdd,
  });

  final int donorCount;
  final VoidCallback onList;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final accent = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.bloodtype, color: accent),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Reach a blood donor from any zone when blood is needed.',
                  style: TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _OptionCard(
          icon: Icons.list_alt,
          title: 'List of blood donors',
          subtitle: '$donorCount donors across all zones',
          onTap: onList,
        ),
        const SizedBox(height: 12),
        _OptionCard(
          icon: Icons.person_add_alt_1,
          title: 'Become a donor',
          subtitle: 'Share your name, mobile and blood group to help others',
          onTap: onAdd,
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = ColorHelperClass.getColorFromHex(ColorResources.logo_color);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade500),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonorList extends StatefulWidget {
  const _DonorList({
    required this.donors,
    required this.zones,
    required this.bloodGroups,
    required this.onAdd,
    this.needRequest,
  });

  final List<BloodDonor> donors;
  final List<String> zones;
  final List<String> bloodGroups;
  final VoidCallback onAdd;
  final _NeedRequest? needRequest;

  @override
  State<_DonorList> createState() => _DonorListState();
}

class _DonorListState extends State<_DonorList> {
  final TextEditingController _searchController = TextEditingController();
  String _zone = 'All zones';
  late String _bloodGroup = widget.needRequest?.bloodGroup ?? 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BloodDonor> get _visibleDonors {
    final query = _searchController.text.trim().toLowerCase();
    return widget.donors.where((donor) {
      final matchesZone = _zone == 'All zones' || donor.zone == _zone;
      final matchesGroup = _bloodGroup == 'All' || donor.bloodGroup == _bloodGroup;
      final matchesQuery = query.isEmpty ||
          donor.name.toLowerCase().contains(query) ||
          donor.mobile.contains(query) ||
          donor.zone.toLowerCase().contains(query);
      return matchesZone && matchesGroup && matchesQuery;
    }).toList();
  }

  Future<void> _openFilter() async {
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _DonorFilterSheet(
        bloodGroups: widget.bloodGroups,
        zones: widget.zones,
        selectedBloodGroup: _bloodGroup,
        selectedZone: _zone,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _bloodGroup = result.$1;
      _zone = result.$2;
    });
  }

  bool get _hasActiveFilter => _bloodGroup != 'All' || _zone != 'All zones';

  Future<void> _sendMessage(String mobile) async {
    final request = widget.needRequest;
    final body = request == null
        ? 'Hello, I am looking for a blood donor. Please let me know if you can help.'
        : 'Hello, I need ${request.bloodGroup} blood at ${request.hospitalName}, ${request.hospitalLocation}. Please let me know if you can help.';
    final uri = Uri(
      scheme: 'sms',
      path: mobile,
      queryParameters: {
        'body': body,
      },
    );
    if (!await launchUrl(uri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open messages')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ColorHelperClass.getColorFromHex(ColorResources.red_color);
    final donors = _visibleDonors;

    final request = widget.needRequest;

    return Column(
      children: [
        if (request != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Need ${request.bloodGroup} at ${request.hospitalName}, ${request.hospitalLocation}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search name, mobile or zone',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: IconButton(
                  tooltip: 'Filter',
                  onPressed: _openFilter,
                  icon: Badge(
                    isLabelVisible: _hasActiveFilter,
                    smallSize: 8,
                    child: Icon(
                      Icons.filter_list,
                      color: ColorHelperClass.getColorFromHex(ColorResources.logo_color),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: donors.isEmpty
              ? Center(
                  child: Text(
                    'No donors for this filter',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: donors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final donor = donors[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              donor.bloodGroup,
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  donor.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  donor.mobile,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  donor.zone,
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _sendMessage(donor.mobile),
                            icon: const Icon(Icons.message, size: 18),
                            label: const Text('Send message'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add as a donor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorHelperClass.getColorFromHex(ColorResources.logo_color),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DonorFilterSheet extends StatefulWidget {
  const _DonorFilterSheet({
    required this.bloodGroups,
    required this.zones,
    required this.selectedBloodGroup,
    required this.selectedZone,
  });

  final List<String> bloodGroups;
  final List<String> zones;
  final String selectedBloodGroup;
  final String selectedZone;

  @override
  State<_DonorFilterSheet> createState() => _DonorFilterSheetState();
}

class _DonorFilterSheetState extends State<_DonorFilterSheet> {
  late String _bloodGroup = widget.selectedBloodGroup;
  late String _zone = widget.selectedZone;

  @override
  Widget build(BuildContext context) {
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filter',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _bloodGroup,
                    decoration: const InputDecoration(
                      labelText: 'Blood group',
                      border: OutlineInputBorder(),
                    ),
                    items: ['All', ...widget.bloodGroups]
                        .map((group) => DropdownMenuItem(value: group, child: Text(group)))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _bloodGroup = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _zone,
                    decoration: const InputDecoration(
                      labelText: 'Zone',
                      border: OutlineInputBorder(),
                    ),
                    items: ['All zones', ...widget.zones]
                        .map((zone) => DropdownMenuItem(value: zone, child: Text(zone)))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _zone = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, (_bloodGroup, _zone)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: logoColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

