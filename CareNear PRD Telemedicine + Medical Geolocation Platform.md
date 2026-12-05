# **CareNear: Product Requirements Document**

**Telemedicine \+ Medical Geolocation Platform (Patient App, Doctor App, Super Admin Dashboard, Landing Page)**

Platforms: iOS, Android, Web (PWA), Admin Web

## **Product Brief**

**The bet:** if people can see the nearest open pharmacy or clinic in under 2 seconds and reach a verified doctor in under 5 minutes, they will use CareNear as their first stop for any health need, and we earn on consultations, subscriptions and facility listings.

|   |   |
| :---- | :---- |
| **Target user (beachhead)** | Urban, smartphone-owning adults aged 22 to 45 in Lagos, plus the parents and children they manage |
| **Supply side** | General practitioners first; pharmacies, clinics and labs as mapped, verifiable facilities |
| **Why now** | High smartphone and mobile-money penetration; post-2020 acceptance of remote care clear doctor shortage poor facility data that nobody owns |
| **Differentiator** | Care discovery and care delivery in one loop: *find, consult, prescribe, fulfil nearby* |
| **Success in 12 months** | 100,000 registered patients, 30,000 MAU, 120,000 completed consults, 15,000 verified facilities |
| **What we need from leadership** | Approval of Lagos-first scope, clinical advisory board, budget for the pilot, and the doctor operating model decision (section Decision Log) |
| **Document status** | Draft v1.1 for stakeholder reviewreview cadence weekly during discovery |

## **Problem, Jobs to Be Done and Evidence**

**Problem statement:** Urban Nigerians cannot quickly answer two questions when they feel unwell: *"Do I need to go somewhere?"* and *"If so, where is the closest trustworthy place that is open right now?"* Today they rely on word of mouth, phone calls and long waits, and they have no verified view of which pharmacy, clinic or doctor to trust.

**Jobs to be done**

| Who | When... | I want to... | So I can... |
| :---- | :---- | :---- | :---- |
| Patient | I feel unwell at night or at work | talk to a real doctor now | avoid a trip and a long queue |
| Patient | I have a prescription | see the nearest open pharmacy | collect it in minutes, not hours |
| Caregiver | my child or parent is sick | manage their care from my phone | decide fast and keep records in one place |
| Doctor | I have gaps in my day | take paid consults on my schedule | earn extra income without a clinic |
| Facility owner | customers cannot find me | be listed accurately and verified | win walk-ins and trust |

**What we know vs what we assume**

| Statement | Status | Evidence needed |
| :---- | :---- | :---- |
| Doctor access is constrained in major African cities | Known (public health workforce data) | None |
| Facility data is incomplete and outdated | Strong signal, not yet measured | Audit 200 listings in pilot area: % wrong hours, wrong pin, closed |
| Patients will pay for a remote consult | Assumed | Willingness-to-pay test at 3 price points |
| Patients will trust an app-listed pharmacy | Assumed | Verified-badge A/B test, trust survey |
| Doctors will accept platform commission of 15% to 25% | Assumed | 20 doctor interviews, fee-band test |
| Video works on typical Lagos 4G and 3G | Assumed | Two-week technical spike across 5 networks |

## 

## **Hypotheses and Riskiest Assumptions**

We test the riskiest assumptions before committing the full build. Each has a pass threshold agreed in advance.

| \# | Hypothesis | How we test | Pass threshold | Kill / pivot signal |
| :---- | :---- | :---- | :---- | :---- |
| H1 | Patients choose a nearby facility from CareNear over Google Maps when trust and hours matter | Prototype test with 30 users; pilot A/B on verified badge | 60% pick the CareNear listing; badge lifts tap-through by 20% or more | Under 30% preference |
| H2 | Patients will start a paid consult within the first week | Smoke-test landing page and waitlist with price tiers | 8% of visitors join waitlist; 25% of waitlist accept a paid slot at launch | Under 3% waitlist conversion |
| H3 | Doctors can respond to an instant request in under 60 seconds | Concierge pilot with 20 doctors | 80% accept within 60 seconds in peak hours | Under 50% acceptance |
| H4 | Video quality is acceptable on typical networks | Technical spike on 5 networks and 5 device types | 95% of calls connect; 90% sustain audio | Under 85% call success |
| H5 | We can reach 90% data freshness at an affordable cost | Field-agent pilot in 2 Lagos areas | Cost under 1.5 USD per verified listing; 90% accuracy on audit | Cost above 3 USD per listing |
| H6 | Search-to-consult conversion reaches 8% | Funnel tracking in pilot | 8% in month 3 | Under 3% |
| H7 | A free nearby search drives repeat usage that supports paid conversion | Cohort analysis | Day-30 retention 35% or higher | Under 15% |

## **OKRs**

**Objective 1: Make finding care near you effortless (first 6 months)**

•       KR1: 8,000 verified facilities mapped in the Lagos pilot area

•       KR2: Nearby search p95 under 1.5 seconds; 95% of pins within 30 m

•       KR3: 4 nearby searches per monthly active user

•       KR4: Wrong-listing reports under 2% of facility views

**Objective 2: Deliver a trusted doctor consult in minutes (first 6 months)**

•       KR1: 200 verified doctors onboarded; 100 online at peak

•       KR2: Median time to doctor connected under 5 minutes

•       KR3: 95% video call success rate; 90% consult completion

•       KR4: Consult CSAT 4.5 out of 5

**Objective 3: Build a sustainable marketplace (12 months)**

•       KR1: 100,000 registered patients; 30,000 MAU; Day-30 retention 35%

•       KR2: 120,000 cumulative completed consults

•       KR3: Gross margin on consults at 60% or higher

•       KR4: Search-to-consult conversion 8%

**Objective 4: Be safe and compliant by design (continuous)**

•       KR1: 100% of red-flag symptom entries show emergency guidance within 10 seconds

•       KR2: Zero critical security incidents; 100% of admin actions audit-logged

•       KR3: 100% of doctors licence-verified before first consult

## 

## **Prioritisation: MoSCoW and RICE**

RICE \= (Reach per month × Impact × Confidence) ÷ Effort. Reach is monthly users at month 12; Impact is scored 0.25 to 3; Effort is in person-months. Scores are estimated to be re-run after the validation experiments.

| Epic | Reach | Impact | Confidence | Effort | RICE | MoSCoW | Phase |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| Nearby facility search and map | 30,000 | 2 | 80% | 4 | 12,000 | Must | MVP |
| Chat consultation | 9,000 | 3 | 80% | 3 | 7,200 | Must | MVP |
| Emergency button and guidance | 3,000 | 3 | 70% | 1 | 6,300 | Must | MVP |
| Payments and wallet | 9,000 | 2 | 90% | 3 | 5,400 | Must | MVP |
| e-Prescription and nearest pharmacy handoff | 8,000 | 2 | 70% | 3 | 3,733 | Must | MVP |
| Audio and video consultation with fallback | 9,000 | 3 | 70% | 6 | 3,150 | Must | MVP |
| Family profiles | 6,000 | 1 | 80% | 2 | 2,400 | Should | Phase 2 |
| Health records | 12,000 | 1 | 70% | 4 | 2,100 | Should | Phase 2 |
| Subscriptions and plans | 4,000 | 2 | 60% | 3 | 1,600 | Should | Phase 2 |
| Facility owner claim and self-edit | 2,000 | 1 | 80% | 2 | 800 | Should | Phase 2 |
| Symptom checker (rules-based) | 8,000 | 1 | 40% | 4 | 800 | Could | Phase 3 |
| Pharmacy stock availability | 3,000 | 1 | 40% | 5 | 240 | Could | Phase 3 |

**Enablers (not scored, because they unlock every epic above):** doctor onboarding and verification (Must, MVP), super admin core with facility CRUD, verification and payouts (Must, MVP), notifications and reminders (Must, MVP), landing page and waitlist (Must, before MVP).

**Won't have in v1:** drug delivery, insurance claims, ambulance dispatch, AI diagnosis shown as a final answer, in-call translation.

## 

## **User Stories and Acceptance Criteria (MVP)**

### **Geolocation**

**GEO-S1: Nearby facilities.** As a patient, I want to see pharmacies and hospitals within a 5-minute walk, so that I can get care without searching elsewhere.

•       Given location permission is granted, when I open Nearby, then results appear in under 2 seconds with walking time, open or closed status and verified badge.

•       Given fewer than 3 results within 5 minutes, when the list loads, then the radius expands automatically and a message explains it.

•       Given location permission is denied, when I open Nearby, then I can type an address or drop a pin and still get results.

**GEO-S2: Emergency.** As a patient in distress, I want one tap to the nearest emergency facility, so that I can act in seconds.

•       Given I tap Emergency, when the screen loads, then the nearest emergency-capable facility is shown with a call button and directions within 3 seconds.

•       Given I choose to share my live location, when I confirm, then my emergency contact receives a link.

**GEO-S3: Facility accuracy.** As a patient, I want to report wrong information, so that the map stays trustworthy.

•       Given I open a facility, when I tap Report, then I can choose the issue, attach a photo and submit in under 30 seconds.

•       Given a report is submitted, then it appears in the admin queue within 1 minute.

### **Patient**

**PT-S1: Instant consult.** As a patient, I want to talk to a doctor now, so that I avoid travelling when I do not need to.

•       Given I describe my symptoms and pay, when I request an instant consult, then I see my queue position and estimated wait, and a doctor connects in under 5 minutes for 80% of requests at peak.

•       Given I enter a red-flag symptom, when I submit, then emergency guidance and the nearest emergency facility appear before payment.

**PT-S2: Weak network.** As a patient on a poor connection, I want the call to continue, so that I do not lose my consultation.

•       Given bandwidth drops below 300 kbps, when video degrades, then the call switches to audio automatically and shows a notice.

•       Given the call drops, when I reopen the app within 30 seconds, then the call reconnects; otherwise the consult moves to chat and the fee is credited or refunded per policy.

**PT-S3: Prescription to pharmacy.** As a patient, I want to see which nearby pharmacy can fill my prescription, so that I can collect it quickly.

•       Given a doctor issues a prescription, when I open it, then I see the 5 nearest open pharmacies with travel time and a call button.

