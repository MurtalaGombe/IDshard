;; IDShard Identity Registry Contract
;; Central registry for managing verified identities

;; Traits
(use-trait identity-token-trait .identity-token.identity-token-trait)

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_TOKEN (err u101))
(define-constant ERR_ALREADY_REGISTERED (err u102))

;; Data Variables
(define-data-var registry-nonce uint u0)

;; Data Maps
(define-map registered-identities
  { user: principal }
  {
    token-id: uint,
    attributes: (list 10 (tuple (key (string-ascii 32)) (value (buff 32)))),
    reputation-score: uint,
    registered-at: uint
  }
)

(define-map attributes-index
  { attribute-key: (string-ascii 32), attribute-value: (buff 32) }
  (list 100 principal)
)

;; Public Functions

(define-public (register-identity (token-id uint) (attributes (list 10 (tuple (key (string-ascii 32)) (value (buff 32))))) (token-contract <identity-token-trait>))
  (let (
    (user tx-sender)
    (token-data (unwrap! (contract-call? token-contract get-token token-id) ERR_INVALID_TOKEN))
  )
    (asserts! (is-eq (get owner token-data) user) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? registered-identities { user: user })) ERR_ALREADY_REGISTERED)
    
    (map-set registered-identities
      { user: user }
      {
        token-id: token-id,
        attributes: attributes,
        reputation-score: u0,
        registered-at: block-height
      }
    )
    
    (fold add-attribute-index attributes (ok true))
    (ok true)
  )
)

(define-public (batch-register (registrations (list 10 (tuple (user principal) (token-id uint) (attributes (list 10 (tuple (key (string-ascii 32)) (value (buff 32)))))))) (token-contract <identity-token-trait>))
  (fold process-batch-register registrations (ok u0) token-contract)
)

;; Private Functions
(define-private (add-attribute-index (attr (tuple (key (string-ascii 32)) (value (buff 32)))) (prev (response bool uint)))
  (let (
    (key (get key attr))
    (value (get value attr))
    (current-list (default-to (list) (map-get? attributes-index { attribute-key: key, attribute-value: value })))
  )
    (map-set attributes-index
      { attribute-key: key, attribute-value: value }
      (unwrap! (as-max-len? (append current-list tx-sender) u100) prev)
    )
    prev
  )
)

(define-private (process-batch-register (reg (tuple (user principal) (token-id uint) (attributes (list 10 (tuple (key (string-ascii 32)) (value (buff 32)))))))) (count-res (response uint uint)) (token-contract <identity-token-trait>))
  (let (
    (count (unwrap! count-res ERR_UNAUTHORIZED))
    (res (register-identity (get token-id reg) (get attributes reg) token-contract))
  )
    (if (is-ok res)
      (ok (+ count u1))
      count-res
    )
  )
)

;; Read-only Functions
(define-read-only (get-registered-identity (user principal))
  (map-get? registered-identities { user: user })
)

(define-read-only (get-users-by-attribute (key (string-ascii 32)) (value (buff 32)))
  (map-get? attributes-index { attribute-key: key, attribute-value: value })
)

(define-read-only (has-attribute (user principal) (key (string-ascii 32)) (value (buff 32)))
  (match (map-get? registered-identities { user: user })
    data (is-some (index-of? (get attributes data) (tuple (key key) (value value))))
    false
  )
)