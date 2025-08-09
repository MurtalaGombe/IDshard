(define-trait identity-token-trait
  ((get-token (uint) (response (tuple (owner principal) (verification-hash (buff 32)) (issued-at uint) (expires-at (optional uint)) (revoked bool) (verification-level uint)) uint))))

(contract-call? .identity-registry register-identity u1 (list (tuple (key "age") (value 0x18)) (tuple (key "citizen") (value 0x555341))) 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token)

(begin
  (unwrap! (contract-call? .identity-registry get-registered-identity tx-sender) (err u500))
  (ok true)
)

(define-public (test-batch-register)
  (contract-call? .identity-registry batch-register
    (list 
      (tuple (user tx-sender) (token-id u1) (attributes (list (tuple (key "age") (value 0x18)))))
      (tuple (user 'ST2CY5V39E7MX456FDACXY3G9H1ANXLKLH566PNN) (token-id u2) (attributes (list (tuple (key "age") (value 0x21)))))
    )
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token
  )
)

(define-public (test-get-users-by-attribute)
  (contract-call? .identity-registry get-users-by-attribute "age" 0x18)
)

(define-public (test-has-attribute)
  (contract-call? .identity-registry has-attribute tx-sender "age" 0x18)
)

;; Edge case tests
(define-public (test-register-invalid-token)
  (contract-call? .identity-registry register-identity u999 (list) 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token)
)

(define-public (test-register-already-registered)
  (begin
    (try! (contract-call? .identity-registry register-identity u3 (list) 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token))
    (contract-call? .identity-registry register-identity u3 (list) 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token)
  )
)

;; Integration test with token contract
(define-public (test-full-registration-flow)
  (let ((token-id (unwrap! (contract-call? .identity-token issue-token tx-sender (sha256 "verification-data") u2 none) (err u600))))
    (contract-call? .identity-registry register-identity token-id (list (tuple (key "kyc-level") (value 0x02))) 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token)
  )
)