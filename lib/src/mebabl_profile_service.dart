import 'dart:async';

import 'package:dio/dio.dart';
import 'package:mebabl_core/mebabl_core.dart';
import 'package:mebabl_storage/mebabl_storage.dart';

import '../models/user_profile.dart';

/// Project Account profile APIs backed by `/api/sdk/profiles`.
///
/// Profile image binaries are uploaded through Project Media. This service
/// uploads them as `Unlisted`, waits for server-side processing to reach
/// `Ready`, then links the resulting MediaAsset ID to the current Account.
class MebablProfileService {
  static const String defaultBasePath = '/api/sdk/profiles';
  static const int maximumPublicProfilePageSize = 30;
  static const Duration defaultProcessingTimeout = Duration(minutes: 3);
  static const Duration defaultProcessingPollInterval = Duration(seconds: 2);

  static final RegExp _guidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _usernamePattern = RegExp(r'^[A-Za-z0-9._-]{3,100}$');

  final MebablCore core;
  final String basePath;
  final bool usePublicApplicationTokenForPublicReads;
  final MebablStorageService _mediaService;
  final bool _ownsMediaService;

  MebablProfileService({
    required this.core,
    this.basePath = defaultBasePath,
    this.usePublicApplicationTokenForPublicReads = false,
    MebablStorageService? mediaService,
  }) : _mediaService = mediaService ?? MebablStorageService(core: core),
       _ownsMediaService = mediaService == null {
    if (basePath.trim().isEmpty || !basePath.startsWith('/')) {
      throw ArgumentError.value(
        basePath,
        'basePath',
        'basePath must be a non-empty absolute API path.',
      );
    }
  }

  String get _path => basePath.endsWith('/')
      ? basePath.substring(0, basePath.length - 1)
      : basePath;

  MebablAuthMode get _publicReadAuthMode =>
      usePublicApplicationTokenForPublicReads
      ? MebablAuthMode.application
      : MebablAuthMode.user;

  /// Reads the signed-in Account's profile and its first 30 visible posts.
  Future<MebablUserProfile> getMyProfile({CancelToken? cancelToken}) async {
    final response = await core.http.get<Object?>(
      '$_path/me',
      authMode: MebablAuthMode.user,
      cancelToken: cancelToken,
    );
    return MebablUserProfile.fromJson(_requireMap(response.data, 'my profile'));
  }

  /// Reads a public-safe profile projection for another Project Account.
  Future<MebablUserProfile> getProfile({
    required String accountId,
    int page = 1,
    int pageSize = 12,
    CancelToken? cancelToken,
  }) async {
    final id = _requireGuid(accountId, 'accountId');
    if (page < 1 || pageSize < 1 || pageSize > maximumPublicProfilePageSize) {
      throw ArgumentError(
        'Page must be positive and pageSize must be between 1 and $maximumPublicProfilePageSize.',
      );
    }

    final response = await core.http.get<Object?>(
      '$_path/accounts/$id',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: _publicReadAuthMode,
      cancelToken: cancelToken,
    );
    return MebablUserProfile.fromJson(_requireMap(response.data, 'profile'));
  }

  /// Updates the current Account profile and its Application username alias.
  Future<MebablMyProfile> updateMyProfile({
    required String username,
    required String displayName,
    String? bio,
    String? headline,
    String? websiteUrl,
    String? location,
    CancelToken? cancelToken,
  }) async {
    final normalizedUsername = _validateUsername(username);
    final normalizedDisplayName = _normalizeRequired(
      displayName,
      'displayName',
      maximumLength: 200,
    );
    final normalizedBio = _normalizeOptional(
      bio,
      'bio',
      maximumLength: 500,
      allowNewLines: true,
    );
    final normalizedHeadline = _normalizeOptional(
      headline,
      'headline',
      maximumLength: 160,
    );
    final normalizedLocation = _normalizeOptional(
      location,
      'location',
      maximumLength: 120,
    );
    final normalizedWebsite = _normalizeWebsite(websiteUrl);

    final response = await core.http.put<Object?>(
      '$_path/me',
      data: {
        'username': normalizedUsername,
        'displayName': normalizedDisplayName,
        'bio': normalizedBio,
        'headline': normalizedHeadline,
        'websiteUrl': normalizedWebsite,
        'location': normalizedLocation,
      },
      authMode: MebablAuthMode.user,
      cancelToken: cancelToken,
    );
    return MebablMyProfile.fromJson(_requireMap(response.data, 'updated profile'));
  }

  /// Links an already-uploaded, Ready, Public/Unlisted image as the avatar.
  /// The backend verifies Project, Account ownership, media type and status.
  Future<MebablMyProfile> setAvatar({
    required String mediaAssetId,
    CancelToken? cancelToken,
  }) => _setProfileImage(
    kind: 'avatar',
    mediaAssetId: mediaAssetId,
    cancelToken: cancelToken,
  );

