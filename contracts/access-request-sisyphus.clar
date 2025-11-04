;; access-request-sisyphus
;; Auto-expires approvals before they're granted
;; A Sisyphean task management system where success is always just out of reach

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-expired (err u103))
(define-constant err-not-approved (err u104))
(define-constant err-invalid-input (err u105))

;; Approval expires in 1 block (intentionally short)
(define-constant approval-lifetime u1)

;; Request statuses
(define-constant status-pending u0)
(define-constant status-approved u1)
(define-constant status-expired u2)
(define-constant status-denied u3)

;; Data Variables
(define-data-var request-counter uint u0)
(define-data-var admin principal contract-owner)
(define-data-var total-expired-approvals uint u0)
(define-data-var total-requests uint u0)

;; Data Maps
(define-map requests 
    uint 
    {
        requester: principal,
        resource-name: (string-ascii 64),
        status: uint,
        requested-at: uint,
        approved-at: (optional uint),
        expires-at: (optional uint),
        reason: (string-ascii 256)
    }
)

(define-map user-requests 
    principal 
    (list 100 uint)
)

(define-map admin-actions
    uint
    {
        admin: principal,
        action: (string-ascii 32),
        request-id: uint,
        timestamp: uint
    }
)

(define-data-var action-counter uint u0)

;; Private Functions

(define-private (is-admin (caller principal))
    (is-eq caller (var-get admin))
)

(define-private (calculate-expiry (approval-block uint))
    (+ approval-block approval-lifetime)
)

(define-private (is-approval-valid (request-id uint))
    (let (
        (request (unwrap! (map-get? requests request-id) false))
    )
    (and 
        (is-eq (get status request) status-approved)
        (match (get expires-at request)
            expiry (< stacks-block-height expiry)
            false
        )
    ))
)

(define-private (add-user-request (user principal) (request-id uint))
    (let (
        (current-requests (default-to (list) (map-get? user-requests user)))
    )
    (ok (map-set user-requests user (unwrap-panic (as-max-len? (append current-requests request-id) u100))))
    )
)

(define-private (log-admin-action (action-name (string-ascii 32)) (request-id uint))
    (let (
        (action-id (var-get action-counter))
    )
    (map-set admin-actions action-id {
        admin: tx-sender,
        action: action-name,
        request-id: request-id,
        timestamp: stacks-block-height
    })
    (var-set action-counter (+ action-id u1))
    (ok true)
    )
)

;; Public Functions

(define-public (submit-request (resource-name (string-ascii 64)) (reason (string-ascii 256)))
    (let (
        (request-id (+ (var-get request-counter) u1))
    )
    (asserts! (> (len resource-name) u0) err-invalid-input)
    (asserts! (> (len reason) u0) err-invalid-input)
    
    (map-set requests request-id {
        requester: tx-sender,
        resource-name: resource-name,
        status: status-pending,
        requested-at: stacks-block-height,
        approved-at: none,
        expires-at: none,
        reason: reason
    })
    
    (unwrap-panic (add-user-request tx-sender request-id))
    (var-set request-counter request-id)
    (var-set total-requests (+ (var-get total-requests) u1))
    
    (ok request-id)
    )
)

(define-public (approve-request (request-id uint))
    (let (
        (request (unwrap! (map-get? requests request-id) err-not-found))
        (expiry-block (calculate-expiry stacks-block-height))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (is-eq (get status request) status-pending) err-already-exists)
    
    (map-set requests request-id (merge request {
        status: status-approved,
        approved-at: (some stacks-block-height),
        expires-at: (some expiry-block)
    }))
    
    (unwrap-panic (log-admin-action "approve" request-id))
    
    (ok {
        message: "Approval granted but already expired",
        expires-at: expiry-block,
        current-block: stacks-block-height
    })
    )
)

(define-public (deny-request (request-id uint))
    (let (
        (request (unwrap! (map-get? requests request-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (is-eq (get status request) status-pending) err-already-exists)
    
    (map-set requests request-id (merge request {
        status: status-denied
    }))
    
    (unwrap-panic (log-admin-action "deny" request-id))
    (ok true)
    )
)

(define-public (check-approval-status (request-id uint))
    (let (
        (request (unwrap! (map-get? requests request-id) err-not-found))
    )
    (if (is-eq (get status request) status-approved)
        (if (is-approval-valid request-id)
            (ok {valid: true, status: "approved"})
            (begin
                (map-set requests request-id (merge request {status: status-expired}))
                (var-set total-expired-approvals (+ (var-get total-expired-approvals) u1))
                (ok {valid: false, status: "expired"})
            )
        )
        (ok {valid: false, status: "not-approved"})
    )
    )
)

(define-public (set-admin (new-admin principal))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (var-set admin new-admin)
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-request (request-id uint))
    (ok (map-get? requests request-id))
)

(define-read-only (get-user-requests (user principal))
    (ok (map-get? user-requests user))
)

(define-read-only (get-request-details (request-id uint))
    (map-get? requests request-id)
)

(define-read-only (get-admin)
    (ok (var-get admin))
)

(define-read-only (get-total-requests)
    (ok (var-get total-requests))
)

(define-read-only (get-total-expired-approvals)
    (ok (var-get total-expired-approvals))
)

(define-read-only (get-request-counter)
    (ok (var-get request-counter))
)

(define-read-only (get-admin-action (action-id uint))
    (ok (map-get? admin-actions action-id))
)

(define-read-only (is-request-approved (request-id uint))
    (match (map-get? requests request-id)
        request (ok (is-eq (get status request) status-approved))
        err-not-found
    )
)

(define-read-only (get-approval-expiry (request-id uint))
    (match (map-get? requests request-id)
        request (ok (get expires-at request))
        err-not-found
    )
)

