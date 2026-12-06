// Legal page content. Drafted from the PRD's privacy, safety and compliance
// requirements (NDPA 2023, MDCN telemedicine guidance). Have counsel review
// before launch and update `updated` with every change.

export interface LegalSection {
  heading: string;
  paragraphs?: string[];
  bullets?: string[];
}

export interface LegalDoc {
  title: string;
  updated: string;
  intro: string;
  sections: LegalSection[];
}

const UPDATED = "6 December 2026";

export const privacyPolicy: LegalDoc = {
  title: "Privacy Policy",
  updated: UPDATED,
  intro:
    "Your health information is personal. This policy explains what CareNear collects, why, who can see it and the choices you have. We process personal data under the Nigeria Data Protection Act 2023 (NDPA).",
  sections: [
    {
      heading: "Who we are",
      paragraphs: [
        "CareNear operates the CareNear website, the CareNear mobile apps for patients, doctors and healthcare facilities, and related services. For the purposes of the NDPA, CareNear is the data controller for the personal data described here. You can reach our Data Protection Officer at privacy@carenear.ng.",
      ],
    },
    {
      heading: "What we collect",
      bullets: [
        "Account details: name, phone number, email, date of birth, sex and, for dependants you add, their name, age and relationship to you.",
        "Health information you choose to share: symptoms, photos, allergies, conditions, medications, vitals, lab results and documents.",
        "Consultation records: messages, consultation notes, prescriptions, referrals and ratings. Calls are not recorded.",
        "Location: your device location while you use Nearby or Emergency, or an address you type instead. Live-location sharing only happens when you start it.",
        "Payments: transaction references and amounts. Card details are handled by our payment providers (Paystack or Flutterwave) and never stored by CareNear.",
        "Doctors and facility representatives: licence numbers, certificates, ID and payout details needed for verification and settlement.",
        "Technical data: device type, app version, crash reports and, with your consent, website analytics cookies.",
      ],
    },
    {
      heading: "Why we use it",
      bullets: [
        "To connect you with a doctor and show care near you (performance of our contract with you).",
        "To let doctors treat you safely, including allergy and interaction checks (vital interest and your explicit consent for health data).",
        "To verify doctors and facilities before they appear on CareNear (legal obligation and legitimate interest in patient safety).",
        "To process payments, refunds and doctor payouts (contract and legal obligation).",
        "To improve CareNear using anonymised, aggregated statistics. Clinical content is never sent to analytics tools.",
        "To send appointment, prescription and safety notifications. Marketing messages only with your consent.",
      ],
    },
    {
      heading: "Who can see your health information",
      paragraphs: [
        "Only the doctor treating you, and other clinicians you consult on CareNear, can see your clinical record. A pharmacist sees a prescription only when you show its QR code. CareNear staff cannot browse clinical records; exceptional access (for example a safety investigation) requires a recorded reason and is audit-logged.",
        "We never sell your personal data. We share it only with service providers that help us run CareNear (cloud hosting, payments, SMS and messaging, video calling), under contracts that require them to protect it, or when the law requires us to.",
      ],
    },
    {
      heading: "How we protect it",
      bullets: [
        "Encryption in transit (TLS 1.2+) and at rest, with extra field-level encryption for clinical data.",
        "Role-based access, multi-factor authentication for staff and a full audit log of administrative actions.",
        "Short-lived credentials for consultation rooms and regular independent security testing.",
      ],
    },
    {
      heading: "How long we keep it",
      paragraphs: [
        "We keep medical records for as long as Nigerian medical record-keeping rules require, and other personal data only as long as needed for the purposes above or to meet legal, tax and accounting obligations. When it is no longer needed it is deleted or anonymised.",
      ],
    },
    {
      heading: "Your rights",
      bullets: [
        "Access and receive a copy of your data, including in a portable format (Profile → Privacy & data → Export my data).",
        "Correct inaccurate information.",
        "Delete your account and data, except records we must keep by law.",
        "Withdraw consent at any time, including for cookies (use “Cookie settings” in the footer).",
        "Object to or restrict certain processing.",
        "Complain to the Nigeria Data Protection Commission (NDPC) if you are unhappy with how we handle your data.",
      ],
    },
    {
      heading: "Children and dependants",
      paragraphs: [
        "CareNear accounts are for adults aged 18 and over. Parents and guardians can add up to six dependants and manage their care. You confirm you have the authority to share a dependant's information.",
      ],
    },
    {
      heading: "International transfers",
      paragraphs: [
        "We store data in-country or in the region where possible. If data is transferred outside Nigeria, we do so only with the safeguards the NDPA requires.",
      ],
    },
    {
      heading: "Changes and contact",
      paragraphs: [
        "We will tell you in the app before material changes take effect. Questions or requests: privacy@carenear.ng.",
      ],
    },
  ],
};

