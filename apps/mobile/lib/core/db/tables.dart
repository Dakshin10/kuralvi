import 'package:drift/drift.dart';

@DataClassName('GroupData')
class Groups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get village => text()();
  TextColumn get district => text()();
  TextColumn get state => text()();
  TextColumn get language => text().withDefault(const Constant('ta'))();
  TextColumn get timezone =>
      text().withDefault(const Constant('Asia/Kolkata'))();
  TextColumn get settingsJson => text()();
  TextColumn get upiVpaMasked => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MemberData')
class Members extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get displayName => text()();
  TextColumn get displayNameTa => text()();
  TextColumn get phoneE164 => text()();
  TextColumn get role => text()();
  TextColumn get skillsJson => text()();
  IntColumn get dailyRateUnits => integer()();
  TextColumn get pinHash => text()();
  IntColumn get failedPinAttempts => integer().withDefault(const Constant(0))();
  IntColumn get lockedUntilMs => integer().nullable()();
  TextColumn get voiceNameAudioRef => text().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {groupId, phoneE164},
      ];
}

@DataClassName('AvailabilityData')
class Availabilities extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get memberId => text()();
  TextColumn get dateFrom => text()();
  TextColumn get dateTo => text()();
  TextColumn get reasonCode => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ConsentData')
class Consents extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get memberId => text()();
  TextColumn get purpose => text()();
  BoolColumn get granted => boolean()();
  TextColumn get method => text()();
  TextColumn get witnessProfileId => text().nullable()();
  TextColumn get transcriptHash => text()();
  IntColumn get grantedAt => integer()();
  IntColumn get revokedAt => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('OrderData')
class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get productName => text()();
  TextColumn get productNameTa => text()();
  IntColumn get quantity => integer()();
  IntColumn get orderValuePaise => integer()();
  IntColumn get ratePaisePerUnit => integer().nullable()();
  TextColumn get buyerName => text().nullable()();
  TextColumn get buyerPhone => text().nullable()();
  TextColumn get deadline => text()();
  TextColumn get status => text()();
  TextColumn get intakeChannel => text()();
  TextColumn get intakeTranscript => text().nullable()();
  IntColumn get intakeConfidenceBps => integer().nullable()();
  TextColumn get costingSnapshotJson => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('BomLineData')
class BomLines extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  TextColumn get item => text()();
  IntColumn get qtyPerUnitMilli => integer()();
  IntColumn get unitPricePaise => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PayoutRuleData')
class PayoutRules extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text().unique()();
  TextColumn get ruleJson => text()();
  IntColumn get ruleVersion => integer()();
  IntColumn get agreedAt => integer()();
  TextColumn get agreedByProfileId => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AllocationLineData')
class AllocationLines extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  TextColumn get memberId => text()();
  IntColumn get units => integer()();
  TextColumn get reasonTa => text()();
  TextColumn get reasonEn => text()();
  IntColumn get allocationVersion => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {orderId, memberId, allocationVersion},
      ];
}

/// Append-only progress entries: no update/delete exposed anywhere.
@DataClassName('ProgressEntryData')
class ProgressEntries extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  TextColumn get memberId => text()();
  TextColumn get workDate => text()();
  IntColumn get units => integer()();
  IntColumn get acceptedUnits => integer().nullable()();
  TextColumn get channel => text()();
  TextColumn get transcript => text().nullable()();
  IntColumn get sttConfidenceBps => integer().nullable()();
  TextColumn get reportedByProfileId => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DelayAlertData')
class DelayAlerts extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  TextColumn get memberId => text().nullable()();
  TextColumn get forecastFinish => text()();
  IntColumn get daysLate => integer()();
  TextColumn get severity => text()();
  TextColumn get status => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ProposalData')
class Proposals extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  TextColumn get kind => text()();
  TextColumn get payloadJson => text()();
  TextColumn get reasonsJson => text()();
  TextColumn get status => text()();
  TextColumn get createdBy => text()();
  TextColumn get decidedByProfileId => text().nullable()();
  IntColumn get decidedAt => integer().nullable()();
  IntColumn get expiresAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LedgerData')
