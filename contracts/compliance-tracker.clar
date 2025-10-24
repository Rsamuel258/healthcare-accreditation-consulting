;; Healthcare Accreditation Compliance Tracker
;; Supports gap analysis, policy development, staff training, and survey preparation

(define-data-var admin principal tx-sender)
(define-data-var finding-counter uint u0)
(define-data-var policy-counter uint u0)
(define-data-var training-counter uint u0)

(define-map organizations
  { org-id: uint }
  {
    name: (string-ascii 100),
    accreditation-body: (string-ascii 100),
    active: bool
  }
)

(define-map findings
  { finding-id: uint }
  {
    org-id: uint,
    area: (string-ascii 100),
    severity: (string-ascii 20),
    description: (string-ascii 200),
    resolved: bool
  }
)

(define-map policies
  { policy-id: uint }
  {
    org-id: uint,
    title: (string-ascii 120),
    version: uint,
    effective-date: uint
  }
)

(define-map trainings
  { training-id: uint }
  {
    org-id: uint,
    topic: (string-ascii 120),
    date: uint,
    attendees: uint
  }
)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-EXISTS (err u102))

(define-public (register-org (org-id uint) (name (string-ascii 100)) (accreditation-body (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? organizations { org-id: org-id })) ERR-EXISTS)
    (ok (map-set organizations { org-id: org-id } { name: name, accreditation-body: accreditation-body, active: true }))
  )
)

(define-public (add-finding (org-id uint) (area (string-ascii 100)) (severity (string-ascii 20)) (description (string-ascii 200)))
  (let
    (
      (org (unwrap! (map-get? organizations { org-id: org-id }) ERR-NOT-FOUND))
      (finding-id (var-get finding-counter))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (asserts! (get active org) ERR-NOT-FOUND)
    (map-set findings { finding-id: finding-id } { org-id: org-id, area: area, severity: severity, description: description, resolved: false })
    (var-set finding-counter (+ finding-id u1))
    (ok finding-id)
  )
)

(define-public (resolve-finding (finding-id uint))
  (let
    (
      (finding (unwrap! (map-get? findings { finding-id: finding-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (map-set findings { finding-id: finding-id } (merge finding { resolved: true })))
  )
)

(define-public (publish-policy (org-id uint) (title (string-ascii 120)) (version uint) (effective-date uint))
  (let
    (
      (org (unwrap! (map-get? organizations { org-id: org-id }) ERR-NOT-FOUND))
      (policy-id (var-get policy-counter))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (asserts! (get active org) ERR-NOT-FOUND)
    (map-set policies { policy-id: policy-id } { org-id: org-id, title: title, version: version, effective-date: effective-date })
    (var-set policy-counter (+ policy-id u1))
    (ok policy-id)
  )
)

(define-public (record-training (org-id uint) (topic (string-ascii 120)) (date uint) (attendees uint))
  (let
    (
      (org (unwrap! (map-get? organizations { org-id: org-id }) ERR-NOT-FOUND))
      (training-id (var-get training-counter))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (asserts! (get active org) ERR-NOT-FOUND)
    (map-set trainings { training-id: training-id } { org-id: org-id, topic: topic, date: date, attendees: attendees })
    (var-set training-counter (+ training-id u1))
    (ok training-id)
  )
)

(define-public (deactivate-org (org-id uint))
  (let
    (
      (org (unwrap! (map-get? organizations { org-id: org-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (map-set organizations { org-id: org-id } (merge org { active: false })))
  )
)

(define-read-only (get-org (org-id uint)) (ok (map-get? organizations { org-id: org-id })))
(define-read-only (get-finding (finding-id uint)) (ok (map-get? findings { finding-id: finding-id })))
(define-read-only (get-policy (policy-id uint)) (ok (map-get? policies { policy-id: policy-id })))
(define-read-only (get-training (training-id uint)) (ok (map-get? trainings { training-id: training-id })))
(define-read-only (get-admin) (ok (var-get admin)))