export const termsOfService: LegalDoc = {
  title: "Terms of Service",
  updated: UPDATED,
  intro:
    "These terms govern your use of CareNear. By creating an account or using the website or apps you agree to them. Please read them together with our Privacy Policy and Telemedicine Consent.",
  sections: [
    {
      heading: "What CareNear is (and is not)",
      paragraphs: [
        "CareNear helps you find healthcare facilities near you and consult licensed doctors remotely. Doctors on CareNear are independent professionals responsible for their clinical decisions.",
        "CareNear is not an emergency service. If you have a medical emergency, call 112 or go to the nearest emergency facility. Use the Emergency button in the app to find one.",
      ],
    },
    {
      heading: "Your account",
      bullets: [
        "You must be 18 or older and give accurate information.",
        "Keep your phone and login secure; you are responsible for activity on your account.",
        "You may manage up to six dependants and must have authority to act for them.",
      ],
    },
    {
      heading: "Consultations and prescriptions",
      bullets: [
        "A doctor may decide that a remote consultation is not appropriate and direct you to in-person care.",
        "Prescriptions are issued only where a doctor judges them clinically appropriate. Controlled medicines are not prescribed through CareNear.",
        "Free follow-up chat is available for 72 hours after a paid consultation, unless stated otherwise.",
      ],
    },
    {
      heading: "Fees, refunds and credits",
      bullets: [
        "Fees are shown before you pay. Finding nearby care is free.",
        "If no doctor connects, or a call fails and cannot be continued in chat, you receive a credit or refund under our refund policy.",
        "Appointments cancelled more than 2 hours before the start time are refunded in full.",
      ],
    },
    {
      heading: "Facility listings",
      paragraphs: [
        "Facility information comes from licensing registers, field checks, facility owners and user reports. We show when each listing was last verified, but we cannot guarantee that opening hours, stock or services are always current. Only verified listings carry the Verified badge, and paying for a plan never buys verification or a higher ranking for clinical referrals. Featured placements are always labelled.",
      ],
    },
    {
      heading: "Acceptable use",
      bullets: [
        "Do not misuse the service, impersonate anyone, post false reviews or report false facility information.",
        "Do not attempt to access other users' data or disrupt the platform.",
        "Treat doctors and support staff with respect; abusive behaviour may lead to suspension.",
      ],
    },
    {
      heading: "Liability",
      paragraphs: [
        "To the extent permitted by law, CareNear is not liable for indirect or consequential loss. Nothing in these terms limits liability that cannot be limited under Nigerian law, including for death or personal injury caused by negligence.",
      ],
    },
    {
      heading: "Changes, termination and law",
      paragraphs: [
        "We may update these terms and will notify you of material changes. You may close your account at any time. These terms are governed by the laws of the Federal Republic of Nigeria.",
      ],
    },
  ],
};

export const telemedicineConsent: LegalDoc = {
  title: "Telemedicine Consent",
  updated: UPDATED,
  intro:
    "Before your first consultation we ask you to read and accept this consent. It explains how remote care works, its limits and your choices.",
  sections: [
    {
      heading: "What telemedicine means",
      paragraphs: [
        "A telemedicine consultation is a medical consultation by chat, audio or video between you and a doctor who is not physically with you. Doctors on CareNear are licensed by the Medical and Dental Council of Nigeria and verified by CareNear before their first consultation.",
      ],
    },
    {
      heading: "Benefits and limits",
      bullets: [
        "You can get advice quickly without travelling or queueing.",
        "A doctor cannot physically examine you. Some conditions cannot be safely assessed remotely and you may be referred for in-person care, tests or an emergency department.",
        "Poor network quality can affect the consultation. Calls switch from video to audio to chat automatically and you will not be charged for a consultation that cannot be completed.",
      ],
    },
    {
      heading: "Emergencies",
      paragraphs: [
        "Telemedicine is not for emergencies. If you have chest pain, difficulty breathing, heavy bleeding, signs of stroke or thoughts of harming yourself, call 112 or go to the nearest emergency facility now. CareNear will show emergency guidance instead of a consultation if you report these symptoms.",
      ],
    },
    {
      heading: "Your information",
      bullets: [
        "Your doctor will see the history, allergies and documents in your CareNear record so they can treat you safely.",
        "Consultations are not recorded. Notes, prescriptions and referrals are stored securely in your record.",
        "You may share photos and documents; only share what you are comfortable with.",
      ],
    },
    {
      heading: "Your choices",
      bullets: [
        "You may stop a consultation at any time.",
        "You may ask for a different doctor or a second opinion.",
        "You may withdraw this consent in Profile → Privacy & data; you will not be able to start new consultations until you accept it again.",
      ],
    },
    {
      heading: "Consulting for a dependant",
      paragraphs: [
        "When you consult for a child or another dependant, you confirm you are their parent, guardian or authorised carer and that you will stay with them during the consultation where appropriate.",
      ],
    },
  ],
};

export const cookiePolicy: LegalDoc = {
  title: "Cookie Policy",
  updated: UPDATED,
  intro:
    "Cookies are small files stored by your browser. We use a few that are strictly necessary and, only if you agree, some for analytics and marketing. We never use cookies to collect health information.",
  sections: [
    {
      heading: "Your choice",
      paragraphs: [
        "When you first visit, we ask whether you accept non-essential cookies. Nothing non-essential is set until you choose. You can change your mind at any time with “Cookie settings” in the footer; withdrawing consent removes analytics cookies already set.",
      ],
    },
    {
      heading: "Categories we use",
      bullets: [
        "Strictly necessary: keep the site secure and remember your cookie choice. Always on.",
        "Analytics: anonymised statistics about which pages are used (Google Analytics 4, with IP anonymisation). Off unless you accept.",
        "Marketing: measure our ads and referral campaigns. Off unless you accept. We do not use cookies for personalised advertising.",
      ],
    },
    {
      heading: "The cookies on this site",
      paragraphs: ["The table below lists every cookie the website may set."],
    },
  ],
};
