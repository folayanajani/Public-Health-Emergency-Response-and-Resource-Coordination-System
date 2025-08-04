;; Disease Outbreak Tracking Contract
;; Monitors the spread of infectious diseases and identifies hotspots

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-OUTBREAK-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))

;; Data Variables
(define-data-var next-outbreak-id uint u1)
(define-data-var emergency-coordinator principal CONTRACT-OWNER)

;; Data Maps
(define-map outbreaks
  { outbreak-id: uint }
  {
    disease-name: (string-ascii 50),
    location: (string-ascii 100),
    case-count: uint,
    severity-level: uint,
    status: (string-ascii 20),
    reported-by: principal,
    reported-at: uint,
    last-updated: uint
  }
)

(define-map outbreak-updates
  { outbreak-id: uint, update-id: uint }
  {
    new-cases: uint,
    total-cases: uint,
    updated-by: principal,
    updated-at: uint,
    notes: (string-ascii 200)
  }
)

(define-map authorized-reporters principal bool)

(define-map location-hotspots
  { location: (string-ascii 100) }
  {
    active-outbreaks: uint,
    total-cases: uint,
    risk-level: uint,
    last-updated: uint
  }
)

;; Authorization Functions
(define-public (set-emergency-coordinator (new-coordinator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get emergency-coordinator)) ERR-NOT-AUTHORIZED)
    (var-set emergency-coordinator new-coordinator)
    (ok true)
  )
)

(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get emergency-coordinator)) ERR-NOT-AUTHORIZED)
    (map-set authorized-reporters reporter true)
    (ok true)
  )
)

(define-public (revoke-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get emergency-coordinator)) ERR-NOT-AUTHORIZED)
    (map-delete authorized-reporters reporter)
    (ok true)
  )
)

;; Core Functions
(define-public (report-outbreak (disease-name (string-ascii 50)) (location (string-ascii 100)) (initial-cases uint) (severity-level uint))
  (let
    (
      (outbreak-id (var-get next-outbreak-id))
      (current-block-height block-height)
    )
    (asserts! (or (is-eq tx-sender (var-get emergency-coordinator)) (default-to false (map-get? authorized-reporters tx-sender))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len disease-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= severity-level u1) (<= severity-level u5)) ERR-INVALID-INPUT)

    (map-set outbreaks
      { outbreak-id: outbreak-id }
      {
        disease-name: disease-name,
        location: location,
        case-count: initial-cases,
        severity-level: severity-level,
        status: "active",
        reported-by: tx-sender,
        reported-at: current-block-height,
        last-updated: current-block-height
      }
    )

    (update-location-hotspot location initial-cases)
    (var-set next-outbreak-id (+ outbreak-id u1))
    (ok outbreak-id)
  )
)

(define-public (update-outbreak-cases (outbreak-id uint) (new-cases uint) (notes (string-ascii 200)))
  (let
    (
      (outbreak (unwrap! (map-get? outbreaks { outbreak-id: outbreak-id }) ERR-OUTBREAK-NOT-FOUND))
      (current-cases (get case-count outbreak))
      (total-cases (+ current-cases new-cases))
      (current-block-height block-height)
    )
    (asserts! (or (is-eq tx-sender (var-get emergency-coordinator)) (default-to false (map-get? authorized-reporters tx-sender))) ERR-NOT-AUTHORIZED)

    (map-set outbreaks
      { outbreak-id: outbreak-id }
      (merge outbreak {
        case-count: total-cases,
        last-updated: current-block-height
      })
    )

    (map-set outbreak-updates
      { outbreak-id: outbreak-id, update-id: current-block-height }
      {
        new-cases: new-cases,
        total-cases: total-cases,
        updated-by: tx-sender,
        updated-at: current-block-height,
        notes: notes
      }
    )

    (update-location-hotspot (get location outbreak) new-cases)
    (ok total-cases)
  )
)

(define-public (update-outbreak-status (outbreak-id uint) (new-status (string-ascii 20)))
  (let
    (
      (outbreak (unwrap! (map-get? outbreaks { outbreak-id: outbreak-id }) ERR-OUTBREAK-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (var-get emergency-coordinator)) (default-to false (map-get? authorized-reporters tx-sender))) ERR-NOT-AUTHORIZED)

    (map-set outbreaks
      { outbreak-id: outbreak-id }
      (merge outbreak {
        status: new-status,
        last-updated: block-height
      })
    )
    (ok true)
  )
)

;; Helper Functions
(define-private (update-location-hotspot (location (string-ascii 100)) (additional-cases uint))
  (let
    (
      (current-hotspot (default-to
        { active-outbreaks: u0, total-cases: u0, risk-level: u1, last-updated: u0 }
        (map-get? location-hotspots { location: location })
      ))
      (new-total-cases (+ (get total-cases current-hotspot) additional-cases))
      (new-risk-level (calculate-risk-level new-total-cases))
    )
    (map-set location-hotspots
      { location: location }
      {
        active-outbreaks: (+ (get active-outbreaks current-hotspot) u1),
        total-cases: new-total-cases,
        risk-level: new-risk-level,
        last-updated: block-height
      }
    )
  )
)

(define-private (calculate-risk-level (total-cases uint))
  (if (< total-cases u10)
    u1
    (if (< total-cases u50)
      u2
      (if (< total-cases u100)
        u3
        (if (< total-cases u500)
          u4
          u5
        )
      )
    )
  )
)

;; Read-only Functions
(define-read-only (get-outbreak (outbreak-id uint))
  (map-get? outbreaks { outbreak-id: outbreak-id })
)

(define-read-only (get-location-hotspot (location (string-ascii 100)))
  (map-get? location-hotspots { location: location })
)

(define-read-only (get-outbreak-update (outbreak-id uint) (update-id uint))
  (map-get? outbreak-updates { outbreak-id: outbreak-id, update-id: update-id })
)

(define-read-only (is-authorized-reporter (reporter principal))
  (default-to false (map-get? authorized-reporters reporter))
)

(define-read-only (get-next-outbreak-id)
  (var-get next-outbreak-id)
)

(define-read-only (get-emergency-coordinator)
  (var-get emergency-coordinator)
)