class Ledgers extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text().unique()();
  IntColumn get ruleVersion => integer()();
  IntColumn get poolPaise => integer()();
  IntColumn get totalGrossPaise => integer()();
  IntColumn get totalNetPaise => integer()();
  IntColumn get residualToFundPaise => integer()();
  TextColumn get inputHash => text()();
  TextColumn get deviceResultHash => text()();
  TextColumn get serverResultHash => text().nullable()();
  BoolColumn get verified => boolean().withDefault(const Constant(false))();
  TextColumn get status => text()();
  IntColumn get publishedAt => integer().nullable()();
  IntColumn get disputeWindowEndsAt => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only ledger lines: no update/delete exposed anywhere.
@DataClassName('LedgerLineData')
class LedgerLines extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get ledgerId => text()();
  TextColumn get memberId => text().nullable()();
  TextColumn get kind => text()();
  IntColumn get units => integer().nullable()();
  IntColumn get ratePaise => integer().nullable()();
  IntColumn get amountPaise => integer()();
  TextColumn get explanationTa => text()();
  TextColumn get explanationEn => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {ledgerId, memberId, kind},
      ];
}

@DataClassName('DisputeData')
class Disputes extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get ledgerLineId => text()();
  TextColumn get raisedByMemberId => text()();
  TextColumn get reasonCode => text()();
  TextColumn get voiceTranscript => text().nullable()();
  IntColumn get claimedUnits => integer().nullable()();
  TextColumn get status => text()();
  TextColumn get resolutionNote => text().nullable()();
  TextColumn get resolvedBy => text().nullable()();
  IntColumn get resolvedAt => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ApprovalData')
class Approvals extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get ledgerId => text()();
  TextColumn get profileId => text()();
  TextColumn get roleAtApproval => text()();
  TextColumn get decision => text()();
  BoolColumn get pinVerified => boolean()();
  IntColumn get decidedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {ledgerId, profileId, roleAtApproval},
      ];
}

@DataClassName('PayoutBatchData')
class PayoutBatches extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get ledgerId => text().unique()();
  TextColumn get status => text()();
  TextColumn get provider => text()();
  TextColumn get idempotencyKey => text().unique()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PayoutTxnData')
class PayoutTxns extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get batchId => text()();
  TextColumn get memberId => text()();
  IntColumn get amountPaise => integer()();
  TextColumn get status => text()();
  TextColumn get providerRef => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get receiptSpokenAt => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AnnouncementData')
class Announcements extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get authorProfileId => text()();
  TextColumn get textTa => text()();
  TextColumn get textEn => text()();
  TextColumn get audioRef => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AnnouncementReceiptData')
class AnnouncementReceipts extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get announcementId => text()();
  TextColumn get memberId => text()();
  IntColumn get deliveredAt => integer().nullable()();
  IntColumn get heardAt => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only hash-chained audit log: no update/delete exposed anywhere.
@DataClassName('AuditLogData')
class AuditLogs extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  IntColumn get at => integer()();
  TextColumn get actorProfileId => text().nullable()();
  TextColumn get actorKind => text()();
  TextColumn get action => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get beforeJson => text().nullable()();
  TextColumn get afterJson => text().nullable()();
  TextColumn get proposalId => text().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get prevHash => text()();
  TextColumn get rowHash => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CaseMemoryData')
class CaseMemories extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get orderId => text()();
  IntColumn get turnNo => integer()();
  TextColumn get role => text()();
  TextColumn get contentJson => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// Device-only tables (`docs/04` §2)

@DataClassName('OpLogData')
class OpLogs extends Table {
  TextColumn get opId => text()();
  TextColumn get deviceId => text()();
  TextColumn get profileId => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  IntColumn get baseVersion => integer()();
  TextColumn get opType => text()();
  TextColumn get payloadJson => text()();
  IntColumn get createdAt => integer()();
  TextColumn get state => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get serverSeq => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {opId};
}

@DataClassName('SyncCursorData')
class SyncCursors extends Table {
  IntColumn get id => integer()();
  IntColumn get lastPullSeq => integer().withDefault(const Constant(0))();
  IntColumn get lastPushAt => integer().nullable()();
  IntColumn get lastPullAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ModelRegistryData')
class ModelRegistries extends Table {
  TextColumn get name => text()();
  TextColumn get kind => text()();
  TextColumn get version => text()();
  TextColumn get sha256 => text()();
  TextColumn get path => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get status => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

@DataClassName('LocalMetricData')
class LocalMetrics extends Table {
  TextColumn get id => text()();
  IntColumn get ts => integer()();
  TextColumn get name => text()();
  IntColumn get valueMilli => integer()();
  TextColumn get tagsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
