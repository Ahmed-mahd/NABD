# NABD Architecture Decisions

One place for every technical decision that affects more than one team member.

- **Accepted:** agreed by everyone it affects. Follow it.
- **Proposed:** waiting for the affected people to agree. Comment in the PR or team chat.
- To change an Accepted decision, add a new row that replaces it; don't edit history.

| ID | Decision | Why | Affects | Status | Date |
|---|---|---|---|---|---|
| D-001 | Flutter **3.50.1** stable (Dart 3.14.0) for both mobile apps | Same version avoids lockfile and generated-file conflicts | Ali, Fadi | Proposed | 2026-11-29 |
| D-002 | Patient app: `mobile/patient_app`, package `nabd_patient`, ID `com.nabd.patient`. Doctor app: `mobile/doctor_app`, package `nabd_doctor`, ID `com.nabd.doctor` | Consistent identities; IDs are hard to change after release | Ali, Fadi | Proposed | 2026-11-29 |
| D-003 | Riverpod for state management, go_router for navigation, in both apps | Shared patterns; easy to swap mock services for real ones | Ali, Fadi | Proposed | 2026-11-29 |
| D-004 | Apps never call AI services or model providers directly: App → backend → `ai_service` | No secrets in apps; single place for auth and safety checks (AI workstream proposal) | All | Proposed | 2026-11-29 |
| D-005 | No secrets and no real patient data in Git, ever | Repo visibility can change; Git history is permanent | All | Proposed | 2026-11-29 |
| D-006 | Work on feature branches; merge into `main` only through reviewed pull requests | `main` always works; every change gets a second pair of eyes | All | Proposed | 2026-11-29 |

## Open questions (need an owner and a decision)
1. Who owns the backend (auth, database, push notifications, video tokens)?
2. Firebase, FastAPI, or both? Which handles what?
3. Video provider (proposal: LiveKit or Jitsi) and who hosts it.
4. MVP vs Later screens: we need the "NABD – Dashboards & Screen Map" document.
5. What may the patient app show when the AI detects a red flag, before a doctor joins?
6. Repository visibility (private requested).