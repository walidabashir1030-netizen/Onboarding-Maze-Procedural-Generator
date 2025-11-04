;; doc-portal-multiverse
;; Spawns 7 conflicting setup guides
;; A documentation system where truth is subjective and confusion is guaranteed

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-version (err u203))
(define-constant err-max-versions-reached (err u204))
(define-constant err-invalid-input (err u205))

;; Maximum number of conflicting guides
(define-constant max-documentation-versions u7)

;; Documentation categories
(define-constant category-setup u1)
(define-constant category-authentication u2)
(define-constant category-deployment u3)
(define-constant category-troubleshooting u4)
(define-constant category-api-reference u5)
(define-constant category-best-practices u6)
(define-constant category-advanced u7)

;; Data Variables
(define-data-var documentation-counter uint u0)
(define-data-var admin principal contract-owner)
(define-data-var total-versions uint u0)
(define-data-var active-version uint u1)

;; Data Maps
(define-map documentation
    uint
    {
        title: (string-ascii 128),
        content: (string-utf8 2048),
        category: uint,
        version: uint,
        author: principal,
        created-at: uint,
        last-updated: uint,
        is-conflicting: bool,
        conflict-with: (optional uint)
    }
)

(define-map documentation-metadata
    uint
    {
        views: uint,
        helpful-votes: uint,
        confusing-votes: uint,
        is-deprecated: bool
    }
)

(define-map version-index
    uint
    (list 50 uint)
)

(define-map category-docs
    uint
    (list 20 uint)
)

(define-map user-contributions
    principal
    {
        total-docs: uint,
        total-edits: uint,
        reputation: uint
    }
)

;; Private Functions

(define-private (is-admin (caller principal))
    (is-eq caller (var-get admin))
)

(define-private (is-valid-category (cat uint))
    (and (>= cat category-setup) (<= cat category-advanced))
)

(define-private (increment-user-contribution (user principal))
    (let (
        (current-stats (default-to 
            {total-docs: u0, total-edits: u0, reputation: u0}
            (map-get? user-contributions user)
        ))
    )
    (map-set user-contributions user {
        total-docs: (+ (get total-docs current-stats) u1),
        total-edits: (get total-edits current-stats),
        reputation: (+ (get reputation current-stats) u10)
    })
    (ok true)
    )
)

(define-private (add-to-category (category uint) (doc-id uint))
    (let (
        (current-docs (default-to (list) (map-get? category-docs category)))
    )
    (ok (map-set category-docs category (unwrap-panic (as-max-len? (append current-docs doc-id) u20))))
    )
)

(define-private (add-to-version-index (version uint) (doc-id uint))
    (let (
        (current-docs (default-to (list) (map-get? version-index version)))
    )
    (ok (map-set version-index version (unwrap-panic (as-max-len? (append current-docs doc-id) u50))))
    )
)

;; Public Functions

(define-public (create-documentation 
    (title (string-ascii 128))
    (content (string-utf8 2048))
    (category uint)
    (version uint)
    (is-conflicting bool)
    (conflict-with (optional uint))
)
    (let (
        (doc-id (+ (var-get documentation-counter) u1))
        (current-total (var-get total-versions))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len content) u0) err-invalid-input)
    (asserts! (is-valid-category category) err-invalid-version)
    (asserts! (<= current-total max-documentation-versions) err-max-versions-reached)
    
    (map-set documentation doc-id {
        title: title,
        content: content,
        category: category,
        version: version,
        author: tx-sender,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        is-conflicting: is-conflicting,
        conflict-with: conflict-with
    })
    
    (map-set documentation-metadata doc-id {
        views: u0,
        helpful-votes: u0,
        confusing-votes: u0,
        is-deprecated: false
    })
    
    (unwrap-panic (add-to-category category doc-id))
    (unwrap-panic (add-to-version-index version doc-id))
    (unwrap-panic (increment-user-contribution tx-sender))
    
    (var-set documentation-counter doc-id)
    (var-set total-versions (+ current-total u1))
    
    (ok doc-id)
    )
)

(define-public (update-documentation
    (doc-id uint)
    (new-content (string-utf8 2048))
)
    (let (
        (doc (unwrap! (map-get? documentation doc-id) err-not-found))
        (user-stats (default-to 
            {total-docs: u0, total-edits: u0, reputation: u0}
            (map-get? user-contributions tx-sender)
        ))
    )
    (asserts! (is-eq (get author doc) tx-sender) err-owner-only)
    (asserts! (> (len new-content) u0) err-invalid-input)
    
    (map-set documentation doc-id (merge doc {
        content: new-content,
        last-updated: stacks-block-height
    }))
    
    (map-set user-contributions tx-sender {
        total-docs: (get total-docs user-stats),
        total-edits: (+ (get total-edits user-stats) u1),
        reputation: (+ (get reputation user-stats) u5)
    })
    
    (ok true)
    )
)

(define-public (vote-helpful (doc-id uint))
    (let (
        (metadata (unwrap! (map-get? documentation-metadata doc-id) err-not-found))
    )
    (map-set documentation-metadata doc-id (merge metadata {
        helpful-votes: (+ (get helpful-votes metadata) u1)
    }))
    (ok true)
    )
)

(define-public (vote-confusing (doc-id uint))
    (let (
        (metadata (unwrap! (map-get? documentation-metadata doc-id) err-not-found))
    )
    (map-set documentation-metadata doc-id (merge metadata {
        confusing-votes: (+ (get confusing-votes metadata) u1)
    }))
    (ok true)
    )
)

(define-public (deprecate-documentation (doc-id uint))
    (let (
        (doc (unwrap! (map-get? documentation doc-id) err-not-found))
        (metadata (unwrap! (map-get? documentation-metadata doc-id) err-not-found))
    )
    (asserts! (or (is-admin tx-sender) (is-eq (get author doc) tx-sender)) err-owner-only)
    
    (map-set documentation-metadata doc-id (merge metadata {
        is-deprecated: true
    }))
    (ok true)
    )
)

(define-public (set-active-version (version uint))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (<= version max-documentation-versions) err-invalid-version)
        (var-set active-version version)
        (ok true)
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

(define-read-only (get-documentation (doc-id uint))
    (ok (map-get? documentation doc-id))
)

(define-read-only (get-documentation-metadata (doc-id uint))
    (ok (map-get? documentation-metadata doc-id))
)

(define-read-only (get-documentation-by-category (category uint))
    (ok (map-get? category-docs category))
)

(define-read-only (get-documentation-by-version (version uint))
    (ok (map-get? version-index version))
)

(define-read-only (get-user-stats (user principal))
    (ok (map-get? user-contributions user))
)

(define-read-only (get-total-versions)
    (ok (var-get total-versions))
)

(define-read-only (get-active-version)
    (ok (var-get active-version))
)

(define-read-only (get-documentation-counter)
    (ok (var-get documentation-counter))
)

(define-read-only (get-admin)
    (ok (var-get admin))
)

(define-read-only (is-documentation-deprecated (doc-id uint))
    (match (map-get? documentation-metadata doc-id)
        metadata (ok (get is-deprecated metadata))
        err-not-found
    )
)

(define-read-only (get-documentation-full-details (doc-id uint))
    (let (
        (doc (map-get? documentation doc-id))
        (metadata (map-get? documentation-metadata doc-id))
    )
    (ok {
        documentation: doc,
        metadata: metadata
    })
    )
)

