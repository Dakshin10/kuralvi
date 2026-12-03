enum Role { leader, member, approver, operator }

enum OrderStatus {
  draft,
  confirmed,
  allocated,
  inProgress,
  completed,
  ledgerReady,
  approved,
  paid,
  cancelled,
}

enum SyncState { savedLocally, queued, synced, delivered }

enum DomainErrorCode {
  infeasible('INFEASIBLE'),
  validation('VALIDATION'),
  staleVersion('STALE_VERSION'),
  notAuthorised('NOT_AUTHORISED'),
  ledgerMismatch('LEDGER_MISMATCH'),
  quorumNotMet('QUORUM_NOT_MET');

  const DomainErrorCode(this.wireName);
  final String wireName;
}

final class DomainError {
  const DomainError({
    required this.code,
    required this.message,
    this.details = const {},
  });

  final DomainErrorCode code;
  final String message;
  final Map<String, Object> details;

  @override
  String toString() => 'DomainError(${code.wireName}: $message)';
}

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final DomainError error;
}

int floorToRupee(int paise) {
  final rem = paise % 100;
  if (rem == 0) return paise;
  if (paise >= 0) return paise - rem;
  return paise - (100 - rem);
}

int ceilToRupee(int paise) {
  if (paise >= 0) {
    return ((paise + 99) ~/ 100) * 100;
  }
  return floorToRupee(paise);
}

final class Paise implements Comparable<Paise> {
  const Paise(this.v);

  factory Paise.fromRupees(int rupees) => Paise(rupees * 100);

  final int v;

  Paise operator +(Paise other) => Paise(v + other.v);
  Paise operator -(Paise other) => Paise(v - other.v);
  Paise operator *(int factor) => Paise(v * factor);

  @override
  int compareTo(Paise other) => v.compareTo(other.v);

  @override
  // kuralvi_domain has zero package dependencies so @immutable is unavailable.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) || (other is Paise && v == other.v);

  @override
  // kuralvi_domain has zero package dependencies so @immutable is unavailable.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => v.hashCode;

  @override
  String toString() => 'Paise($v)';
}
