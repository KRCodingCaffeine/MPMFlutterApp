import 'dart:convert';
import 'dart:io';

import 'package:mpm/data/network/network_api_Service.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/urls.dart';

class MatrimonialRepository {
  final api = NetWorkApiService();

  Future<String> _memberId() async {
    final session = await SessionManager.getSession();
    return session?.memberId?.toString() ?? '';
  }

  Map<String, dynamic> _asMap(dynamic response, {String fallback = 'Unexpected response'}) {
    if (response is Map<String, dynamic>) {
      return response;
    }
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    if (response is String) {
      final trimmed = response.trim();
      if (trimmed.startsWith('{')) {
        try {
          return _asMap(json.decode(trimmed), fallback: fallback);
        } catch (_) {}
      }
      return {'status': false, 'message': trimmed.isEmpty ? fallback : trimmed};
    }
    return {'status': false, 'message': fallback};
  }

  Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body) {
    return postJson(url, body);
  }

  Future<Map<String, dynamic>> postJson(String url, Map<String, dynamic> body, {String? asMemberId}) async {
    final memberId = (asMemberId != null && asMemberId.isNotEmpty) ? asMemberId : await _memberId();
    body['member_id'] = memberId;
    return _asMap(await api.postApi(body, url, '', '1'));
  }

  Future<Map<String, dynamic>> get(String url, [Map<String, String>? query, String? asMemberId]) async {
    final memberId = (asMemberId != null && asMemberId.isNotEmpty) ? asMemberId : await _memberId();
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

  Future<Map<String, dynamic>> eligibility({String? asMemberId}) =>
      get(Urls.matrimonial_eligibility_url, null, asMemberId);
  Future<Map<String, dynamic>> summary() => get(Urls.matrimonial_summary_url);
  Future<Map<String, dynamic>> lookups() => get(Urls.matrimonial_lookups_url);
  Future<Map<String, dynamic>> getProfile(String profileId) {
    return get(Urls.matrimonial_get_profile_url, {'matrimonial_profile_id': profileId});
  }

  Future<Map<String, dynamic>> getProfileForCandidate(String candidateMemberId) {
    return get(Urls.matrimonial_get_profile_url, {'candidate_member_id': candidateMemberId});
  }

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

  Future<Map<String, dynamic>> search(Map<String, dynamic> filters, {String? asMemberId}) {
    return postJson(Urls.matrimonial_search_url, filters, asMemberId: asMemberId);
  }

  Future<Map<String, dynamic>> profileDetail(String profileId, {String? asMemberId}) {
    return get(Urls.matrimonial_profile_detail_url, {'matrimonial_profile_id': profileId}, asMemberId);
  }

  Future<Map<String, dynamic>> shortlist(String toProfileId, {bool remove = false, String? asMemberId}) {
    return postJson(Urls.matrimonial_shortlist_url, {
      'to_profile_id': toProfileId,
      'remove': remove ? '1' : '0',
    }, asMemberId: asMemberId);
  }

  Future<Map<String, dynamic>> sendInterest(String toProfileId, {String? asMemberId}) {
    return postJson(Urls.matrimonial_send_interest_url, {'to_profile_id': toProfileId}, asMemberId: asMemberId);
  }

  Future<Map<String, dynamic>> lists(String kind, {String? asMemberId}) {
    return get(Urls.matrimonial_lists_url, {'kind': kind}, asMemberId);
  }

  Future<Map<String, dynamic>> hidden(String toProfileId, {bool undo = false, String? asMemberId}) {
    return postJson(Urls.matrimonial_hidden_url, {
      'to_profile_id': toProfileId,
      'undo': undo ? '1' : '0',
    }, asMemberId: asMemberId);
  }

  Future<Map<String, dynamic>> savePreferences(String profileId, Map<String, dynamic> payload, {String? asMemberId}) {
    return postJson(Urls.matrimonial_save_preferences_url, {
      'matrimonial_profile_id': profileId,
      ...payload,
    }, asMemberId: asMemberId);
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
    final originalName = file.path.split(RegExp(r'[\\/]')).last;
    var filename = originalName;
    if (!filename.contains('.')) {
      filename = kind == 'photo' ? '$filename.jpg' : '$filename.pdf';
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      return {'status': false, 'message': 'File must be 5MB or smaller'};
    }
    try {
      // Staging getJSON() crashes on multipart (HTTP 500 empty body).
      // JSON + base64 uses the same path as the other matrimonial APIs.
      return await postJson(Urls.matrimonial_upload_media_url, {
        'matrimonial_profile_id': profileId,
        'kind': kind,
        'filename': filename,
        'mime_type': _mimeFor(filename, kind),
        'file_base64': base64Encode(bytes),
      });
    } catch (e) {
      return {'status': false, 'message': e.toString().replaceFirst('Exception: ', '')};
    }
  }

  String _mimeFor(String filename, String kind) {
    final ext = filename.contains('.') ? filename.split('.').last.toLowerCase() : '';
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'pdf':
        return 'application/pdf';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return kind == 'photo' ? 'image/jpeg' : 'application/pdf';
    }
  }

  Future<Map<String, dynamic>> getPreferences(String profileId, {String? asMemberId}) {
    return get(Urls.matrimonial_get_preferences_url, {'matrimonial_profile_id': profileId}, asMemberId);
  }

  Future<Map<String, dynamic>> privacy(String profileId, {bool? showPhoto, bool? showMobile}) {
    return post(Urls.matrimonial_privacy_url, {
      'matrimonial_profile_id': profileId,
      if (showPhoto != null) 'show_photo': showPhoto ? '1' : '0',
      if (showMobile != null) 'show_mobile': showMobile ? '1' : '0',
    });
  }
}
