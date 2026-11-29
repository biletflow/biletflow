# Final mobile QA

Tested revision: `ad123b5`. Devices: OPPO CPH1951 (Android 11, debug) and iPhone 15 Pro Max (iOS 26.5.2, signed release). Both used the same local demo backend and simulated payments.

## Results

- #192: PASS on both devices. The first assigned-seat scan admitted the ticket and displayed its seat. A duplicate was rejected with the same seat still visible. A general-admission ticket was admitted without a seat label.
- #198: order history displayed event names, ticket QR opened full-screen, and ticket PDF opening, event sharing, maps, and calendar export passed on both devices.
- #198: cross-device checks passed for user suspension, paid-sales suspension, the one-use promo limit, and reuse of the promo after cancelling an unpaid reservation.
- Local verification: 10 seat/check-in and campaign-limit integration tests passed on `ad123b5`.

## Open Android defect

From the public catalog, open **Impact Central 2026: The ABCD Way**. On Android, the Event details header appears above an empty body, blocking assigned-seat checkout. The local event detail API returned HTTP 200 during diagnosis. Markethon opened on Android, and Impact Central opened on iPhone.