•       Given the prescription has a QR code, when a pharmacist scans it, then the prescription and doctor licence are verified.

### **Doctor**

**DR-S1: Accept requests.** As a doctor, I want to accept or decline instant requests, so that I control my workload.

•       Given I am online, when a request arrives, then I see the triage summary and have 60 seconds to accept before it reassigns.

•       Given I accept, when the room opens, then the patient's history and allergies are visible.

**DR-S2: Prescribe safely.** As a doctor, I want warnings on interactions and allergies, so that I prescribe safely.

•       Given the patient has a recorded allergy, when I add a conflicting drug, then a blocking warning appears and I must acknowledge it.

•       Given I sign, when I submit, then the prescription is time-stamped, signed and delivered to the patient.

**DR-S3: Get paid.** As a doctor, I want transparent earnings and fast payouts, so that I trust the platform.

•       Given a consult completes, when I open Earnings, then I see fee, commission and net amount for that consult.

•       Given I request a payout, then funds arrive within 72 hours.

### **Super Admin**

**AD-S1: Verify doctors.** As an operations officer, I want a checklist workflow, so that no unlicensed doctor goes live.

•       When an application arrives, when I open it, I see documents, licence number lookup results and an SLA timer set to 5 working days.

•       Given I approve, then the doctor can go online only after training is completed, and the action is audit-logged.

**AD-S2: Maintain facility data.** As a data editor, I want to edit pins and hours on a map, so that listings stay accurate.

•       Given I drag a pin, when I save, then the change is versioned with before and after values and the facility's last-verified date updates.

•       Given a duplicate is detected, when I merge, then reviews and claims transfer to the surviving record.

**AD-S3: Monitor live operations.** As an operations manager, I want to see the queue and online doctors, so that I can fix delays quickly.

•       Given the average wait exceeds 5 minutes, when the threshold is crossed, then an alert is raised and I can broadcast a request to offline doctors.

## **Analytics and Instrumentation Plan**

Every metric in the OKRs is tied to an event shipped in the MVP. Events use snake\_case names and carry user\_role, platform, city and app\_version. No clinical content is sent to analytics tools.

| Event | Trigger | Key parameters | Feeds metric |
| :---- | :---- | :---- | :---- |
| sign\_up\_completed | Account created | method, platform | Activation |
| location\_permission\_result | Permission prompt answered | granted or denied | Geo coverage |
| nearby\_search | Nearby screen loaded | category, radius\_min, result\_count, latency\_ms | Searches per MAU; p95 latency |
| facility\_viewed | Facility card opened | facility\_id, category, verified, distance\_min | Search-to-action |
| facility\_action | Call, directions or save tapped | action, facility\_id | Care connections |
| facility\_report\_submitted | Wrong-info report sent | issue\_type | Wrong-listing rate |
| consult\_requested | Instant or scheduled request created | type, specialty | Funnel |
| red\_flag\_triggered | Red-flag rule fired | rule\_id | Safety KPI |
| payment\_completed | Payment success | amount, method | Revenue |
| consult\_connected | Doctor joins | wait\_seconds, channel | Time to doctor |
| call\_quality\_sample | Every 10 seconds in call | bitrate, packet\_loss, fallback\_used | Call success |
| consult\_completed | Consult closed | duration, outcome | Completion rate |
| prescription\_issued | Prescription signed | item\_count | Fulfilment loop |
| pharmacy\_handoff\_tapped | Pharmacy chosen from prescription | facility\_id, distance\_min | Care connections |
| review\_submitted | Rating saved | stars, target\_type | CSAT |

**Core funnels**

1\.      Acquisition: landing visit, app install or waitlist, sign-up, first search or consult within 24 hours.

2\.      Consult: request, payment, doctor connected, consult completed, rating submitted.

3\.      Fulfilment loop: prescription issued, pharmacy handoff tapped, pharmacy visited (self-reported or QR scan).

4\.      Supply: doctor application, verified, trained, first online hour, 10th consult.

**Dashboards:** an executive weekly scorecard (North Star, MAU, consults, revenue, CSAT); a live operations view (queue, wait, call success); a geo-quality view (freshness, reports, coverage and demand-supply gaps by area). Tooling: GA4 for acquisition and web, a product analytics tool for in-app funnels and cohorts, and the warehouse for finance and clinical quality.

## **Go-to-Market and Launch Gates**

**Strategy:** win one dense area before expanding. Geolocation is the free hook that earns daily use; telemedicine is the paid product that monetises it. We build supply first (doctors and verified facilities), then pull demand through the map.

| Lever | Plan |
| :---- | :---- |
| **Beachhead** | Lagos mainland and island: 3 to 5 neighbourhoods with 1,500 or more verified facilities before public launch |
| **Supply acquisition** | Doctor referrals and professional associations; guaranteed minimum hours in the first 60 days; weekly payouts |
| **Demand acquisition** | Waitlist landing page; referral credits (one free follow-up for referrer and friend); partnerships with offices, estates and universities; local SEO for "pharmacy near me" and "24-hour pharmacy" |
| **Pricing hypothesis** | Nearby search free; pay-per-consult at launch; subscriptions from Phase 2 after price testing at 3 points |
| **Facility growth** | Free claim and verification; featured listings only after trust is established, always labelled |
| **Trust** | Verified badge, doctor licence display, privacy page, clinical advisory board named publicly |
| **Support** | In-app chat with 5-minute first response; WhatsApp support line |

**Launch gates** (each must pass before the next phase)

| Gate | Criteria to proceed |
| :---- | :---- |
| G0: Build start | H4 and H5 pass; regulatory path and doctor model decided; clinical advisory board in place |
| G1: Closed beta (200 patients, 30 doctors) | 95% call success; no critical security findings; red-flag flow reviewed by clinicians |
| G2: Public Lagos launch | 1,500 verified facilities; 100 verified doctors; median wait under 5 minutes in beta; CSAT 4.3 or higher |
| G3: Scale to 3 new cities | Day-30 retention 25% or higher; search-to-consult 5% or higher; gross margin 50% or higher |
| G4: Second country | Regulatory licence secured; localisation complete; unit economics positive in Lagos |

**Launch risks to watch weekly:** doctor supply at peak hours, call success on 3G, facility freshness, and any clinical safety incident (escalated within 24 hours).

## **Validation Plan, Decision Log and Ownership**

**Four-week discovery plan (before Gate G0)**

| Week | Activity | Output |
| :---- | :---- | :---- |
| 1 | 20 patient and 20 doctor interviews; 10 pharmacy and clinic owner interviews | Validated jobs to be done; fee and commission feedback |
| 2 | Audit 200 facility listings in the pilot area; technical spike on video across 5 networks | Data freshness baseline (H5); call success rate (H4) |
| 3 | Clickable prototype tests with 30 users; landing page smoke test with 3 price points | Nearby preference (H1); waitlist conversion (H2) |
| 4 | Regulatory review with legal counsel; clinical advisory board workshop; synthesis | Go / no-go memo; updated RICE and roadmap |

**Decision log**

| Decision | Options | Recommendation | Owner | Needed by |
| :---- | :---- | :---- | :---- | :---- |
| Doctor operating model | Employed doctors; open marketplace of independents; hybrid | Hybrid: small employed core for peak coverage plus independents | Product and Clinical lead | Before G0 |
| Launch country and regulator | Nigeria first; Ghana or Kenya first | Nigeria (Lagos) first | Leadership | Before G0 |
| Maps and routing stack | Google Maps; Mapbox; OpenStreetMap with own routing | Hybrid with caching to control cost | Engineering | Week 2 |
| Video provider | Twilio; Agora; Daily; LiveKit | Pick after spike on 3G performance and price | Engineering | Week 2 |
| Gyms and wellness placement | Same map; separate Wellness tab | Separate Wellness tab | Product | Before design |
| Insurance and HMO at launch | Include; defer | Defer to Phase 3 | Product and Business | Before G1 |
| Prescription fulfilment | Prescription handoff only; delivery partnership | Handoff only in v1 | Product | Before G0 |

**Ownership (RACI)**

R \= responsible, A \= accountable, C \= consulted, I \= informed.

| Area | Product | Engineering | Design | Clinical lead | Ops and Data | Legal | Marketing |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| PRD and prioritisation | A / R | C | C | C | C | C | I |
| Geolocation and facility data | A | R | C | I | R | I | I |
| Consultation engine | A | R | C | C | I | C | I |
| Doctor onboarding and verification | A | C | I | R | R | C | I |
| Clinical safety and red-flag rules | C | C | I | A / R | I | C | I |
| Privacy and compliance | C | R | I | C | C | A | I |
| Launch and growth | A | I | C | I | C | C | R |

## **Detailed Requirements**

The sections below hold the full requirement set that the brief above summarises: scope, geolocation and telemedicine requirements, the patient, doctor and super admin PRDs, non-functional requirements, architecture, monetisation, release plan, risks and the landing page copy.

## **1\. Executive Summary**

CareNear is a two-sided telemedicine platform with a geolocation layer for every health-related place around a person. A patient can (a) find a pharmacy, hospital, clinic, lab, dentist, optician or even a gym within a 5-minute walk, and (b) consult a verified doctor by chat or video within minutes. Doctors get a practice tool for schedules, consultations, prescriptions and earnings. A Super Admin dashboard runs the entire marketplace: verification, facilities data, payments, quality, compliance and analytics.

**The core idea:** most people do not know where care is, or whether it is open, or whether to go at all. CareNear answers both questions in one place: *"Do I need to go somewhere, or can a doctor help me right now? And if I need to go, what is closest?"*

**Assumptions made in this draft (change if wrong):**

•       Launch market is Nigeria (Lagos first), designed to expand across Africa. Currency, regulation and payment rails are configurable per country.

•       Network is often weak, so the product is low-bandwidth-first (audio fallback, offline cache, lightweight pages).

•       Prescriptions and referrals are issued digitally by licensed doctors only.

## **2\. Problem Statement**

 **Access:** long travel and waiting times for basic consultations; doctor to patient ratios are low in most African cities.

