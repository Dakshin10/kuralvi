import type { Locale } from '../context/AppContext';

export interface Translations {
  brandTitle: string;
  brandSubtitle: string;
  empoweringTagline: string;
  nav: {
    dashboard: string;
    orders: string;
    members: string;
    finance: string;
    approvals: string;
    announcements: string;
    inventory: string;
    loans: string;
    meetings: string;
    learning: string;
    reports: string;
    audit: string;
    settings: string;
  };
  topbar: {
    assistedMode: string;
    simulatedUpiBanner: string;
    searchPlaceholder: string;
    lastSynced: string;
    online: string;
    offline: string;
    signOut: string;
    roleLabel: string;
  };
  w01: {
    title: string;
    subtitle: string;
    simulatedBanner: string;
    phoneLabel: string;
    otpLabel: string;
    requestOtp: string;
    signIn: string;
    signingIn: string;
  };
  w02: {
    title: string;
    refreshLabel: string;
    kpiActiveOrders: string;
    kpiProgress: string;
    kpiEarnings: string;
    kpiPending: string;
    productionTitle: string;
    agentInbox: string;
    noProposals: string;
    recentActivity: string;
    fullAudit: string;
    noAudit: string;
  };
  w03: {
    title: string;
    allStatuses: string;
    inProgress: string;
    paid: string;
    completed: string;
    draft: string;
    searchPlaceholder: string;
  };
  w05: {
    title: string;
    allMembers: string;
  };
  w06: {
    title: string;
    verify: string;
    verifying: string;
    verifiedBadge: string;
    unverifiedBadge: string;
    waterfallTitle: string;
  };
  w07: {
    title: string;
    releaseBtn: string;
    releasing: string;
    txnsTitle: string;
  };
  w08: {
    title: string;
    copyCsv: string;
    copied: string;
    downloadCsv: string;
  };
  w09: {
    title: string;
    disabledOffline: string;
    disabledConsent: string;
    askPlaceholder: string;
    sendToPhone: string;
    sentToPhone: string;
  };
  w10: {
    title: string;
  };
  w11: {
    title: string;
    connectivityTitle: string;
    onlineDesc: string;
    offlineDesc: string;
    apiBaseUrlLabel: string;
    disclosuresHeading: string;
  };
}

