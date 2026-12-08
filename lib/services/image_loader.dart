import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../core/constants.dart';
import '../core/errors.dart';
import '../core/strings.dart';

/// Downloads images used in notifications.
abstract interface class ImageLoader {
  /// Downloads the image at [url].
  ///
  /// Returns the image bytes. Throws a [NotificationException] when the URL
  /// is not https, the download fails or times out, or the image is too
  /// large.
  Future<Uint8List> load(String url);
}

/// An [ImageLoader] based on `dart:io` [HttpClient].
///
/// Enforces https, a [timeout] and a [maxBytes] limit.
class HttpImageLoader implements ImageLoader {
  /// Creates a loader with an optional [timeout] and [maxBytes] limit.
  HttpImageLoader({
    this.timeout = AppConstants.imageDownloadTimeout,
    this.maxBytes = AppConstants.imageMaxBytes,
  });

  /// Maximum time allowed for the whole download.
  final Duration timeout;

  /// Maximum image size, in bytes.
  final int maxBytes;

  @override
  Future<Uint8List> load(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const NotificationException(Strings.errorImageNotHttps);
    }
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      return await _download(client, uri).timeout(timeout);
    } on TimeoutException {
      throw const NotificationException(Strings.errorImageTimeout);
    } on NotificationException {
      rethrow;
    } on Object catch (error) {
      throw NotificationException(error.toString(), cause: error);
    } finally {
      client.close(force: true);
    }
  }

  Future<Uint8List> _download(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw NotificationException(
        Strings.errorImageStatus(response.statusCode),
      );
    }
    if (response.contentLength > maxBytes) {
      throw const NotificationException(Strings.errorImageTooLarge);
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
      if (builder.length > maxBytes) {
        throw const NotificationException(Strings.errorImageTooLarge);
      }
    }
    return builder.takeBytes();
  }
}
