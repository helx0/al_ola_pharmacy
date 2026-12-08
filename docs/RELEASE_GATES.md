# Release gates

Working branch: develop. Main is preserved until validated.

- Fix shared header and onboarding overflow; independently test every route at 390x884, then 320 and 430 widths and large text.
- Bundle licensed IBM Plex Arabic fonts and validated pharmacy catalog photography; compare each native screenshot with reference/screens. Preserve steel blue #1C6090, deep #004A75, ice #E8F2FF and coral #FF7A59. Do not invent medicine ratings, availability or ETAs.
- Production gate: no fixed OTP, demo orders or simulated clinical approvals in production. Require configured authentication, account isolation, server-validated checkout, private prescription storage, role-based staff review and real stock.
- Device testing for notifications, camera, file selection, background lifecycle, accessibility and offline recovery. Android/iOS signing, privacy disclosures, store review and pharmacy licensing must be confirmed by the owner.
- No credentials or customer data in this public repository. Backend provisioning and payment provider credentials must be supplied through secure service configuration, never committed.

The initial fixes are not proof of a successful build; verify GitHub Actions before merging.
