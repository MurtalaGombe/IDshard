;; IDShard Verification Oracle Contract
;; Handles off-chain verification integration and trusted attestations

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_VERIFIER (err u101))
(define-constant ERR_INSUFFICIENT_SIGNATURES (err u102))
(define-constant MIN_SIGNATURES u2)

;; Data Variables
(define-data-var verification-nonce uint u0)

;; Data Maps
(define-map trusted-verifiers principal bool)
(define-map verification-requests
  { request-id: uint }
  {
    user: principal,
    verification-type: (string-ascii 32),
    required-signatures: uint,
    signatures: (list 5 principal),
    status: (string-ascii 16), ;; pending, approved, rejected
    timestamp: uint
  }
)
(define-map verification-results
  { user: principal, verification-type: (string-ascii 32) }
  {
    result: (buff 32),
    attested-by: (list 5 principal),
    timestamp: uint
  }
)

;; Public Functions

(define-public (add-trusted-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set trusted-verifiers verifier true)
    (ok true)
  )
)

(define-public (remove-trusted-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-delete trusted-verifiers verifier)
    (ok true)
  )
)

(define-public (submit-verification-request (user principal) (verification-type (string-ascii 32)) (required-signatures uint))
  (let (
    (request-id (+ (var-get verification-nonce) u1))
  )
    (asserts! (>= required-signatures MIN_SIGNATURES) ERR_INSUFFICIENT_SIGNATURES)
    (map-set verification-requests
      { request-id: request-id }
      {
        user: user,
        verification-type: verification-type,
        required-signatures: required-signatures,
        signatures: (list ),
        status: "pending",
        timestamp: block-height
      }
    )
    (var-set verification-nonce request-id)
    (ok request-id)
  )
)

(define-public (sign-verification (request-id uint))
  (let (
    (request (unwrap! (map-get? verification-requests { request-id: request-id }) ERR_INVALID_VERIFIER))
    (verifier tx-sender)
  )
    (asserts! (default-to false (map-get? trusted-verifiers verifier)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status request) "pending") ERR_INVALID_VERIFIER)
    (let (
      (current-sigs (get signatures request))
      (new-sigs (unwrap! (as-max-len? (append current-sigs verifier) u5) ERR_UNAUTHORIZED))
    )
      (map-set verification-requests { request-id: request-id }
        (merge request { signatures: new-sigs })
      )
      (if (>= (len new-sigs) (get required-signatures request))
        (begin
          (map-set verification-requests { request-id: request-id }
            (merge request { status: "approved" })
          )
          (map-set verification-results
            { user: (get user request), verification-type: (get verification-type request) }
            {
              result: (sha256 (concat (get verification-type request) (principal-to-buff (get user request)))),
              attested-by: new-sigs,
              timestamp: block-height
            }
          )
          (ok "approved")
        )
        (ok "signed")
      )
    )
  )
)

;; Read-only Functions
(define-read-only (is-trusted-verifier (verifier principal))
  (default-to false (map-get? trusted-verifiers verifier))
)

(define-read-only (get-verification-result (user principal) (verification-type (string-ascii 32)))
  (map-get? verification-results { user: user, verification-type: verification-type })
)

(define-read-only (has-valid-verification (user principal) (verification-type (string-ascii 32)))
  (is-some (get-verification-result user verification-type))
)