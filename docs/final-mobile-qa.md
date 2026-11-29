# Final mobile QA

Tested revision: `ad123b5`. Devices: OPPO CPH1951 (Android 11, debug) and iPhone 15 Pro Max (iOS 26.5.2, signed release). Both used the same local demo backend and simulated payments.

## Results

- #192: PASS on both devices. The first assigned-seat scan admitted the ticket and displayed its seat. A duplicate was rejected with the same seat still visible. A general-admission ticket was admitted without a seat label.
- #198: order history displayed event names, ticket QR opened full-screen, and ticket PDF opening, event sharing, maps, and calendar export passed on both devices.
- #198: cross-device checks passed for user suspension, paid-sales suspension, the one-use promo limit, and reuse of the promo after cancelling an unpaid reservation.
- Local verification: 10 seat/check-in and campaign-limit integration tests passed on `ad123b5`.

## Open Android defect

From the public catalog, open **Impact Central 2026: The ABCD Way**. On Android, the Event details header appears above an empty body, blocking assigned-seat checkout. The local event detail API returned HTTP 200 during diagnosis. Markethon opened on Android, and Impact Central opened on iPhone.

## PR #207 regression on 29 November 2026

Tested commit: `6d333153983f68a366b93f9f455a08e35cc41f19`. The results above apply to `ad123b5`.

| Check | Evidence | Result |
| --- | --- | --- |
| Restore final demo data | Applied five PostgreSQL migrations to a fresh local database and imported 7 events, 16 tickets and 48 notifications. | PASS |
| Restored demo smoke | Verified the public catalog, Impact Central web details and seat data, scanner sign-in, assigned events, attendance statistics, and persistence of notification read state. | PASS |
| Email lifecycle | Registered a disposable user, followed local Mailpit verification, requested a password reset, rejected the old password and signed in with the replacement password. | PASS |
| HTTP authentication | 9 opt-in tests passed against the restored demo backend. | PASS |
| Static checks | Workspace lint and typecheck, plus Flutter analyze. | PASS |
| Browser E2E | 17 tests passed in local Chrome on a separate seeded database, including EN/RU/KK, role boundaries, free and paid checkout, declined and abandoned payment, and duplicate check-in. | PASS |
| Flutter automated tests | 48 tests passed, including event-detail layout, notification routing, API decoding, ticket grouping, scanner and localization. | PASS |
| Web and shared automated tests | 63 web tests and 7 shared tests passed. The main run skipped 9 HTTP-only tests, which passed in a separate run. Integration suites exercised authorization, seat contention and protected-seat deletion, payment failures and reservation expiry, refunds, promo limits, notifications and scanner behavior. | PASS for executed tests |

Physical-device targets are OPPO CPH1951 with Android 11 and iPhone 15 Pro Max with iOS 26.5.2. Both builds were installed and launched and point to the same restored demo backend.

- Android event details and ticket layout: PASS. Impact Central displayed its details and readable Standard/VIP prices and buttons. The earlier blank-screen defect did not reproduce on this device.
- Android assigned checkout and shared seat state: PASS. The app held VIP A5 for KZT 15,000. A second demo account requesting the same seat via the website API received HTTP 409 `SOLD_OUT`. After Android approved the simulated payment, the shared API marked the seat sold and returned a valid ticket for VIP A5.
- Android notification navigation: PASS. A payment confirmation opened the matching order, a support reply opened the matching case, and both notifications were recorded as read in the restored demo database.
- Physical scanner on Android and iPhone: PASS (tester-reported). The first assigned-seat scan admitted the ticket and displayed the seat, the duplicate was rejected with the same seat, and general admission was accepted without a seat label.
- iOS event details and ticket layout: PASS (tester-reported). Impact Central opened and both ticket types, prices and seat-selection buttons were readable. The earlier one-character wrapping did not reproduce.
- Android-to-iOS purchase synchronization: PASS (tester-reported). The valid VIP A5 ticket purchased on Android appeared on iPhone under the same account. The full-screen QR and PDF opened, and the order confirmation notification navigated to the matching KZT 15,000 order.
- Native event utilities: PASS on Android and iPhone (tester-reported). Event sharing, venue maps and calendar export/opening worked for Markethon 8.0.
- Scanner refund rejection and reversal: PASS on Android and iPhone (tester-reported). The refunded ticket was rejected without changing attendance. Reversal reduced the count by one, and rescanning the valid assigned ticket restored it.
- Organizer seat-map creation and synchronization: PASS (tester-reported). The QA seat added on Android appeared on iPhone after refresh. The sold VIP A5 seat had no delete control on iPhone. Deleting the free QA seat on iPhone was reflected on Android after refresh. Protection of held seats was verified in API integration tests.
- Catalog localization and price badges: PASS on Android and iPhone (tester-reported). EN, KK and RU labels switched correctly, and the Markethon price remained readable.
- Cross-device general-admission purchase and refund: PASS (tester-reported). A KZT 2,500 Markethon order placed on iPhone appeared on Android. After refunding on Android, the order appeared as refunded on iPhone and the ticket was no longer valid.
- Organizer event duplication and editing: PASS (tester-reported). A Markethon copy duplicated and renamed on Android appeared as a draft on iPhone. Publishing, unpublishing and cancelling the copy on iPhone produced the matching published, draft and cancelled statuses on Android.
- Scanner camera permissions: PASS on Android and iPhone (tester-reported). Both devices handled denied camera access, and the scanner opened after permission was restored.
- iPhone scanner connection recovery: PASS (tester-reported). Offline scanning did not admit the ticket. After Wi-Fi returned, the duplicate was rejected with the seat still visible. Android scanning resumed after USB forwarding was restored (tester-reported). The offline error screen on Android was not separately confirmed on this revision.
- Android organizer settings, assigned staff and reports: PASS (tester-reported). Profile and payout sections, the scanner assignment, and sales/attendance reports loaded. Staff edits were not part of this device check.
- Admin settings and activation review: PASS. All four settings loaded on iPhone (tester-reported). An initially empty activation queue was populated through the organizer API with a new draft and simulated fee payment. The local database confirmed that the review was recorded and identity verification was approved.
- Admin support on iPhone: PASS (tester-reported). A demo support conversation opened. The event-report queue had no records in this restored fixture.
- The evidence above covers specific workflows. Full web/mobile parity was not established. Android offline error presentation, staff assignment edits, and live handling of a report with data were not confirmed in the device run.

GitHub Actions on the tested revision passed in [web CI](https://github.com/biletflow/biletflow/actions/runs/46248244657) and [Flutter CI](https://github.com/biletflow/biletflow/actions/runs/46248244664).
