
;; title: manufacturing-process
;; version: 1.0.0
;; summary: IP registry smart contract for industrial manufacturing process and technique protection
;; description: This contract enables companies and individuals to register, manage, and protect
;;              their manufacturing processes and techniques as intellectual property on the blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var process-id-nonce uint u0)

;; data maps
;;

;; Map to store manufacturing process details
(define-map manufacturing-processes
    { process-id: uint }
    {
        owner: principal,
        process-name: (string-ascii 100),
        description: (string-utf8 500),
        technique-hash: (buff 32),
        registered-at: uint,
        is-active: bool,
        license-fee: uint
    }
)

;; Map to track process ownership
(define-map owner-processes
    { owner: principal, process-id: uint }
    { exists: bool }
)

;; Map to store license grants
(define-map process-licenses
    { process-id: uint, licensee: principal }
    {
        granted-at: uint,
        expires-at: uint,
        is-active: bool
    }
)

;; Map to count processes per owner
(define-map owner-process-count
    { owner: principal }
    { count: uint }
)

;; public functions
;;

;; Register a new manufacturing process
(define-public (register-process
    (process-name (string-ascii 100))
    (description (string-utf8 500))
    (technique-hash (buff 32))
    (license-fee uint))
    (let
        (
            (new-process-id (+ (var-get process-id-nonce) u1))
            (current-count (default-to u0 (get count (map-get? owner-process-count { owner: tx-sender }))))
        )
        ;; Validate inputs
        (asserts! (> (len process-name) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)

        ;; Store the process details
        (map-set manufacturing-processes
            { process-id: new-process-id }
            {
                owner: tx-sender,
                process-name: process-name,
                description: description,
                technique-hash: technique-hash,
                registered-at: block-height,
                is-active: true,
                license-fee: license-fee
            }
        )

        ;; Track ownership
        (map-set owner-processes
            { owner: tx-sender, process-id: new-process-id }
            { exists: true }
        )

        ;; Update owner process count
        (map-set owner-process-count
            { owner: tx-sender }
            { count: (+ current-count u1) }
        )

        ;; Increment nonce
        (var-set process-id-nonce new-process-id)

        (ok new-process-id)
    )
)

;; Update process details (owner only)
(define-public (update-process
    (process-id uint)
    (new-description (string-utf8 500))
    (new-license-fee uint))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)
        (asserts! (> (len new-description) u0) err-invalid-input)

        ;; Update process
        (map-set manufacturing-processes
            { process-id: process-id }
            (merge process {
                description: new-description,
                license-fee: new-license-fee
            })
        )

        (ok true)
    )
)

;; Deactivate a process (owner only)
(define-public (deactivate-process (process-id uint))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)

        ;; Deactivate process
        (map-set manufacturing-processes
            { process-id: process-id }
            (merge process { is-active: false })
        )

        (ok true)
    )
)

;; Reactivate a process (owner only)
(define-public (reactivate-process (process-id uint))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)

        ;; Reactivate process
        (map-set manufacturing-processes
            { process-id: process-id }
            (merge process { is-active: true })
        )

        (ok true)
    )
)

;; Grant a license to use a manufacturing process
(define-public (grant-license
    (process-id uint)
    (licensee principal)
    (duration uint))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
            (license-fee (get license-fee process))
        )
        ;; Check ownership and process is active
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)
        (asserts! (get is-active process) err-invalid-input)
        (asserts! (> duration u0) err-invalid-input)

        ;; Create license
        (map-set process-licenses
            { process-id: process-id, licensee: licensee }
            {
                granted-at: block-height,
                expires-at: (+ block-height duration),
                is-active: true
            }
        )

        (ok true)
    )
)

;; Revoke a license (owner only)
(define-public (revoke-license
    (process-id uint)
    (licensee principal))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
            (license (unwrap! (map-get? process-licenses { process-id: process-id, licensee: licensee }) err-not-found))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)

        ;; Revoke license
        (map-set process-licenses
            { process-id: process-id, licensee: licensee }
            (merge license { is-active: false })
        )

        (ok true)
    )
)

;; Transfer process ownership
(define-public (transfer-ownership
    (process-id uint)
    (new-owner principal))
    (let
        (
            (process (unwrap! (map-get? manufacturing-processes { process-id: process-id }) err-not-found))
            (current-owner-count (default-to u0 (get count (map-get? owner-process-count { owner: tx-sender }))))
            (new-owner-count (default-to u0 (get count (map-get? owner-process-count { owner: new-owner }))))
        )
        ;; Check ownership
        (asserts! (is-eq tx-sender (get owner process)) err-unauthorized)
        (asserts! (not (is-eq tx-sender new-owner)) err-invalid-input)

        ;; Update process owner
        (map-set manufacturing-processes
            { process-id: process-id }
            (merge process { owner: new-owner })
        )

        ;; Update old owner tracking
        (map-delete owner-processes { owner: tx-sender, process-id: process-id })
        (map-set owner-process-count
            { owner: tx-sender }
            { count: (- current-owner-count u1) }
        )

        ;; Update new owner tracking
        (map-set owner-processes
            { owner: new-owner, process-id: process-id }
            { exists: true }
        )
        (map-set owner-process-count
            { owner: new-owner }
            { count: (+ new-owner-count u1) }
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get process details
(define-read-only (get-process (process-id uint))
    (map-get? manufacturing-processes { process-id: process-id })
)

;; Get license details
(define-read-only (get-license (process-id uint) (licensee principal))
    (map-get? process-licenses { process-id: process-id, licensee: licensee })
)

;; Check if a license is valid
(define-read-only (is-license-valid (process-id uint) (licensee principal))
    (match (map-get? process-licenses { process-id: process-id, licensee: licensee })
        license (and
            (get is-active license)
            (< block-height (get expires-at license))
        )
        false
    )
)

;; Get owner's process count
(define-read-only (get-owner-process-count (owner principal))
    (default-to u0 (get count (map-get? owner-process-count { owner: owner })))
)

;; Check if user owns a specific process
(define-read-only (is-process-owner (process-id uint) (user principal))
    (match (map-get? manufacturing-processes { process-id: process-id })
        process (is-eq user (get owner process))
        false
    )
)

;; Get current process ID nonce
(define-read-only (get-process-id-nonce)
    (ok (var-get process-id-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

