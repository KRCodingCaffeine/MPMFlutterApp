import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mpm/data/network/network_api_Service.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/urls.dart';

class MatrimonialRepository {
  final api = NetWorkApiService();

  Future<String> _memberId() async {
    final session = await SessionManager.getSession();
    return session?.memberId?.toString() ?? '';
  }

  Map<String, dynamic> _asMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    throw Exception('Unexpected response');
  }

  Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body) async {
    final memberId = await _memberId();
    body['member_id'] = memberId;
    final mapped = body.map((key, value) {
      if (value is List) {
        return MapEntry(key, value.map((item) => item.toString()).toList().join(','));
      }
      return MapEntry(key, value?.toString() ?? '');
    });
    return _asMap(await api.postApi(mapped, url, '', '2'));
  }

  Future<Map<String, dynamic>> postJson(String url, Map<String, dynamic> body) async {
    final memberId = await _memberId();
    body['member_id'] = memberId;
    return _asMap(await api.postApi(body, url, '', '1'));
  }

  Future<Map<String, dynamic>> get(String url, [Map<String, String>? query]) async {
    final memberId = await _memberId();
    final params = {'member_id': memberId, ...?query};
    final full = Uri.parse(url).replace(queryParameters: params).toString();
    final response = await api.getApi(full, '');
    if (response is Map<String, dynamic>) {
      return response;
    }
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    throw Exception('Unexpected response');
  }

  Future<Map<String, dynamic>> eligibility() => get(Urls.matrimonial_eligibility_url);
  Future<Map<String, dynamic>> summary() => get(Urls.matrimonial_summary_url);
  Future<Map<String, dynamic>> lookups() => get(Urls.matrimonial_lookups_url);

  Future<Map<String, dynamic>> createProfile({
    required String profileType,
    String? candidateMemberId,
  }) {
    return post(Urls.matrimonial_create_profile_url, {
      'profile_type': profileType,
      if (candidateMemberId != null) 'candidate_member_id': candidateMemberId,
    });
  }

  Future<Map<String, dynamic>> saveSection({
    required String profileId,
    required String section,
    required Map<String, dynamic> payload,
  }) {
    return postJson(Urls.matrimonial_save_section_url, {
      'matrimonial_profile_id': profileId,
      'section': section,
      ...payload,
    });
  }

  Future<Map<String, dynamic>> submit(String profileId) {
    return post(Urls.matrimonial_submit_url, {'matrimonial_profile_id': profileId});
  }

  Future<Map<String, dynamic>> search(Map<String, dynamic> filters) {
    return postJson(Urls.matrimonial_search_url, filters);
  }

  Future<Map<String, dynamic>> profileDetail(String profileId) {
    return get(Urls.matrimonial_profile_detail_url, {'matrimonial_profile_id': profileId});
  }

  Future<Map<String, dynamic>> shortlist(String toProfileId, {bool remove = false}) {
    return post(Urls.matrimonial_shortlist_url, {
      'to_profile_id': toProfileId,
      'remove': remove ? '1' : '0',
    });
  }

  Future<Map<String, dynamic>> sendInterest(String toProfileId) {
    return post(Urls.matrimonial_send_interest_url, {'to_profile_id': toProfileId});
  }

  Future<Map<String, dynamic>> lists(String kind) {
    return get(Urls.matrimonial_lists_url, {'kind': kind});
  }

  Future<Map<String, dynamic>> hidden(String toProfileId, {bool undo = false}) {
    return post(Urls.matrimonial_hidden_url, {
      'to_profile_id': toProfileId,
      'undo': undo ? '1' : '0',
    });
  }

  Future<Map<String, dynamic>> savePreferences(String profileId, Map<String, dynamic> payload) {
    return postJson(Urls.matrimonial_save_preferences_url, {
      'matrimonial_profile_id': profileId,
      ...payload,
    });
  }

  Future<Map<String, dynamic>> respondInterest(String interestId, String status) {
    return post(Urls.matrimonial_respond_interest_url, {
      'interest_id': interestId,
      'status': status,
    });
  }

  Future<Map<String, dynamic>> extractBiodata(String profileId, String mediaId) {
    return post(Urls.matrimonial_extract_url, {
      'matrimonial_profile_id': profileId,
      'matrimonial_media_id': mediaId,
    });
  }

  Future<Map<String, dynamic>> applyExtraction(String importId, List<String> keys) {
    return postJson(Urls.matrimonial_apply_extraction_url, {
      'import_id': importId,
      'field_keys': keys,
    });
  }

  Future<Map<String, dynamic>> uploadMedia({
    required String profileId,
    required String kind,
    required File file,
  }) async {
    final memberId = await _memberId();
    final request = http.MultipartRequest('POST', Uri.parse(Urls.matrimonial_upload_media_url));
    request.headers['Accept'] = 'application/json';
    request.fields['member_id'] = memberId;
    request.fields['matrimonial_profile_id'] = profileId;
    request.fields['kind'] = kind;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _asMap(json.decode(response.body));
  }

  Future<Map<String, dynamic>> getPreferences(String profileId) {
    return get(Urls.matrimonial_get_preferences_url, {'matrimonial_profile_id': profileId});
  }

  Future<Map<String, dynamic>> privacy(String profileId, {bool? showPhoto, bool? showMobile}) {
    return post(Urls.matrimonial_privacy_url, {
      'matrimonial_profile_id': profileId,
      if (showPhoto != null) 'show_photo': showPhoto ? '1' : '0',
      if (showMobile != null) 'show_mobile': showMobile ? '1' : '0',
    });
  }
}
