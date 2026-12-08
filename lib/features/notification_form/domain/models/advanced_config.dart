import 'package:flutter/foundation.dart';

import '../../../../core/constants.dart';
import 'notification_enums.dart';

const Object _unset = Object();

/// Settings of an [NotificationType.advanced] notification.
@immutable
class AdvancedConfig {
  /// Creates an advanced configuration.
  ///
  /// Only the fields relevant to the selected [subTypes] are used.
  const AdvancedConfig({
    required this.subTypes,
    this.imageUrl,
    this.expandedText,
    this.groupKey,
    this.groupCount = AppConstants.groupDefaultCount,
    this.customPayload,
  });

  /// The selected features.
  final Set<AdvancedSubType> subTypes;

  /// Image URL used by [AdvancedSubType.bigPicture].
  final String? imageUrl;

  /// Long text used by [AdvancedSubType.expandableText].
  final String? expandedText;

  /// Group key used by [AdvancedSubType.grouped].
  final String? groupKey;

  /// Number of notifications posted by [AdvancedSubType.grouped].
  final int groupCount;

  /// Extra JSON data used by [AdvancedSubType.customPayload].
  final Map<String, dynamic>? customPayload;

  /// Returns `true` when [subType] is selected.
  bool has(AdvancedSubType subType) => subTypes.contains(subType);

  /// Returns a copy with the given fields replaced.
  ///
  /// Nullable fields can be cleared by passing `null` explicitly.
  AdvancedConfig copyWith({
    Set<AdvancedSubType>? subTypes,
    Object? imageUrl = _unset,
    Object? expandedText = _unset,
    Object? groupKey = _unset,
    int? groupCount,
    Object? customPayload = _unset,
  }) {
    return AdvancedConfig(
      subTypes: subTypes ?? this.subTypes,
      imageUrl: identical(imageUrl, _unset)
          ? this.imageUrl
          : imageUrl as String?,
      expandedText: identical(expandedText, _unset)
          ? this.expandedText
          : expandedText as String?,
      groupKey: identical(groupKey, _unset)
          ? this.groupKey
          : groupKey as String?,
      groupCount: groupCount ?? this.groupCount,
      customPayload: identical(customPayload, _unset)
          ? this.customPayload
          : customPayload as Map<String, dynamic>?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AdvancedConfig &&
      setEquals(other.subTypes, subTypes) &&
      other.imageUrl == imageUrl &&
      other.expandedText == expandedText &&
      other.groupKey == groupKey &&
      other.groupCount == groupCount &&
      mapEquals(other.customPayload, customPayload);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(subTypes),
    imageUrl,
    expandedText,
    groupKey,
    groupCount,
    customPayload == null ? null : Object.hashAll(customPayload!.keys),
  );

  @override
  String toString() =>
      'AdvancedConfig(${subTypes.map((s) => s.id).join(', ')})';
}