**Discovery:** health facility data is scattered, outdated and unverified. People cannot tell which pharmacy is open at 10pm or which hospital has an emergency unit.

**Trust:** fake pharmacies, unlicensed practitioners and counterfeit drugs are real risks.

**Continuity:** patient records live on paper or in separate hospital systems, so every visit starts from zero.

## **3\. Vision, Goals and Non-Goals**

**Vision:** Everyone is within five minutes of knowing exactly where to get care, and within five minutes of a doctor.

**Goals (12 months after launch):**

| Goal | Target |
| :---- | :---- |
| Registered patients | 100,000 |
| Monthly active patients (MAU) | 30,000 |
| Verified doctors onboarded | 500 |
| Verified facilities mapped | 15,000 (pharmacies 8,000; clinics/hospitals 3,500; labs 1,500; dentists/eye/others 1,000; gyms/wellness 1,000) |
| Consultations completed | 120,000 cumulative |
| Median time from request to doctor connected | under 5 minutes |
| Consultation completion rate | 90% or higher |
| Patient CSAT | 4.5 / 5 or higher |
| Day-30 patient retention | 35% or higher |
| Facility data freshness | 90% of listings verified in last 90 days |

**Non-goals (v1):** drug delivery logistics, insurance claims adjudication, ambulance dispatch, in-person appointment booking at third-party hospitals' own systems, AI diagnosis shown to patients as a final answer.

## **4\. Users and Personas**

| Persona | Description | Key need |
| :---- | :---- | :---- |
| **Amaka, Patient** | 29, urban professional, smartphone, busy | Fast doctor access without leaving work; nearest open pharmacy |
| **Tunde, Parent / Caregiver** | 38, manages health of kids and parents | Multiple profiles, records in one place, trusted doctors |
| **Ngozi, Low-bandwidth user** | 45, 3G network, budget Android | Works on weak data; audio call fallback; USSD/SMS reminders (Phase 2\) |
| **Dr. Bello, Doctor** | 41, GP, wants extra income and flexible hours | Steady patients, simple tools, quick payouts |
| **Chinedu, Facility owner** | Runs a pharmacy or clinic | Be found, claim and update the listing, get walk-ins |
| **Ada, Super Admin / Ops** | Platform operations | Verify, monitor, resolve disputes, see everything |

## **5\. Product Scope Overview**

**Surfaces:**

1\.      **Patient app:** iOS, Android (React Native or Flutter) and responsive web / PWA.

2\.      **Doctor app:** same mobile apps (role-based login) plus a full web console for desktop use.

3\.      **Super Admin dashboard:** web only.

4\.      **Landing page:** marketing site with waitlist and download links.

**Shared platform services:** auth, geolocation and search, consultation engine (chat and video), payments and wallet, notifications, records, content CMS, analytics.

## **6\. Geolocation: Core Requirements (applies to all surfaces)**

### **6.1 Facility categories**

Pharmacy, hospital, clinic, diagnostic lab, dentist, eye clinic, maternity/paediatric centre, physiotherapy, mental health centre, emergency/24-hour facility, health store, gym/fitness centre, spa/wellness (flagged as *Wellness*, separate from *Medical*).

### **6.2 "5 minutes away" logic (quantified)**

•       **Walking:** 5 minutes at 5 km/h is roughly **400 m** of real walking route (not straight line).

•       **Cycling/bike:** 5 minutes is roughly 1.2 km. **Driving or ride-hailing:** time-based using live traffic.

•       Show **travel time and mode** on every card: "Greenlife Pharmacy: 4 min walk, open until 11pm."

•       Radius chips: **5 min / 10 min / 15 min / 30 min**. Default is 5 min walk; auto-expand with a message if fewer than 3 results.

•       Results are ranked by: travel time (40%), open now (20%), verified status (15%), rating (15%), stock/service match (10%). Weights are configurable by admin.

•       Use route distance from a routing API, with straight-line distance as fallback when offline.

### **6.3 Functional requirements**

| ID | Requirement | Priority |
| :---- | :---- | :---- |
| GEO-1 | Detect current location with permission; manual address / pin drop if denied | P0 |
| GEO-2 | Map view and list view with synced filters | P0 |
| GEO-3 | Filter by category, open now, 24-hour, verified, rating, services (e.g. malaria test, vaccination), payment methods | P0 |
| GEO-4 | Facility detail page: photos, hours, phone, address, services, rating, verified badge, directions, call, share | P0 |
| GEO-5 | Turn-by-turn handoff to Google Maps / Apple Maps / Waze | P0 |
| GEO-6 | "Open now" computed from structured hours, including holidays | P0 |
| GEO-7 | Search by name or need ("paracetamol", "X-ray", "dentist") | P1 |
| GEO-8 | Emergency button: nearest emergency-capable facility, one tap to call, plus share live location with a contact | P0 |
| GEO-9 | Save favourites, recent places | P1 |
| GEO-10 | Facility owner claim flow and self-service edits (admin-approved) | P1 |
| GEO-11 | Crowdsourced corrections: "Report wrong info" with photo | P1 |
| GEO-12 | Offline cache of last search area and saved places | P1 |
| GEO-13 | Pharmacy stock availability (opt-in, facility-updated) | P2 |
| GEO-14 | Geofenced reminders, e.g. "Pharmacy near you is open for your refill" (opt-in) | P2 |
| GEO-15 | Referral to nearest lab / pharmacy directly from a prescription or lab request | P0 |

### **6.4 Data requirements**

•       Facility record: ID, name, category, sub-category, coordinates (lat/lng, accuracy), address, landmark text, hours (structured), phone, services, languages, accessibility, photos, license number, verification status, last verified date, owner, rating.

•       Sources: licensing body registers, partner datasets, field agents, owner claims, user reports. Every record stores source and confidence score.

•       Verification states: *Unverified, Pending, Verified, Suspended*. Only Verified shows the badge. Unverified listings can appear but are labelled.

### **6.5 Performance and accuracy targets**

•       Nearby search response: p95 under 1.5 seconds on 4G.

•       Location accuracy: 95% of pins within 30 m of the entrance.

•       Open-hours accuracy: 95% correct on audit sample.

•       Map load on 3G: under 4 seconds for first usable view.

## **7\. Telemedicine: Core Requirements**

### **7.1 Consultation types**

| Type | Description | Target response |
| :---- | :---- | :---- |
| **Instant consult** | Next available doctor (chat, audio or video) | connected under 5 min |
| **Scheduled consult** | Pick a doctor and slot | at chosen time |
| **Chat consult** | Async or live text with images, files, voice notes | first reply under 10 min |
| **Audio call** | Low-bandwidth fallback | works at 50 kbps or higher |
| **Video call** | HD, adaptive bitrate | works at 300 kbps or higher; auto-downgrade to audio |
| **Follow-up** | Free chat window after paid consult (default 72 hours) | configurable |
| **Second opinion** | Request another doctor on same case (Phase 2\) |   |

### **7.2 Consultation lifecycle**

1\.      Patient chooses a symptom or specialty and describes the issue (text, photos, voice note).

2\.      Triage questionnaire runs. **Red-flag rules** (chest pain, difficulty breathing, heavy bleeding, stroke signs, suicidal thoughts) interrupt and show emergency guidance plus nearest emergency facility.

3\.      Patient picks instant or scheduled, then pays or uses a plan or wallet.

4\.      Doctor accepts, and the session opens (chat, audio or video).

5\.      Doctor documents notes (SOAP), issues prescription, lab request, referral or sick note.

6\.      Patient sees summary, prescription and a **"Get it near you"** list of the closest pharmacies or labs.

7\.      Patient rates the consultation; follow-up window opens.

### **7.3 Functional requirements**

| ID | Requirement | Priority |
| :---- | :---- | :---- |
| TM-1 | Doctor directory with specialty, languages, experience, rating, fee, next availability | P0 |
| TM-2 | Real-time chat with typing indicator, read receipts, images, PDFs, voice notes | P0 |
| TM-3 | 1:1 video and audio calls (WebRTC) with mute, camera flip, screen share (doctor), network quality indicator | P0 |
| TM-4 | Automatic fallback: video to audio to chat as bandwidth drops | P0 |
| TM-5 | Call reconnect within 30 seconds; if failed, switch to chat and credit or refund per policy | P0 |
| TM-6 | In-session waiting room with queue position and estimated wait | P0 |
| TM-7 | e-Prescription with drug database, dose, duration, interactions and allergy warnings, digital signature and QR code | P0 |
| TM-8 | Lab and imaging requests; results upload by patient or lab | P1 |
| TM-9 | Referral letters and sick notes (PDF, verifiable via QR) | P1 |
| TM-10 | Consultation notes, visible to patient (summary) and doctor (full) | P0 |
| TM-11 | Family profiles under one account (up to 6 dependants) | P0 |
| TM-12 | Consultation recording off by default; only with explicit consent from both parties | P2 |
| TM-13 | In-call translation or captions (English, Pidgin, Yoruba, Igbo, Hausa, French) | P3 |
| TM-14 | Group consult / caregiver joins call by link | P2 |
| TM-15 | Chronic care programmes (diabetes, hypertension) with reminders and vitals logging | P2 |

## **8\. Patient Side: PRD (Mobile and Web)**

### **8.1 Key screens and flows**

1\.      **Onboarding:** phone or email sign-up, OTP, name, date of birth, sex, consent (terms, privacy, telemedicine consent), optional location permission with a clear explanation.

2\.      **Home:** search bar ("What do you need?"), quick actions (Talk to a doctor, Find a pharmacy, Find a hospital, Emergency), a mini map with nearest places, upcoming appointments, health tips.

3\.      **Nearby:** map and list, category chips, radius selector, facility detail.

4\.      **Find a doctor:** filters by specialty, price, gender, language, availability and rating.

5\.      **Consultation room:** chat, audio or video, and a side panel for notes and files.

6\.      **Prescriptions and orders:** active and past prescriptions, "Find pharmacy near me", share with pharmacy.

7\.      **Health records:** profile, allergies, conditions, medications, vitals, lab results, documents, timeline.

8\.      **Payments and wallet:** cards, bank transfer, USSD, mobile money, wallet top-up, receipts.

