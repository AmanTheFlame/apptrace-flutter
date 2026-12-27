/// Owner-domain merge rules. Ports `DomainUtils.kt`.
abstract final class DomainUtils {
  /// Unions configured, legacy, and captured hosts, dropping blank values.
  /// Falls back to [fallbackDomain] when nothing is available.
  static Set<String> mergeEffectiveDomains({
    required Set<String> configuredDomains,
    required String legacyDomain,
    required Set<String> capturedHosts,
    required String fallbackDomain,
  }) {
    final merged = <String>{
      ..._normalize(configuredDomains),
      if (legacyDomain.trim().isNotEmpty) legacyDomain.trim(),
      ..._normalize(capturedHosts),
    };
    return merged.isEmpty ? {fallbackDomain} : merged;
  }

  static Set<String> _normalize(Set<String> values) => values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toSet();
}
