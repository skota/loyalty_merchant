String normalizeScanValue(String value) {
  return value.trim();
}

bool looksLikeQrPayload(String value) {
  return normalizeScanValue(value).isNotEmpty;
}

String? extractQrCodeData(String? rawValue) {
  if (rawValue == null) {
    return null;
  }

  final normalizedValue = normalizeScanValue(rawValue);
  if (normalizedValue.isEmpty) {
    return null;
  }

  final uri = Uri.tryParse(normalizedValue);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    final lastSegment = normalizeScanValue(uri.pathSegments.last);
    if (lastSegment.isNotEmpty) {
      return lastSegment;
    }
  }

  return normalizedValue;
}