9\.      **Profile and family:** dependants, addresses, emergency contacts, language, notification and privacy settings.

10\.   **Support:** in-app chat support, FAQs, report a problem, report a doctor or facility.

### **8.2 Patient requirements**

| ID | Requirement | Priority |
| :---- | :---- | :---- |
| PT-1 | Sign up, login (OTP, Google, Apple), biometric lock | P0 |
| PT-2 | Find nearby facilities per section 6 | P0 |
| PT-3 | Browse and book doctors; instant and scheduled consult | P0 |
| PT-4 | Chat, audio and video consults per section 7 | P0 |
| PT-5 | Pay per consult, subscription plans (monthly individual and family), wallet | P0 |
| PT-6 | Receive and store e-prescriptions, lab requests and notes | P0 |
| PT-7 | Upload and manage health records | P1 |
| PT-8 | Appointment reminders (push, SMS, email, WhatsApp) at 24h, 1h and 10 min | P0 |
| PT-9 | Rate and review doctors and facilities (post-consult / visit only) | P1 |
| PT-10 | Emergency button and emergency contacts | P0 |
| PT-11 | Symptom checker (rules-based, with disclaimer) | P2 |
| PT-12 | Medication reminders | P1 |
| PT-13 | Web parity for all P0 and P1 features; PWA installable and offline-tolerant | P0 |
| PT-14 | Data export and account deletion | P0 |
| PT-15 | Multi-language UI (English at launch; Pidgin, Yoruba, Hausa, Igbo, French next) | P1 |

### **8.3 Patient experience targets**

•       Sign-up to first doctor consult within **3 minutes**.

•       Nearby results shown in **under 2 seconds** after opening the app.

•       App size under **40 MB**; cold start under **3 seconds** on mid-range Android.

•       Accessibility: WCAG 2.1 AA, scalable fonts, screen reader labels.

## **9\. Doctor Side: PRD (Mobile and Web)**

### **9.1 Onboarding and verification**

•       Apply with name, specialty, licence number (e.g. medical council), certificates, ID, selfie, bank details, practice location.

•       Admin verification against the licensing register; probation period with sample-audited consults.

•       Training module (platform use, telemedicine etiquette, privacy) before first consult.

### **9.2 Key screens and flows**

1\.      **Dashboard:** online/offline toggle, incoming requests, today's schedule, earnings today, rating.

2\.      **Requests queue:** instant requests with triage summary, accept or decline within 60 seconds (auto-reassign after).

3\.      **Calendar:** recurring availability, time off, slot length (15, 20, 30 min), buffers.

4\.      **Consultation workspace (web, split-screen):** video/chat, patient history, notes (SOAP templates), prescription builder, lab request, referral, follow-up scheduler.

5\.      **Patients:** list, history with consent, follow-ups.

6\.      **Earnings:** per consult fees, commission, payouts, statements, tax documents.

7\.      **Profile:** bio, specialties, languages, fees, credentials, reviews.

8\.      **Support and quality:** feedback, flagged consults, policy updates.

### **9.3 Doctor requirements**

| ID | Requirement | Priority |
| :---- | :---- | :---- |
| DR-1 | Registration, document upload, verification status tracker | P0 |
| DR-2 | Availability management and online toggle | P0 |
| DR-3 | Accept, decline or reschedule; auto-reassign on no response | P0 |
| DR-4 | Chat, audio and video with patient context panel | P0 |
| DR-5 | Clinical notes with templates and voice dictation (P2) | P0 |
| DR-6 | e-Prescription with drug search, interaction and allergy checks, digital signature | P0 |
| DR-7 | Lab, imaging and referral orders | P1 |
| DR-8 | Patient-facing nearest pharmacy and lab suggestion from the prescription | P0 |
| DR-9 | Earnings, commission breakdown, payout requests (weekly, min payout configurable) | P0 |
| DR-10 | Fee setting within admin-defined bands | P1 |
| DR-11 | Emergency escalation: mark red flag, send nearest emergency facility to patient | P0 |
| DR-12 | Peer consult / second-opinion request | P2 |
| DR-13 | Continuing education content and CPD tracking | P3 |
| DR-14 | Web console works on a laptop with camera; mobile app works at 3G | P0 |

### **9.4 Doctor targets**

•       Time from application to verified: under **5 working days**.

•       Instant request acceptance rate: **80% or higher** within 60 seconds during online hours.

•       Notes completed within **10 minutes** of consult end for 90% of consults.

•       Payout processing: within **72 hours** of request.

## **10\. Super Admin Dashboard: PRD (Web)**

### **10.1 Purpose**

One control centre to run the marketplace safely: people, places, money, quality, compliance and growth.

### **10.2 Modules**

| Module | Capabilities |
| :---- | :---- |
| **Overview** | Live KPIs (consults now, online doctors, queue time, revenue today, new users), alerts, map of activity |
| **Users (Patients)** | Search, profile, status (active, suspended), consult history, support notes, data export/deletion requests |
| **Doctors** | Applications queue, verification checklist, licence check, approve/reject/suspend, ratings, complaints, performance, fee bands |
| **Facilities and Geo-data** | Add/import (CSV, API), edit pins on map, hours, verification workflow, duplicates merge, claim requests, user-reported errors, freshness heatmap, coverage by area |
| **Consultations** | Live monitor, queue, history, audit trail, flagged sessions, refunds, dispute resolution (recordings only if consented) |
| **Prescriptions and Orders** | Volume, drug categories, controlled-drug rules, abuse detection, pharmacy partner activity |
| **Payments and Finance** | Transactions, wallet, subscriptions, commissions, payouts, refunds, reconciliation, revenue reports, tax exports |
| **Pricing and Plans** | Consult fee bands, subscription plans, coupons, referral credits, corporate plans |
| **Content / CMS** | Health articles, FAQs, notifications templates, in-app banners, landing page blocks |
| **Notifications** | Push, SMS, email, WhatsApp campaigns and transactional templates, segments |
| **Support** | Ticketing, chat inbox, SLAs, canned replies, escalation |
| **Quality and Safety** | Rating monitor, red flag report, adverse event log, clinical audit sampling, content moderation |
| **Compliance and Audit** | Consent logs, access logs, data requests, regulator export, retention rules |
| **Analytics** | Funnels, cohort retention, geo demand heatmaps, supply gaps (areas with demand but no doctors or pharmacies), consult outcomes |
| **Settings** | Roles and permissions, countries, languages, currencies, feature flags, radius and ranking weights, integrations, API keys |

### **10.3 Admin roles (RBAC)**

Super Admin, Operations Manager, Verification Officer, Data/Geo Editor, Finance Officer, Support Agent, Clinical Auditor, Marketing/Content. Each role has least-privilege permissions; every admin action is logged with user, time, IP and before/after values.

### **10.4 Admin requirements**

| ID | Requirement | Priority |
| :---- | :---- | :---- |
| AD-1 | Secure login with SSO and mandatory 2FA | P0 |
| AD-2 | Doctor verification workflow with checklist and SLA timer | P0 |
| AD-3 | Facility CRUD, bulk import, map editor, verification states | P0 |
| AD-4 | Live consultation and queue monitor | P0 |
| AD-5 | Payments, commissions, payouts and refunds management | P0 |
| AD-6 | Role-based access and full audit logs | P0 |
| AD-7 | Support ticketing and dispute workflow | P1 |
| AD-8 | Analytics dashboards with CSV and scheduled report export | P1 |
| AD-9 | Campaign and notification builder | P1 |
| AD-10 | Supply-demand gap analysis map | P1 |
| AD-11 | Feature flags, ranking weights and radius configuration | P1 |
| AD-12 | Clinical quality sampling tool | P2 |
| AD-13 | Fraud and anomaly alerts (duplicate accounts, fake reviews, prescription abuse) | P2 |

### **10.5 Admin targets**

•       Dashboard load under **3 seconds** with up to 1M records.

•       Doctor application SLA: **5 working days**; facility claim SLA: **3 working days**.

•       Support first response: **under 5 minutes** (chat), **4 hours** (email).

## **11\. Non-Functional Requirements**

| Area | Requirement |
| :---- | :---- |
| **Availability** | 99.9% monthly uptime; consult engine 99.95% |
| **Scalability** | 5,000 concurrent consults, 50,000 concurrent users at 12 months |
| **Latency** | API p95 under 400 ms; video end-to-end under 300 ms where network permits |
| **Security** | TLS 1.2+, encryption at rest (AES-256), field-level encryption for clinical data, secrets in a vault, regular penetration tests, OWASP top 10 controls |
| **Privacy** | Data minimisation, explicit consent, patient access, export and deletion; data residency options per country |
| **Compliance** | Aligned with the Nigeria Data Protection Act (NDPA), medical council telemedicine guidelines, GDPR-style principles; HIPAA-grade controls as a quality bar; licence verification records retained |
| **Reliability** | Multi-region failover for video (TURN/STUN servers), automatic retries, graceful degradation |
| **Accessibility** | WCAG 2.1 AA |
| **Observability** | Centralised logging, tracing, real-time alerting, call quality (MOS) metrics |
| **Device support** | iOS 15+, Android 8+, last 2 versions of Chrome, Safari, Edge, Firefox |

## **12\. Suggested Technical Architecture**

•       **Clients:** React Native or Flutter (mobile); React/Next.js (web, PWA); React admin app.

•       **Backend:** modular services (Auth, Users, Doctors, Facilities/Geo, Consultations, Payments, Notifications, Records, Admin) behind an API gateway; PostgreSQL with PostGIS for geospatial queries; Redis for queues and caching; object storage for files.

•       **Search:** Elasticsearch/OpenSearch with geo-distance and text search.

•       **Real-time:** WebSocket for chat; WebRTC for audio/video via a provider (e.g. Twilio, Agora, Daily, LiveKit) with TURN servers.

•       **Maps and routing:** Google Maps Platform or Mapbox / OpenStreetMap with a routing engine (OSRM, Valhalla) to control cost.

•       **Payments:** Paystack or Flutterwave (cards, bank transfer, USSD), mobile money; wallet ledger with double-entry.

•       **Notifications:** FCM/APNs, SMS gateway, WhatsApp Business API, email provider.

