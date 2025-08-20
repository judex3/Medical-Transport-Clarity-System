;; Crew Certification Management Contract
;; Manages crew member profiles, certifications, and training records

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-CREW-NOT-FOUND (err u202))
(define-constant ERR-CERTIFICATION-EXISTS (err u203))
(define-constant ERR-CERTIFICATION-NOT-FOUND (err u204))

;; Certification type constants
(define-constant CERT-EMT-BASIC u1)
(define-constant CERT-EMT-INTERMEDIATE u2)
(define-constant CERT-PARAMEDIC u3)
(define-constant CERT-CRITICAL-CARE u4)
(define-constant CERT-FLIGHT-MEDIC u5)

;; Data Variables
(define-data-var next-crew-id uint u1)
(define-data-var total-crew-members uint u0)

;; Data Maps
(define-map crew-members principal {
  crew-id: uint,
  name: (string-ascii 100),
  employee-id: (string-ascii 20),
  hire-date: uint,
  status: (string-ascii 20),
  contact-info: (string-ascii 200),
  emergency-contact: (string-ascii 200)
})

(define-map certifications {crew: principal, cert-type: uint} {
  certification-number: (string-ascii 50),
  issued-date: uint,
  expiry-date: uint,
  issuing-authority: (string-ascii 100),
  status: (string-ascii 20)
})

(define-map training-records {crew: principal, training-id: uint} {
  training-type: (string-ascii 100),
  completion-date: uint,
  instructor: (string-ascii 100),
  score: uint,
  notes: (string-ascii 300)
})

(define-map authorized-admins principal bool)
(define-map authorized-instructors principal bool)
(define-map crew-training-count principal uint)

;; Authorization functions
(define-public (add-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-admins admin true))
  )
)

(define-public (add-instructor (instructor principal))
  (begin
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (map-get? authorized-admins tx-sender))) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-instructors instructor true))
  )
)

;; Crew management functions
(define-public (register-crew-member
  (crew principal)
  (name (string-ascii 100))
  (employee-id (string-ascii 20))
  (contact-info (string-ascii 200))
  (emergency-contact (string-ascii 200)))
  (let ((crew-id (var-get next-crew-id)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (map-get? authorized-admins tx-sender))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len employee-id) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? crew-members crew)) ERR-CERTIFICATION-EXISTS)

    (map-set crew-members crew {
      crew-id: crew-id,
      name: name,
      employee-id: employee-id,
      hire-date: block-height,
      status: "active",
      contact-info: contact-info,
      emergency-contact: emergency-contact
    })

    (map-set crew-training-count crew u0)
    (var-set next-crew-id (+ crew-id u1))
    (var-set total-crew-members (+ (var-get total-crew-members) u1))

    (print {event: "crew-registered", crew: crew, crew-id: crew-id})
    (ok crew-id)
  )
)

(define-public (add-certification
  (crew principal)
  (cert-type uint)
  (certification-number (string-ascii 50))
  (expiry-date uint)
  (issuing-authority (string-ascii 100)))
  (begin
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (map-get? authorized-admins tx-sender))) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? crew-members crew)) ERR-CREW-NOT-FOUND)
    (asserts! (and (>= cert-type CERT-EMT-BASIC) (<= cert-type CERT-FLIGHT-MEDIC)) ERR-INVALID-INPUT)
    (asserts! (> (len certification-number) u0) ERR-INVALID-INPUT)
    (asserts! (> expiry-date block-height) ERR-INVALID-INPUT)

    (map-set certifications {crew: crew, cert-type: cert-type} {
      certification-number: certification-number,
      issued-date: block-height,
      expiry-date: expiry-date,
      issuing-authority: issuing-authority,
      status: "active"
    })

    (print {event: "certification-added", crew: crew, cert-type: cert-type})
    (ok true)
  )
)

(define-public (add-training-record
  (crew principal)
  (training-type (string-ascii 100))
  (instructor (string-ascii 100))
  (score uint)
  (notes (string-ascii 300)))
  (let ((training-count (default-to u0 (map-get? crew-training-count crew)))
        (training-id (+ training-count u1)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (map-get? authorized-admins tx-sender))
                  (default-to false (map-get? authorized-instructors tx-sender))) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? crew-members crew)) ERR-CREW-NOT-FOUND)
    (asserts! (> (len training-type) u0) ERR-INVALID-INPUT)
    (asserts! (<= score u100) ERR-INVALID-INPUT)

    (map-set training-records {crew: crew, training-id: training-id} {
      training-type: training-type,
      completion-date: block-height,
      instructor: instructor,
      score: score,
      notes: notes
    })

    (map-set crew-training-count crew training-id)
    (print {event: "training-recorded", crew: crew, training-type: training-type, score: score})
    (ok training-id)
  )
)

(define-public (update-crew-status (crew principal) (new-status (string-ascii 20)))
  (let ((crew-info (unwrap! (map-get? crew-members crew) ERR-CREW-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (map-get? authorized-admins tx-sender))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (map-set crew-members crew (merge crew-info {status: new-status}))
    (print {event: "crew-status-updated", crew: crew, status: new-status})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-crew-member (crew principal))
  (map-get? crew-members crew)
)

(define-read-only (get-certification (crew principal) (cert-type uint))
  (map-get? certifications {crew: crew, cert-type: cert-type})
)

(define-read-only (get-training-record (crew principal) (training-id uint))
  (map-get? training-records {crew: crew, training-id: training-id})
)

(define-read-only (is-certification-valid (crew principal) (cert-type uint))
  (match (map-get? certifications {crew: crew, cert-type: cert-type})
    cert-info (and (is-eq (get status cert-info) "active")
                   (> (get expiry-date cert-info) block-height))
    false
  )
)

(define-read-only (get-crew-training-count (crew principal))
  (default-to u0 (map-get? crew-training-count crew))
)

(define-read-only (is-admin (user principal))
  (default-to false (map-get? authorized-admins user))
)

(define-read-only (is-instructor (user principal))
  (default-to false (map-get? authorized-instructors user))
)

(define-read-only (get-total-crew-members)
  (var-get total-crew-members)
)