const en: Translations = {
  brandTitle: 'Kuralvi · குரல்வி',
  brandSubtitle: 'SHG Business Assistant',
  empoweringTagline: 'Empowering Women Collectives',
  nav: {
    dashboard: 'Dashboard',
    orders: 'Orders & Production',
    members: 'Members & Group',
    finance: 'Finance & Ledger',
    approvals: 'Approvals',
    announcements: 'Announcements',
    inventory: 'Inventory',
    loans: 'Loans & Support',
    meetings: 'Meetings & Decisions',
    learning: 'Learning',
    reports: 'Reports',
    audit: 'Activity (Audit)',
    settings: 'Settings',
  },
  topbar: {
    assistedMode: 'Assisted mode',
    simulatedUpiBanner: 'Simulated UPI — no real money moved',
    searchPlaceholder: 'Search orders, members…',
    lastSynced: 'Last synced',
    online: 'Online',
    offline: 'Offline',
    signOut: 'Sign out',
    roleLabel: 'Role',
  },
  w01: {
    title: 'Kuralvi Web · குரல்வி',
    subtitle: 'SHG Leader & JanAI Café Operator Console',
    simulatedBanner: 'Simulated OTP (Demo mode) — Demo code: 123456',
    phoneLabel: 'Phone number (E.164)',
    otpLabel: 'OTP Code (123456)',
    requestOtp: 'Get OTP',
    signIn: 'Sign In',
    signingIn: 'Signing in...',
  },
  w02: {
    title: 'W02 · SHG Overview',
    refreshLabel: 'Refresh (15s auto-poll)',
    kpiActiveOrders: 'Active Orders',
    kpiProgress: 'Group Progress',
    kpiEarnings: 'Total Earnings (Month)',
    kpiPending: 'Pending Payments',
    productionTitle: 'Production Progress & Forecast',
    agentInbox: 'Agent Inbox',
    noProposals: 'No pending agent proposals.',
    recentActivity: 'Recent Activity',
    fullAudit: 'Full Audit →',
    noAudit: 'No audit entries yet.',
  },
  w03: {
    title: 'W03 · Orders & Production',
    allStatuses: 'All statuses',
    inProgress: 'In Progress',
    paid: 'Paid',
    completed: 'Completed',
    draft: 'Draft',
    searchPlaceholder: 'Filter by product or buyer…',
  },
  w05: {
    title: 'W05 · Members & Group',
    allMembers: 'All members',
  },
  w06: {
    title: 'W06 · Finance & Ledger',
    verify: 'Verify',
    verifying: 'Verifying...',
    verifiedBadge: 'Verified ✓',
    unverifiedBadge: 'Unverified / Mismatch',
    waterfallTitle: 'Pool Waterfall Breakdown',
  },
  w07: {
    title: 'W07 · Quorum & Payout',
    releaseBtn: 'Release Payout (Simulated UPI)',
    releasing: 'Releasing...',
    txnsTitle: 'Payout Batch Transactions (Simulated UPI)',
  },
  w08: {
    title: 'W08 · Monthly Summary & Export',
    copyCsv: 'Copy CSV',
    copied: 'Copied!',
    downloadCsv: 'Download CSV',
  },
  w09: {
    title: 'W09 · AI Coordinator',
    disabledOffline: 'AI Coordinator disabled while offline.',
    disabledConsent: 'AI Coordinator disabled: Cloud AI consent required (Settings).',
    askPlaceholder: 'Ask in Tamil or English...',
    sendToPhone: "Send to leader's phone for approval",
    sentToPhone: "Sent to leader's phone",
  },
  w10: {
    title: 'W10 · Activity (Audit Log)',
  },
  w11: {
    title: 'W11 · Settings & Disclosures',
    connectivityTitle: 'Dashboard Connectivity',
    onlineDesc: 'Online — polling /v1/dashboard/summary every 15s',
    offlineDesc: 'Offline simulation — payout & AI chat disabled',
    apiBaseUrlLabel: 'Backend API Base URL',
    disclosuresHeading: 'Disclosures — Simulated Integrations & Cloud AI Data Use',
  },
};