•       **Infra:** cloud with local or regional data residency, containers, CI/CD, infrastructure as code.

## **13\. Data Model (high level)**

**Entities:** User, PatientProfile (with dependants), Doctor, Facility, FacilityService, FacilityHours, Consultation, Message, CallSession, Prescription, PrescriptionItem, LabRequest, Referral, HealthRecord, Payment, Wallet, Transaction, Payout, Review, Notification, SupportTicket, AdminUser, Role, AuditLog.

**Key relationships:** a Patient has many Consultations; a Consultation has one Doctor, many Messages, one CallSession (optional), many Prescriptions; a Prescription can link to a Facility (pharmacy) chosen by the patient; Facilities have many Services and Reviews.

## **14\. Integrations**

•       Maps, routing and geocoding.

•       Payment gateways and mobile money.

•       Licensing-body registers (doctor and pharmacy verification) and drug databases (e.g. national drug register / WHO ATC/RxNorm mapping).

•       Identity verification (BVN/NIN or equivalent via KYC provider) for doctors and payouts.

•       Lab partners and pharmacy partners (API or portal).

•       WhatsApp and SMS for reminders.

•       Analytics (GA4 or equivalent) and crash reporting.

## **15\. Monetisation**

| Stream | Model |
| :---- | :---- |
| Consultation fees | Platform commission of 15% to 25% on each consult |
| Subscriptions | Individual and family monthly plans with included consults |
| Corporate / HMO plans | Per-employee monthly fee |
| Facility listings | Free basic listing; paid featured listing and analytics (clearly labelled, never affects clinical referrals) |
| Pharmacy and lab partnerships | Referral fees on fulfilled orders (Phase 2\) |
| Data insights | Anonymised, aggregated demand insights for public health partners (consent-based) |

**Illustrative unit economics (Month 12):** 30,000 MAU, 15% convert to paid consults monthly, average 1.4 consults each, average fee 5,000 NGN, 20% commission, giving roughly 6,300 consults per month and about 6.3M NGN monthly commission before subscriptions and listings. Replace with real pricing.

## **16\. Success Metrics (North Star and supporting)**

**North Star:** Number of successful care connections per month (completed consults plus facility visits initiated through the app).

| Category | Metric | Target |
| :---- | :---- | :---- |
| Acquisition | Cost per registered patient | under 1.5 USD |
| Activation | Sign-up to first action (search or consult) in 24h | 60% |
| Engagement | Nearby searches per MAU per month | 4 or more |
| Conversion | Search-to-consult conversion | 8% |
| Supply | Doctors online during peak hours | 100 or more |
| Quality | Consult rating 4 stars or above | 90% |
| Safety | Red-flag detection to emergency guidance within 10 seconds | 100% |
| Reliability | Video call success rate | 95% or higher |
| Geo quality | Reported wrong-listing rate | under 2% of views |
| Financial | Gross margin on consults | 60% or higher |

## **17\. Release Plan**

| Phase | Timeline | Scope |
| :---- | :---- | :---- |
| **Phase 0: Discovery** | Weeks 1 to 4 | Research, clinical and legal advisors, data sourcing, design system, prototypes, vendor selection |
| **Phase 1: MVP (Lagos pilot)** | Months 2 to 5 | Patient app and web (nearby, chat consult, video consult, payments, e-prescription), doctor app and web, admin core (verification, facilities, payments), landing page; 100 doctors, 3,000 facilities |
| **Phase 2: Growth** | Months 6 to 9 | Family profiles, subscriptions, records, lab requests, reminders, owner claims, analytics, WhatsApp, 3 more cities |
| **Phase 3: Scale** | Months 10 to 14 | Chronic care programmes, pharmacy stock, corporate plans, multi-language, second opinion, fraud tools, second country |
| **Phase 4: Intelligence** | 14 months+ | AI triage assist, voice dictation notes, predictive supply planning, captions/translation |

## **18\. Risks and Mitigations**

| Risk | Impact | Mitigation |
| :---- | :---- | :---- |
| Poor or outdated facility data | Loss of trust | Verification workflow, field agents, user reports, freshness score, "last verified" shown |
| Weak networks break video | Failed consults | Adaptive bitrate, audio and chat fallback, reconnect logic, low-data mode |
| Clinical safety and liability | Harm, legal exposure | Red-flag triage, scope-of-practice rules, clinical governance board, malpractice cover, audit sampling |
| Regulatory changes | Delays | Early regulator engagement, configurable policies per country |
| Doctor supply shortage | Long waits | Incentives, flexible hours, diaspora doctors, scheduling tools |
| Fraud (fake doctors, fake reviews, prescription abuse) | Brand damage | KYC, licence checks, reviews only after verified visits, anomaly detection, controlled drug restrictions |
| Data breach | Severe | Encryption, least privilege, pentests, incident response plan, cyber insurance |
| Map cost overrun | Margin | Use open data and caching, quotas, hybrid routing |
| Low payment success | Lost revenue | Multiple payment rails, retry, wallet |

## **19\. Dependencies and Open Questions**

1\.      Which country and regulator come first, and what licences are required for telemedicine and for e-prescriptions?

2\.      Will you hire or contract doctors, or run an open marketplace with verified independents?

3\.      Which maps and video provider fits the cost and data-residency needs?

4\.      Will pharmacies fulfil e-prescriptions directly, and will you offer delivery in Phase 2?

5\.      Should gyms and wellness sit inside the same map or in a separate "Wellness" tab? (This draft recommends a separate tab so medical results stay clean.)

6\.      Do you want insurance or HMO integration at launch?

## **20\. Landing Page: Full Copy**

### **Page structure (top to bottom)**

1\.      Sticky navigation

2\.      Hero

3\.      Trust bar

4\.      How it works

5\.      Features: Find care near you

6\.      Features: Talk to a doctor

7\.      Categories grid

8\.      For doctors

9\.      For facilities

10\.   Safety and privacy

11\.   Testimonials

12\.   Pricing

13\.   FAQ

14\.   Final call to action

15\.   Footer

### **1\. Navigation**

**Logo:** CareNear \| **Links:** How it works, Find care, Doctors, For Doctors, Pricing, FAQ \| **Buttons:** Log in, Get the app

### **2\. Hero**

**Headline:** Healthcare, five minutes away.

**Subheadline:** Talk to a verified doctor in minutes, and find the nearest pharmacy, hospital, lab or clinic, all in one app.

**Primary button:** Download the app \| **Secondary button:** Talk to a doctor now

**Microcopy:** No queues. No guesswork. Available 24/7 on iOS, Android and web.

**Hero visual idea:** phone showing a map with a pin labelled "Pharmacy, 4 min walk" beside a video call with a doctor.

### **3\. Trust bar**

"500+ verified doctors \| 15,000+ mapped facilities \| Under 5 minutes to connect \| Your data stays private and encrypted" *(use real numbers at launch)*

### **4\. How it works**

**Section title:** Care in three simple steps

1\.      **Tell us what you need.** Describe your symptoms or search for a pharmacy, hospital or lab.

2\.      **Connect instantly.** Chat or video call a verified doctor, or see what is open near you, with walking time.

3\.      **Get sorted.** Receive your prescription and find the nearest pharmacy to pick it up.

### **5\. Find care near you**

**Title:** Know what is close. Know it is open.

**Body:** CareNear shows pharmacies, hospitals, clinics, labs, dentists and more around you, with real walking time, opening hours and verified status. Need help in a hurry? One tap finds the nearest emergency facility.

**Bullets:**

•       See places within a 5-minute walk

•       Open now, 24-hour and verified filters

•       Directions in one tap

•       Call or save places you trust

•       Gyms and wellness centres too

### **6\. Talk to a doctor**

**Title:** A doctor in your pocket.

**Body:** Chat, audio or video call licensed doctors from your phone or computer. Share photos, lab results and history safely. Get a digital prescription and follow-up care, without leaving home.

**Bullets:**

•       Connect in under 5 minutes

•       Chat, audio and video in one place

•       Works on weak networks

•       Free follow-up chat for 72 hours

•       Add your family to one account

### **7\. Categories grid**

Pharmacies \| Hospitals \| Clinics \| Labs \| Dentists \| Eye care \| Maternity \| Mental health \| Emergency \| Gyms and wellness

### **8\. For doctors**

**Title:** Practise on your terms.

**Body:** Set your hours, see patients from anywhere, write prescriptions in seconds, and get paid fast. Join a growing network of verified doctors.

**Button:** Apply as a doctor

### **9\. For pharmacies and clinics**

**Title:** Be found by people who need you.

**Body:** Claim your free listing, update your hours and services, and get a verified badge so patients trust and visit you.

**Button:** Claim your listing

### **10\. Safety and privacy**

**Title:** Your health, protected.

**Body:** Every doctor is licence-checked. Every facility is verified before it earns a badge. Your records are encrypted, never sold, and shared only with your consent.

### **11\. Testimonials (placeholders)**

•       "I found an open pharmacy at 11pm in two taps." (Amaka, Lagos)

•       "My child had a fever and I spoke to a doctor in four minutes." (Tunde, Abuja)

•       "I see patients between shifts and get paid weekly." (Dr. Bello)

### **12\. Pricing**

**Pay as you go:** from \[price\] per consultation \| **Individual plan:** \[price\]/month, includes \[n\] consults \| **Family plan:** \[price\]/month, up to 6 people, includes \[n\] consults. *Finding nearby care is always free.*

### **13\. FAQ**

**Is CareNear a replacement for emergency care?** No. In an emergency, use the Emergency button or call your local emergency number.

**Are the doctors real and licensed?** Yes. We verify licence numbers and credentials before any doctor takes a consultation.

**Can I get a prescription?** Yes, where a doctor judges it appropriate. You can then see the nearest pharmacies.

**What if my network is poor?** The call automatically switches from video to audio or chat.

**Is my information private?** Yes. Your data is encrypted and only shared with your consent.

**How are places verified?** Through licence registers, owner claims, field checks and user reports, with the last verified date shown.

**How do I list my pharmacy or clinic?** Tap "Claim your listing" and follow the steps.

### **14\. Final call to action**