  /// Links an already-uploaded, Ready, Public/Unlisted image as the cover.
  Future<MebablMyProfile> setCover({
    required String mediaAssetId,
    CancelToken? cancelToken,
  }) => _setProfileImage(
    kind: 'cover',
    mediaAssetId: mediaAssetId,
    cancelToken: cancelToken,
  );

  Future<MebablMyProfile> removeAvatar({CancelToken? cancelToken}) =>
      _removeProfileImage(kind: 'avatar', cancelToken: cancelToken);

  Future<MebablMyProfile> removeCover({CancelToken? cancelToken}) =>
      _removeProfileImage(kind: 'cover', cancelToken: cancelToken);

  /// Uploads an image as Unlisted, waits until processing is Ready, then sets it.
  Future<MebablMyProfile> uploadAndSetAvatar({
    required String filePath,
    String? fileName,
    String? contentType,
    Duration processingTimeout = defaultProcessingTimeout,
    Duration pollInterval = defaultProcessingPollInterval,
    MebablStorageUploadProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final asset = await _uploadAndWaitForReady(
      () => _mediaService.uploadFile(
        filePath: filePath,
        fileName: fileName,
        contentType: contentType,
        visibility: MebablMediaVisibility.unlisted,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      ),
      processingTimeout: processingTimeout,
      pollInterval: pollInterval,
      cancelToken: cancelToken,
    );
    return setAvatar(mediaAssetId: asset.id, cancelToken: cancelToken);
  }

  /// Uploads image bytes as Unlisted, waits until Ready, then sets the avatar.
  Future<MebablMyProfile> uploadBytesAndSetAvatar({
    required List<int> bytes,
    required String fileName,
    String? contentType,
    Duration processingTimeout = defaultProcessingTimeout,
    Duration pollInterval = defaultProcessingPollInterval,
    MebablStorageUploadProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final asset = await _uploadAndWaitForReady(
      () => _mediaService.uploadBytes(
        bytes: bytes,
        fileName: fileName,
        contentType: contentType,
        visibility: MebablMediaVisibility.unlisted,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      ),
      processingTimeout: processingTimeout,
      pollInterval: pollInterval,
      cancelToken: cancelToken,
    );
    return setAvatar(mediaAssetId: asset.id, cancelToken: cancelToken);
  }

  /// Uploads an image as Unlisted, waits until processing is Ready, then sets it.
  Future<MebablMyProfile> uploadAndSetCover({
    required String filePath,
    String? fileName,
    String? contentType,
    Duration processingTimeout = defaultProcessingTimeout,
    Duration pollInterval = defaultProcessingPollInterval,
    MebablStorageUploadProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final asset = await _uploadAndWaitForReady(
      () => _mediaService.uploadFile(
        filePath: filePath,
        fileName: fileName,
        contentType: contentType,
        visibility: MebablMediaVisibility.unlisted,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      ),
      processingTimeout: processingTimeout,
      pollInterval: pollInterval,
      cancelToken: cancelToken,
    );
    return setCover(mediaAssetId: asset.id, cancelToken: cancelToken);
  }

  /// Uploads image bytes as Unlisted, waits until Ready, then sets the cover.
  Future<MebablMyProfile> uploadBytesAndSetCover({
    required List<int> bytes,
    required String fileName,
    String? contentType,
    Duration processingTimeout = defaultProcessingTimeout,
    Duration pollInterval = defaultProcessingPollInterval,
    MebablStorageUploadProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final asset = await _uploadAndWaitForReady(
      () => _mediaService.uploadBytes(
        bytes: bytes,
        fileName: fileName,
        contentType: contentType,
        visibility: MebablMediaVisibility.unlisted,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      ),
      processingTimeout: processingTimeout,
      pollInterval: pollInterval,
      cancelToken: cancelToken,
    );
    return setCover(mediaAssetId: asset.id, cancelToken: cancelToken);
  }

  Future<MebablMyProfile> _setProfileImage({
    required String kind,
    required String mediaAssetId,
    required CancelToken? cancelToken,
  }) async {
    final id = _requireGuid(mediaAssetId, 'mediaAssetId');
    final response = await core.http.put<Object?>(
      '$_path/me/$kind',
      data: {'mediaAssetId': id},
      authMode: MebablAuthMode.user,
      cancelToken: cancelToken,
    );
    return MebablMyProfile.fromJson(_requireMap(response.data, 'profile image update'));
  }

  Future<MebablMyProfile> _removeProfileImage({
    required String kind,
    required CancelToken? cancelToken,
  }) async {
    final response = await core.http.delete<Object?>(
      '$_path/me/$kind',
      authMode: MebablAuthMode.user,
      cancelToken: cancelToken,
    );
    return MebablMyProfile.fromJson(_requireMap(response.data, 'profile image removal'));
  }

  Future<MebablMediaAsset> _uploadAndWaitForReady(
    Future<MebablMediaAsset> Function() upload, {
    required Duration processingTimeout,
    required Duration pollInterval,
    required CancelToken? cancelToken,
  }) async {
    if (processingTimeout <= Duration.zero) {
      throw ArgumentError.value(processingTimeout, 'processingTimeout', 'Timeout must be positive.');
    }
    if (pollInterval <= Duration.zero) {
      throw ArgumentError.value(pollInterval, 'pollInterval', 'Poll interval must be positive.');
    }

    var asset = await upload();
    if (!asset.isImage) {
      throw StateError('Profile avatar and cover must be image MediaAssets.');
    }
    final stopwatch = Stopwatch()..start();
    while (!asset.isReady) {
      if (asset.status.isTerminal) {
        final details = asset.failureMessage ?? asset.failureCode ?? asset.status.name;
        throw StateError('Profile image processing did not complete: $details.');
      }
      if (stopwatch.elapsed >= processingTimeout) {
        throw TimeoutException(
          'The profile image is still being processed. MediaAsset ID: ${asset.id}',
          processingTimeout,
        );
      }
      final remaining = processingTimeout - stopwatch.elapsed;
      await Future<void>.delayed(
        remaining < pollInterval ? remaining : pollInterval,
      );
      if (stopwatch.elapsed >= processingTimeout) {
        throw TimeoutException(
          'The profile image is still being processed. MediaAsset ID: ${asset.id}',
          processingTimeout,
        );
      }
      asset = await _mediaService.getMedia(
        mediaId: asset.id,
        cancelToken: cancelToken,
      );
      if (!asset.isImage) {
        throw StateError('The uploaded MediaAsset is not an image.');
      }
    }

    if (asset.visibility == MebablMediaVisibility.private) {
      throw StateError(
        'Profile images must be Public or Unlisted. The uploaded asset is Private.',
      );
    }
    return asset;
  }

  String _validateUsername(String value) {
    final normalized = value.trim();
    if (!_usernamePattern.hasMatch(normalized) ||
        normalized.startsWith('.') ||
        normalized.endsWith('.') ||
        normalized.contains('..')) {
      throw ArgumentError.value(
        value,
        'username',
        'Username must contain 3 to 100 letters, numbers, dots, underscores or hyphens, and cannot start/end with a dot.',
      );
    }
    return normalized;
  }

  String _normalizeRequired(
    String value,
    String fieldName, {
    required int maximumLength,
  }) {
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.length > maximumLength || _hasControlCharacters(normalized)) {
      throw ArgumentError.value(
        value,
        fieldName,
        '$fieldName is required and cannot exceed $maximumLength characters.',
      );
    }
    return normalized;
  }

  String? _normalizeOptional(
    String? value,
    String fieldName, {
    required int maximumLength,
    bool allowNewLines = false,
  }) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    if (normalized.length > maximumLength ||
        _hasControlCharacters(normalized, allowNewLines: allowNewLines)) {
      throw ArgumentError.value(
        value,
        fieldName,
        '$fieldName cannot exceed $maximumLength characters or contain control characters.',
      );
    }
    return normalized;
  }

  String? _normalizeWebsite(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    final uri = Uri.tryParse(normalized);
    if (normalized.length > 500 ||
        uri == null ||
        !uri.isAbsolute ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw ArgumentError.value(
        value,
        'websiteUrl',
        'Website must be an absolute HTTP or HTTPS URL without user information.',
      );
    }
    return uri.toString();
  }

  bool _hasControlCharacters(String value, {bool allowNewLines = false}) =>
      value.runes.any((rune) {
        if (rune == 127) return true;
        if (rune >= 32) return false;
        if (allowNewLines && (rune == 9 || rune == 10 || rune == 13)) return false;
        return true;
      });

  String _requireGuid(String value, String fieldName) {
    final normalized = value.trim();
    if (!_guidPattern.hasMatch(normalized) ||
        normalized.toLowerCase() == '00000000-0000-0000-0000-000000000000') {
      throw ArgumentError.value(value, fieldName, 'A valid GUID is required.');
    }
    return normalized;
  }

  Map<String, dynamic> _requireMap(Object? value, String description) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw FormatException('The $description endpoint returned an invalid response.');
  }

  /// Releases only a Storage service created and owned by this profile service.
  void dispose() {
    if (_ownsMediaService) _mediaService.dispose();
  }
}