const ta: Translations = {
  brandTitle: 'Kuralvi · குரல்வி',
  brandSubtitle: 'மகளிர் குழு வணிக உதவியாளர்',
  empoweringTagline: 'மகளிர் கூட்டமைப்பு வலுப்படுத்தல்',
  nav: {
    dashboard: 'முகப்பு',
    orders: 'ஆர்டர்கள் & உற்பத்தி',
    members: 'உறுப்பினர்கள்',
    finance: 'நிதி & கணக்கு',
    approvals: 'ஒப்புதல்கள்',
    announcements: 'அறிவிப்புகள்',
    inventory: 'சரக்கு',
    loans: 'கடன்கள்',
    meetings: 'கூட்டங்கள்',
    learning: 'கற்றல்',
    reports: 'அறிக்கைகள்',
    audit: 'தணிக்கை பதிவு',
    settings: 'அமைப்புகள்',
  },
  topbar: {
    assistedMode: 'உதவி முறை (Assisted)',
    simulatedUpiBanner: 'மாதிரி UPI — உண்மையான பணம் மாற்றப்படாது',
    searchPlaceholder: 'ஆர்டர்கள், உறுப்பினர்கள் தேடுக…',
    lastSynced: 'கடைசி ஒத்திசைவு',
    online: 'இணைப்பில்',
    offline: 'ஆஃப்லைன்',
    signOut: 'வெளியேறு',
    roleLabel: 'பங்கு',
  },
  w01: {
    title: 'குரல்வி வலை · Kuralvi Web',
    subtitle: 'SHG தலைவர் & JanAI கஃபே பணியாளர் தளம்',
    simulatedBanner: 'மாதிரி OTP (Demo mode) — மாதிரி குறியீடு: 123456',
    phoneLabel: 'தொலைபேசி எண் (E.164)',
    otpLabel: 'OTP குறியீடு (123456)',
    requestOtp: 'OTP பெறுக',
    signIn: 'உள்நுழைக',
    signingIn: 'உள்நுழைகிறது...',
  },
  w02: {
    title: 'W02 · குழு நிலை டாஷ்போர்டு',
    refreshLabel: 'புதுப்பி (15 வினாடி)',
    kpiActiveOrders: 'செயலில் உள்ள ஆர்டர்கள்',
    kpiProgress: 'குழு முன்னேற்றம்',
    kpiEarnings: 'மாத வருமானம்',
    kpiPending: 'நிலுவைத் தொகை',
    productionTitle: 'உறுப்பினர் உற்பத்தி & கணிப்பு',
    agentInbox: 'AI பரிந்துரைகள்',
    noProposals: 'நிலுவையில் உள்ள பரிந்துரைகள் இல்லை.',
    recentActivity: 'சமீபத்திய செயல்பாடுகள்',
    fullAudit: 'முழு தணிக்கை →',
    noAudit: 'தணிக்கை பதிவுகள் இல்லை.',
  },
  w03: {
    title: 'W03 · ஆர்டர்கள் & உற்பத்தி',
    allStatuses: 'அனைத்து நிலைகள்',
    inProgress: 'செயல்பாட்டில்',
    paid: 'செலுத்தப்பட்டது',
    completed: 'முடிந்தது',
    draft: 'வரைவு',
    searchPlaceholder: 'பொருள் அல்லது வாங்குபவர் தேடுக…',
  },
  w05: {
    title: 'W05 · உறுப்பினர்கள்',
    allMembers: 'அனைத்து உறுப்பினர்கள்',
  },
  w06: {
    title: 'W06 · நிதி & பட்டுவாடா கணக்கு',
    verify: 'சரிபார்',
    verifying: 'சரிபார்க்கிறது...',
    verifiedBadge: 'சரிபார்க்கப்பட்டது ✓',
    unverifiedBadge: 'சரிபார்க்கப்படவில்லை',
    waterfallTitle: 'பட்டுவாடா நிதி பிரிவு',
  },
  w07: {
    title: 'W07 · குழு ஒப்புதல் & பட்டுவாடா',
    releaseBtn: 'பட்டுவாடா வெளியிடு (Simulated UPI)',
    releasing: 'வெளியிடுகிறது...',
    txnsTitle: 'பட்டுவாடா பரிவர்த்தனைகள் (Simulated UPI)',
  },
  w08: {
    title: 'W08 · மாதாந்திர அறிக்கை & ஏற்றுமதி',
    copyCsv: 'CSV நகலெடு',
    copied: 'நகலெடுக்கப்பட்டது!',
    downloadCsv: 'CSV பதிவிறக்கு',
  },
  w09: {
    title: 'W09 · AI ஒருங்கிணைப்பாளர்',
    disabledOffline: 'ஆஃப்லைன் நிலையில் AI ஒருங்கிணைப்பாளர் முடக்கப்பட்டுள்ளது.',
    disabledConsent: 'மேகக்கணி AI அனுமதி தேவை (அமைப்புகள்).',
    askPlaceholder: 'தமிழ் / English கேள்வி...',
    sendToPhone: 'தலைவர் தொலைபேசிக்கு அனுப்புக',
    sentToPhone: 'தலைவர் தொலைபேசிக்கு அனுப்பப்பட்டது',
  },
  w10: {
    title: 'W10 · செயல்பாட்டுத் தணிக்கை',
  },
  w11: {
    title: 'W11 · அமைப்புகள் & வெளிப்படைத்தன்மை',
    connectivityTitle: 'டாஷ்போர்டு இணைப்பு',
    onlineDesc: 'இணைப்பில் — 15 வினாடிகளுக்கு ஒருமுறை புதுப்பிக்கப்படும்',
    offlineDesc: 'ஆஃப்லைன் மாதிரி — பட்டுவாடா & AI முடக்கப்பட்டுள்ளது',
    apiBaseUrlLabel: 'Backend API முகவரி',
    disclosuresHeading: 'வெளிப்படைத்தன்மை — மாதிரி சேவைகள் & AI தரவு பயன்பாடு',
  },
};

export function getTranslations(locale: Locale): Translations {
  return locale === 'ta' ? ta : en;
}