**Headline:** Your next step in healthcare starts here.

**Body:** Join thousands finding care faster. Download CareNear today.

**Buttons:** App Store \| Google Play \| Use on web

### **15\. Footer**

About \| Careers \| Blog \| For Doctors \| For Facilities \| Privacy Policy \| Terms \| Telemedicine Consent \| Contact \| Social links. *Disclaimer: CareNear does not replace emergency services.*

### **SEO and conversion notes**

•       Title tag: "CareNear \| Talk to a Doctor and Find Pharmacies and Hospitals Near You"

•       Meta description: "Chat or video call verified doctors in minutes and find the nearest pharmacy, hospital or lab within a 5-minute walk."

•       Target keywords: online doctor, telemedicine app, pharmacy near me, hospital near me, 24-hour pharmacy.

•       Core web vitals targets: LCP under 2.5s, page weight under 1 MB, mobile-first.

•       Conversion goals: 8% visit-to-install or waitlist, 20% scroll to the doctor section.

## **DESIGNS MOCKUPS**  [**https\://drive.google.com/drive/folders/1j8hsfyLkTJVjIqTK6gqVQfVmlEhLWOYw?usp=drive\_link**](https://drive.google.com/drive/folders/1j8hsfyLkTJVjIqTK6gqVQfVmlEhLWOYw?usp=drive_link) 

The HealthNear documentation will be consolidated into one professional Product Management document. It will be comprehensive but direct, avoiding unnecessary explanations and repetition. It will serve as the central reference document for management, developers, designers and QA.

# **HEALTHNEAR**

## **Comprehensive Product Requirements & Implementation Document**

**Document Type:** Product Requirements, Strategy & Technical Implementation Specification  
**Product:** HealthNear  
**Document Owner:** Product Management  
**Document Status:** Product Definition  
**Launch Market:** Nigeria  
**Initial Launch Locations:** Lagos and Abuja  
**Platform:** Web and Mobile Applications

---

# **1\. Executive Summary**

HealthNear is a digital healthcare discovery and telemedicine platform designed to connect patients with healthcare professionals and healthcare facilities across Nigeria.

The platform will enable users to discover nearby hospitals, clinics, pharmacies, diagnostic centres, laboratories, dental clinics and other healthcare providers. Patients will also be able to find verified doctors, schedule appointments and receive medical consultations through video, audio and chat.

HealthNear will operate as a multi-sided healthcare platform comprising patients, doctors, healthcare facilities and platform administrators.

The product will be delivered through six interconnected interfaces:

1. Patient Mobile Application  
2. Patient Web Application  
3. Doctor Mobile Application  
4. Doctor Web Application  
5. Super Admin Dashboard  
6. Public Landing Page

The initial launch will focus on Lagos and Abuja, with an architecture that supports expansion across Nigeria.

**Product Positioning:** Healthcare, closer to you.

# **2\. Product Vision and Objectives**

## **2.1 Vision**

To make healthcare more accessible by connecting people to reliable healthcare professionals and facilities, regardless of their location.

## **2.2 Product Objectives**

* Simplify access to healthcare services across Nigeria.  
* Help patients discover healthcare facilities based on location and service requirements.  
* Enable patients to consult verified doctors remotely.  
* Provide healthcare professionals with tools to manage consultations and appointments.  
* Enable healthcare facilities to manage their online presence and attract patients.  
* Establish a scalable digital healthcare network.  
* Generate revenue through consultation commissions and facility subscriptions.

## **2.3 Success Metrics**

| Metric | Initial Target |
| ----- | ----- |
| Patient registration completion | 80%+ |
| Appointment booking success | 95%+ |
| Payment success rate | 95%+ |
| Doctor verification turnaround | Within 48 hours |
| Facility verification turnaround | Within 72 hours |
| Nearby search response time | Under 3 seconds (P95) |
| Successful consultation completion | 95%+ |
| Patient satisfaction | 4.5/5 |

These are proposed product targets and will be reviewed against actual pilot performance.

# **3\. Target Users**

## **3.1 Patients**

Individuals seeking healthcare services, medical professionals, appointments or nearby facilities.

**Primary needs:**

* Find nearby healthcare facilities.  
* Find doctors by specialty.  
* Book appointments.  
* Consult doctors remotely.  
* Access consultation history.  
* Receive appointment notifications.

## **3.2 Doctors**

Registered medical professionals who want to provide remote consultations and manage their appointments.

**Primary needs:**

* Create professional profiles.  
* Submit credentials for verification.  
* Manage availability.  
* Accept and conduct consultations.  
* Maintain consultation records.  
* Track earnings and payouts.

## **3.3 Healthcare Facilities**

Hospitals, clinics, pharmacies, diagnostic centres, laboratories and other healthcare service providers.

**Primary needs:**

* Register their facilities.  
* Manage facility information.  
* List available services.  
* Manage operating hours and locations.  
* Improve online visibility.  
* Access subscription features and performance analytics.

## **3.4 Platform Administrators**

HealthNear's internal operations and management team.

**Primary needs:**

* Manage users and facilities.  
* Verify professional credentials.  
* Monitor consultations and payments.  
* Manage subscriptions and commissions.  
* Handle complaints and disputes.  
* Monitor platform performance.

# **4\. Product Scope and Platform Requirements**

HealthNear will launch with six interconnected experiences.

## **4.1 Patient Mobile Application**

The patient application will provide access to healthcare discovery, doctor search, appointments and telemedicine.

**Core features:**

* User registration and login.  
* OTP verification.  
* Patient profile management.  
* Location permissions and manual location selection.  
* Nearby healthcare facility discovery.  
* Facility search and filtering.  
* Doctor discovery and specialty filtering.  
* Doctor profiles and availability.  
* Appointment booking and rescheduling.  
* Video, audio and chat consultations.  
* Online payment.  
* Consultation history.  
* Medical document access.  
* Notifications and reminders.  
* Reviews and ratings.  
* Customer support.  
* Privacy and account settings.

**Primary navigation:** Home \| Discover \| Consultations \| Appointments \| Profile.

## **4.2 Patient Web Application**

The web application will provide the same essential patient capabilities with a more extensive desktop experience.

**Core features:**

* Registration and authentication.  
* Healthcare facility discovery.  
* Interactive map and search results.  
* Doctor directory.  
* Doctor profiles.  
* Appointment scheduling.  
* Online consultation.  
* Payment management.  
* Consultation history.  
* Medical records and documents.  
* Notifications.  
* Patient profile and privacy settings.

## **4.3 Doctor Mobile Application**

The doctor application will allow healthcare professionals to manage their availability and consultations.

**Core features:**

* Doctor registration.  
* Credential submission.  
* Verification status.  
* Professional profile management.  
* Specialty and qualification management.  
* Availability scheduling.  
* Appointment management.  
* Consultation notifications.  
* Video, audio and chat.  
* Patient consultation history, subject to authorised access.  
* Clinical notes and documentation.  
* Prescriptions and referrals where legally permitted.  
* Earnings dashboard.  
* Payout tracking.  
* Account settings.

## **4.4 Doctor Web Application**

The web application will provide an expanded workspace for doctors.

**Core features:**

* Dashboard and appointment overview.  
* Patient management.  
* Calendar and availability management.  
* Consultation management.  
* Secure clinical documentation.  
* Prescription and referral workflows where permitted.  
* Earnings and transaction history.  
* Performance analytics.  
* Profile and credential management.

## **4.5 Super Admin Dashboard**

The super admin dashboard will serve as the central operational management interface.

**Core modules:**

| Module | Functional Requirements |
| ----- | ----- |
| Dashboard | Platform statistics, activities and performance |
| Patient Management | View, manage and restrict patient accounts |
| Doctor Management | Review, verify, approve and suspend doctors |
| Facility Management | Create, edit, approve and manage facilities |
| Verification | Manage submitted credentials and documents |
| Geolocation | Manage facility coordinates and location accuracy |
| Appointments | Monitor bookings and appointment statuses |
| Consultations | Monitor consultation metadata and operational issues |
| Payments | Track transactions, commissions and refunds |
| Payouts | Monitor doctor settlements |
| Subscriptions | Manage facility plans and renewals |
| Support | Handle tickets, complaints and disputes |
| Content | Manage categories, FAQs and landing page content |
| Analytics | Generate operational and financial reports |
| User Access | Manage internal roles and permissions |
| Audit Logs | Track administrative activities |

Administrative access to clinical records must remain restricted and justified. Super administrators should not automatically receive unrestricted access to patient medical information.

## **4.6 Public Landing Page**

The landing page will introduce HealthNear and direct visitors into the platform.

**Required sections:**

* Hero section.  
* Product introduction.  
* How HealthNear works.  
* Find a doctor.  
* Find healthcare facilities.  
* Telemedicine features.  
* Benefits for patients.  
* Benefits for doctors.  
* Benefits for healthcare facilities.  
* Frequently asked questions.  
* Contact information.  
* Privacy policy.  
* Terms of service.  
* Medical disclaimer.  
* Registration and download links.

**Suggested headline:** Healthcare, closer to you.

**Primary CTA:** Find Healthcare Near You.

**Secondary CTAs:** Join as a Doctor \| Register a Facility.

# **5\. Core Product Functional Requirements**

## **5.1 Healthcare Facility Discovery**

The platform must allow patients to discover healthcare facilities using their current or manually selected location.

**Supported categories:**

* Hospitals.  
* Clinics.  
* Pharmacies.  
* Diagnostic centres.  
* Laboratories.  
* Dental clinics.  
* Eye clinics.  
* Physiotherapy centres.  
* Mental health services.  
* Specialist centres.  
* Other approved healthcare providers.

**Facility search requirements:**

Users should be able to filter by:

* Facility category.  
* Distance.  
* Available services.  
* Operating status.  
* Verification status.  
* Facility name.  
* Location.

Each facility listing should display:

* Facility name.  
* Facility category.  
* Address.  
* Distance from the selected location.  
* Walking and driving travel estimates where available.  
* Operating hours and status.  
* Available services.  
* Contact information.  
* Directions.  
* Verification status.

### **Five-Minute Proximity Requirement**

