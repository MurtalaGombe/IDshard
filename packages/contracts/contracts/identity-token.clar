;; IDShard Identity Token Contract
;; Non-transferable (soulbound) token for verified identities

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_TOKEN_EXISTS (err u101))
(define-constant ERR_TOKEN_NOT_FOUND (err u102))
(define-constant ERR_INVALID_PROOF (err u103))

;; Data Variables
(define-data-var token-id-nonce uint u0)

;; Data Maps
(define-map identity-tokens
  { token-id: uint }
  {
    owner: principal,
    verification-hash: (buff 32),
    issued-at: uint,
    expires-at: (optional uint),
    revoked: bool,
    verification-level: uint
  }
)

(define-map user-tokens
  { user: principal }
  { token-id: uint }
)

;; Public Functions

;; Issue a new identity token
(define-public (issue-token 
  (recipient principal)
  (verification-hash (buff 32))
  (verification-level uint)
  (expires-at (optional uint))
)
  (let (
    (new-token-id (+ (var-get token-id-nonce) u1))
  )
    ;; Check if user already has a token
    (asserts! (is-none (map-get? user-tokens { user: recipient })) ERR_TOKEN_EXISTS)
    
    ;; Store token data
    (map-set identity-tokens
      { token-id: new-token-id }
      {
        owner: recipient,
        verification-hash: verification-hash,
        issued-at: block-height,
        expires-at: expires-at,
        revoked: false,
        verification-level: verification-level
      }
    )
    
    ;; Map user to token
    (map-set user-tokens
      { user: recipient }
      { token-id: new-token-id }
    )
    
    ;; Update nonce
    (var-set token-id-nonce new-token-id)
    
    (ok new-token-id)
  )
)

;; Revoke a token
(define-public (revoke-token (token-id uint))
  (let (
    (token-data (unwrap! (map-get? identity-tokens { token-id: token-id }) ERR_TOKEN_NOT_FOUND))
  )
    ;; Only contract owner can revoke tokens
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    ;; Mark token as revoked
    (map-set identity-tokens
      { token-id: token-id }
      (merge token-data { revoked: true })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get token by ID
(define-read-only (get-token (token-id uint))
  (map-get? identity-tokens { token-id: token-id })
)

;; Get user's token
(define-read-only (get-user-token (user principal))
  (match (map-get? user-tokens { user: user })
    user-token-data (map-get? identity-tokens { token-id: (get token-id user-token-data) })
    none
  )
)

;; Check if user has valid token
(define-read-only (has-valid-token (user principal))
  (match (get-user-token user)
    token-data 
      (and 
        (not (get revoked token-data))
        (match (get expires-at token-data)
          expiry (< block-height expiry)
          true
        )
      )
    false
  )
)

;; Get verification level
(define-read-only (get-verification-level (user principal))
  (match (get-user-token user)
    token-data 
      (if (has-valid-token user)
        (some (get verification-level token-data))
        none
      )
    none
  )
)