HealthNear should identify facilities that are within approximately five minutes of walking travel time where routing data supports that result.

This must be calculated using actual pedestrian routing data rather than a fixed radius or straight-line distance.

If a pedestrian route cannot be calculated, the platform should communicate that the travel estimate is unavailable rather than presenting an invented value.

Users must still be able to search when GPS permissions are denied by manually entering a location.

## **5.2 Doctor Discovery**

Patients should be able to find doctors using:

* Specialty.  
* Location.  
* Consultation availability.  
* Consultation fee.  
* Verification status.  
* Name.

Doctor profiles should contain:

* Professional name.  
* Profile photograph.  
* Specialty.  
* Qualifications.  
* Years of experience, where verified.  
* Professional registration status.  
* Consultation fee.  
* Available appointment slots.  
* Consultation options.  
* Ratings and reviews.

Only appropriately verified and authorised doctors should be allowed to accept consultations.

## **5.3 Appointment Management**

Patients should be able to:

* Select a doctor.  
* View available appointment slots.  
* Select consultation type.  
* Review consultation fees.  
* Confirm appointments.  
* Complete payment.  
* Receive confirmation.  
* Reschedule or cancel according to policy.

**Appointment statuses:**

Requested → Booked → Confirmed → Ready → In Progress → Completed.

Additional statuses:

Cancelled, Rescheduled, No-show, Failed, Refunded and Disputed.

The system must prevent double booking.

Appointment slots should be temporarily reserved during payment processing. An expired or failed reservation must release the slot.

## **5.4 Telemedicine**

HealthNear will support three consultation channels:

1. Video consultation.  
2. Audio consultation.  
3. Secure chat consultation.

**Functional requirements:**

* Consultation room creation.  
* Patient and assigned doctor authentication.  
* Secure consultation access.  
* Connection status.  
* Appointment reminders.  
* Chat messaging.  
* Consultation notes.  
* Consultation completion.  
* Connection recovery.  
* Consultation history.

Consultation recordings should be disabled by default. Any future recording functionality must undergo appropriate consent, privacy and legal review.

If a consultation is interrupted, the system must not automatically mark it as completed.

HealthNear should clearly communicate that remote consultations are not a substitute for emergency medical care and provide appropriate emergency guidance.

## **5.5 Facility Registration and Management**

HealthNear will support two facility onboarding methods.

**Method A: Self-registration**

1. Facility representative creates an account.  
2. Representative submits facility details.  
3. Facility category is selected.  
4. Address and coordinates are submitted.  
5. Services and operating hours are entered.  
6. Required documents are uploaded.  
7. Application is submitted.  
8. Administrator reviews the application.  
9. Facility is approved, rejected or returned for correction.

**Method B: Administrator-managed registration**

1. Administrator creates a facility record.  
2. Facility information is entered.  
3. Coordinates are verified.  
4. Relevant documentation is uploaded.  
5. Administrator reviews the record.  
6. Facility is approved and published.

Existing facilities should be able to request ownership of their listings through a claim process.

The system must detect potential duplicate facility records.

## **5.6 Doctor Verification**

Doctor verification must include applicable professional information:

* Legal name.  
* Medical specialty.  
* Professional registration number.  
* Qualifications.  
* Licence documentation.  
* Practice status.  
* Verification date.  
* Verification officer.  
* Licence expiry date, where applicable.

Verification must be completed before a doctor can accept consultations.

## **5.7 Reviews and Ratings**

Patients should be allowed to review eligible completed services.

Requirements:

* Only eligible completed appointments can generate reviews.  
* One review per eligible service.  
* Administrators can investigate reported reviews.  
* Reviews must follow platform moderation policies.  
* Review eligibility and display rules must be transparent.

# **6\. Business Model and Revenue Requirements**

HealthNear will generate revenue through two primary channels.

## **6.1 Consultation Commission**

The platform will deduct a configurable commission from eligible completed consultations.

**Illustrative example:**

| Description | Amount |
| ----- | ----- |
| Consultation fee | ₦10,000 |
| Platform commission (15%) | ₦1,500 |
| Doctor earnings | ₦8,500 |

The commission rate must be configurable by the administrator.

The system must support:

* Commission calculation.  
* Transaction records.  
* Payment verification.  
* Refund management.  
* Doctor earnings.  
* Payout tracking.  
* Financial reconciliation.

Commission should only be recognised on consultations that satisfy the platform's completion and settlement rules.

## **6.2 Facility Subscription**

Healthcare facilities will subscribe to paid plans for enhanced platform capabilities.

| Plan | Proposed Features |
| ----- | ----- |
| Basic | Facility listing and basic profile management |
| Growth | Enhanced profile, analytics and service management |
| Premium | Advanced visibility tools, branch management and additional operational features |

Subscription pricing will be configurable.

Subscription payment must not automatically grant a facility a verified status or guarantee preferential search ranking.

## **6.3 Payment Integration**

The platform should support approved payment providers such as Paystack or Flutterwave, subject to technical and commercial assessment.

Payment requirements:

* Secure payment initiation.  
* Server-side transaction verification.  
* Payment confirmation.  
* Webhook handling.  
* Duplicate transaction protection.  
* Refund management.  
* Reconciliation.  
* Transaction history.

The frontend must never be treated as the authoritative source of payment success.

# **7\. Product Architecture and Technical Requirements**

## **7.1 Recommended Architecture**

HealthNear should initially use a modular monolithic architecture with clear domain boundaries. This will reduce unnecessary infrastructure complexity while supporting future scaling.

**Recommended technology stack:**

| Layer | Proposed Technology |
| ----- | ----- |
| Mobile applications | Flutter |
| Web applications | Next.js / React |
| Backend | NestJS / Node.js |
| API | REST API |
| Database | PostgreSQL |
| Geospatial database | PostGIS |
| Real-time communication | WebSockets |
| Video and audio | WebRTC through a managed provider |
| Cache | Redis |
| File storage | S3-compatible storage |
| Authentication | Secure token-based authentication |
| Notifications | Firebase Cloud Messaging / APNs |
| Payments | Paystack / Flutterwave |
| Maps and routing | Google Maps / Mapbox |
| Cloud infrastructure | AWS / Azure |

These are proposed technology choices and should be confirmed during technical discovery.

## **7.2 Core Database Entities**

The database should include:

* Users.  
* Patient profiles.  
* Doctor profiles.  
* Doctor credentials.  
* Facilities.  
* Facility branches.  
* Facility services.  
* Facility operating hours.  
* Facility documents.  
* Facility subscriptions.  
* Subscription plans.  
* Doctor availability.  
* Appointments.  
* Consultations.  
* Consultation notes.  
* Medical documents.  
* Messages.  
* Conversations.  
* Payments.  
* Commissions.  
* Payouts.  
* Refunds.  
* Notifications.  
* Reviews.  
* Support tickets.  
* Consent records.  
* Audit logs.

Medical information must be protected through strict record-level access controls.

## **7.3 API Requirements**

All APIs should use versioning, beginning with `/api/v1`.

**Core API groups:**

| API Group | Purpose |
| ----- | ----- |
| `/auth` | Registration, login and authentication |
| `/patients` | Patient profile management |
| `/doctors` | Doctor profiles and discovery |
| `/facilities` | Facility management and discovery |
| `/locations` | Location search and geolocation |
| `/appointments` | Booking and scheduling |
| `/consultations` | Video, audio and chat sessions |
| `/medical-records` | Authorised clinical documentation |
| `/payments` | Transactions and verification |
| `/commissions` | Platform revenue calculations |
| `/payouts` | Doctor settlements |
| `/subscriptions` | Facility subscriptions |
| `/notifications` | Alerts and reminders |
| `/admin` | Administrative operations |

### **Nearby Facility API**

The nearby search endpoint should accept:

* Latitude.  
* Longitude.  
* Facility category.  
* Travel mode.  
* Maximum results.  
* Optional search filters.

The response should include:

* Facility ID.  
* Facility name.  
* Facility category.  
* Address.  
* Coordinates.  
* Distance in metres.  
* Walking ETA, where available.  
* Driving ETA, where available.  
* Verification status.  
* Operating status.  
* Services.

The response should also distinguish calculated travel estimates from unavailable estimates and include the timestamp or freshness of routing data.

### **API Security**

All endpoints must implement:

* Authentication.  
* Role-based permissions.  
* Object-level authorisation.  
* Input validation.  
* Rate limiting.  
* Pagination.  
* Idempotency for sensitive transactions.  
* Consistent error responses.  
* Audit logging for sensitive operations.

# **8\. Security, Privacy and Regulatory Requirements**

HealthNear will handle sensitive personal and health-related information. Privacy and security must therefore be included in the product architecture from the beginning.

**Security requirements:**

* Encryption in transit and at rest.  
* Secure password hashing.  
* Multi-factor authentication for privileged accounts.  
* Role-based access control.  
* Protected medical document storage.  
* Short-lived consultation access credentials.  
* Secure API authentication.  
* Rate limiting.  
* Audit logs.  
* Backup and recovery.  
* Security monitoring.  
* Vulnerability testing.

**Privacy requirements:**

* Clear privacy notices.  
* Appropriate legal basis for processing.  
* Purpose-specific consent where required.  
* Data minimisation.  
* User data access and correction processes.  
* Data retention policies.  
* Secure third-party integrations.  
* Privacy impact assessment where required.  
* Data breach response procedures.

**Nigerian regulatory considerations:**

The product and its operating model must be reviewed against applicable requirements, including:

* Nigeria Data Protection Act 2023 and relevant NDPC guidance.  
* Applicable National Telemedicine Guidelines.  
* Medical and Dental Council of Nigeria professional requirements.  
* Pharmacy Council of Nigeria requirements where pharmacy services extend beyond directory discovery.  
* Relevant facility licensing and professional regulations.

HealthNear must obtain appropriate legal and clinical review before activating regulated services. Facility categories must have verification requirements appropriate to their specific activities.

# **9\. User Roles and Access Control**

| User Role | Access |
| ----- | ----- |
| Patient | Own profile, appointments and authorised medical records |
| Doctor | Assigned patient consultations and authorised clinical records |
| Facility Representative | Own facility profile, services and subscription |
| Support Agent | Limited operational support information |
| Verification Officer | Submitted professional and facility documents |
| Finance Administrator | Transactions, commissions and payouts |
| Super Administrator | Platform configuration and administrative oversight |

Access to clinical information must be restricted to authorised care-related purposes. Exceptional access must require a recorded reason and appropriate review.

# **10\. Non-Functional Requirements**

| Requirement | Target |
| ----- | ----- |
| Platform availability | 99.9% target |
| Standard API response | P95 under 500ms for internal operations |
| Nearby search response | P95 under 3 seconds |
| Transport security | TLS 1.2 or higher |
| Data protection | Encryption at rest |
| Scalability | Support growth in users and facilities |
| Accessibility | WCAG 2.2 AA target |
| Browser support | Current major browsers |
| Mobile performance | Optimised for supported devices |
| Low-bandwidth support | Adaptive media and reduced data usage |
| Recovery | Defined backup, RPO and RTO targets |

# **11\. Product Backlog and Development Epics**

The following epics will guide implementation.

| Epic | Scope | Priority |
| ----- | ----- | ----- |
| EPIC 01 | Infrastructure and project foundation | P0 |
| EPIC 02 | Authentication and access control | P0 |
| EPIC 03 | Patient applications | P0 |
| EPIC 04 | Geolocation and facility discovery | P0 |
| EPIC 05 | Facility onboarding and management | P0 |
| EPIC 06 | Doctor registration and verification | P0 |
| EPIC 07 | Appointment and booking management | P0 |
| EPIC 08 | Telemedicine | P0 |
| EPIC 09 | Clinical documentation | P0 |
| EPIC 10 | Payments and commissions | P0 |
| EPIC 11 | Facility subscriptions | P0 |
| EPIC 12 | Super admin dashboard | P0 |
| EPIC 13 | Notifications | P0 |
| EPIC 14 | Public landing page | P0 |
| EPIC 15 | QA, security and release | P0 |

P0 represents functionality required for the initial production launch. Advanced analytics, promotional features and additional integrations can be delivered in subsequent releases.

## **11.1 Sample User Stories**

**HN-001: Patient Registration**

As a patient, I want to create an account so that I can access HealthNear services.

Acceptance criteria:

* The patient can register with the required details.  
* The system validates submitted information.  
* OTP verification is completed.  
* Duplicate accounts are handled appropriately.  
* Successful registration creates a patient profile.

**HN-002: Nearby Facility Discovery**

As a patient, I want to find healthcare facilities near my location so that I can identify accessible healthcare services.

Acceptance criteria:

* The system requests location permission.  
* The patient can manually enter a location.  
* Nearby facilities are returned using location data.  
* Results can be filtered by category.  
* Distance and available travel estimates are displayed accurately.  
* The system handles unavailable routing information.

**HN-003: Doctor Booking**

As a patient, I want to book an available doctor so that I can receive medical consultation.

Acceptance criteria:

* The patient can view doctor availability.  
* Only valid available slots can be selected.  
* Double booking is prevented.  
* Payment is verified before final confirmation where prepayment is required.  
* Appointment confirmation is generated.

**HN-004: Doctor Verification**

As an administrator, I want to review submitted doctor credentials so that only appropriately verified professionals can provide consultations.

Acceptance criteria:

* Submitted credentials are accessible to authorised reviewers.  
* Verification status can be updated.  
* Approval and rejection decisions are recorded.  
* Expired credentials can trigger review or restriction.  
* Unverified doctors cannot accept consultations.

**HN-005: Facility Subscription**

As a facility representative, I want to subscribe to a HealthNear plan so that I can access the features available under that plan.

Acceptance criteria:

* Available plans are displayed.  
* The facility can initiate payment.  
* Payment is verified server-side.  
* Subscription status is updated.  
* Expired subscriptions trigger applicable restrictions.  
* Subscription records are available to administrators.

# **12\. Product Roadmap and Delivery Plan**

The initial implementation is proposed as a 16-week delivery programme, subject to team capacity, technical discovery and regulatory readiness.

| Phase | Timeline | Key Deliverables |
| ----- | ----- | ----- |
| Sprint 0 | Weeks 1–2 | Discovery, architecture, UX and infrastructure |
| Sprint 1 | Weeks 3–4 | Authentication, profiles and database |
| Sprint 2 | Weeks 5–6 | Facility onboarding and doctor verification |
| Sprint 3 | Weeks 7–8 | Geolocation and facility discovery |
| Sprint 4 | Weeks 9–10 | Doctor directory and appointment booking |
| Sprint 5 | Weeks 11–12 | Telemedicine and clinical documentation |
| Sprint 6 | Weeks 13–14 | Payments, subscriptions, admin and landing page |
| Sprint 7 | Weeks 15–16 | QA, security, UAT and pilot release |

The six interfaces should be designed and developed as part of the same product ecosystem. Delivery can be parallelised across teams, but core dependencies must be respected.

# **13\. Quality Assurance and Testing**

The QA team should validate the following critical scenarios before launch:

1. Patient registration and OTP verification.  
2. Doctor registration and credential verification.  
3. Facility registration and approval.  
4. GPS permission denial and manual location selection.  
5. Nearby facility search.  
6. Facility category filtering.  
7. Walking and driving travel estimates.  
8. Suspended facility exclusion.  
9. Doctor availability.  
10. Appointment booking.  
11. Double-booking prevention.  
12. Payment failure.  
13. Duplicate payment webhook handling.  
14. Consultation connection and recovery.  
15. Consultation completion.  
16. Clinical record access permissions.  
17. Subscription activation and expiry.  
18. Refund and payout processing.  
19. Patient access restrictions.  
20. Administrative audit logging.

**Release acceptance criteria:**

* All P0 requirements pass testing.  
* No unresolved critical security vulnerabilities.  
* Payment and settlement workflows are validated.  
* Clinical access controls are verified.  
* Doctor and facility verification workflows are operational.  
* UAT sign-off is obtained.  
* Monitoring, backup and incident response procedures are ready.  
* Clinical and regulatory approvals required for launch are obtained.

# **14\. Analytics and Product Performance**

The primary product success metric will be:

**Monthly Completed Care Connections**

This metric should distinguish between completed telemedicine consultations and other eligible healthcare-service connections.

Supporting metrics include:

* Monthly active patients.  
* New patient registrations.  
* Verified doctors.  
* Verified facilities.  
* Search-to-booking conversion.  
* Appointment completion rate.  
* Consultation completion rate.  
* Payment success rate.  
* Facility subscription conversion.  
* Revenue per completed consultation.  
* Patient satisfaction.  
* Repeat consultation rate.

Analytics must not collect identifiable health information unnecessarily. Sensitive clinical details should not be sent to ordinary product analytics tools.

# **15\. Future Product Enhancements**

Following successful launch and validation, HealthNear can expand into:

* AI-assisted healthcare search.  
* Intelligent doctor recommendations.  
* Doctor-reviewed AI consultation documentation.  
* Advanced facility performance analytics.  
* Home healthcare discovery.  
* Laboratory and diagnostic integrations.  
* Corporate healthcare services.  
* Multi-branch facility management.  
* Healthcare interoperability.  
* Geographic healthcare coverage analysis.

Any AI functionality that influences clinical decisions must be designed with appropriate clinical oversight, validation and regulatory review.

# **16\. Key Product Risks and Dependencies**

| Risk | Product Response |
| ----- | ----- |
| Inaccurate facility locations | Coordinate validation and reporting |
| Unverified healthcare professionals | Mandatory credential verification |
| Poor internet connectivity | Low-bandwidth optimisation and recovery |
| Payment disputes | Server-side verification and reconciliation |
| Double booking | Slot reservation and transactional controls |
| Patient data exposure | Strict access controls and encryption |
| Inaccurate facility information | Regular verification and update processes |
| Regulatory non-compliance | Clinical and legal review before activation |
| Low provider adoption | Simplified onboarding and facility value proposition |
| High operating costs | Phased infrastructure and vendor evaluation |

# **17\. Product Management Responsibilities**

The Product Manager will be responsible for:

* Defining product vision and strategy.  
* Translating business objectives into product requirements.  
* Managing the product backlog.  
* Prioritising features based on business value and user needs.  
* Coordinating UI/UX design.  
* Working with engineering on technical feasibility.  
* Defining acceptance criteria.  
* Coordinating QA and UAT.  
* Managing stakeholder expectations.  
* Monitoring product performance.  
* Managing release readiness.  
* Maintaining product documentation.

Clinical, legal, regulatory and security decisions must receive appropriate review and sign-off from qualified professionals.

# **18\. Final Product Deliverables**

The following deliverables will guide the product through design, development and launch:

1. Approved Product Requirements Document.  
2. Product strategy and roadmap.  
3. Functional requirements specification.  
4. Technical architecture and API specification.  
5. Database design.  
6. Screen-by-screen UI/UX specification.  
7. Developer-ready product backlog.  
8. QA test plan.  
9. Security and privacy requirements.  
10. Clinical and regulatory governance plan.  
11. UAT and release acceptance checklist.  
12. Product analytics and reporting framework.

# **19\. Conclusion**

HealthNear is intended to become a unified healthcare discovery and telemedicine platform that improves access to healthcare services across Nigeria.

The initial product will focus on three major capabilities:

1. **Healthcare Discovery:** Helping patients locate relevant healthcare facilities and professionals.  
2. **Telemedicine:** Enabling patients to consult verified doctors remotely.  
3. **Healthcare Network Management:** Providing doctors, facilities and administrators with the tools required to manage their activities on the platform.

The immediate development priority is to establish a secure and reliable foundation, deliver the six product interfaces, implement the core patient and provider journeys, and validate the platform through an initial Lagos and Abuja pilot.

The product should be built with scalability, privacy, regulatory compliance and operational reliability as foundational requirements rather than post-launch additions.

**Prepared by: Product Management**  
**Product: HealthNear**  
**Document: Comprehensive Product Requirements & Implementation Specification**

This is the consolidated product document and the baseline for development. The next step is to translate its requirements into detailed Figma screens, API contracts and sprint-ready Jira tickets.

