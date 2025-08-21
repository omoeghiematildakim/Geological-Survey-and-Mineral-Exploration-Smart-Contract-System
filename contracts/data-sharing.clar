;; Data Sharing Management Contract
;; Enables secure data sharing between authorized parties

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-AGREEMENT-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-AGREEMENT-EXISTS (err u503))
(define-constant ERR-ACCESS-DENIED (err u504))

;; Data Variables
(define-data-var next-agreement-id uint u1)
(define-data-var next-access-log-id uint u1)

;; Data Maps
(define-map data-sharing-agreements
  { agreement-id: uint }
  {
    data-provider: principal,
    data-consumer: principal,
    data-type: (string-ascii 50),
    access-level: uint,
    revenue-share-percentage: uint,
    agreement-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    terms: (string-ascii 300)
  }
)

(define-map access-permissions
  { agreement-id: uint, data-id: uint }
  {
    permission-granted: bool,
    access-count: uint,
    last-accessed: uint,
    access-limit: uint
  }
)

(define-map access-logs
  { log-id: uint }
  {
    agreement-id: uint,
    data-id: uint,
    accessor: principal,
    access-timestamp: uint,
    access-type: (string-ascii 20),
    data-hash: (string-ascii 64)
  }
)

(define-map revenue-tracking
  { agreement-id: uint }
  {
    total-revenue: uint,
    provider-share: uint,
    platform-share: uint,
    last-payment: uint
  }
)

(define-map authorized-data-brokers
  { broker: principal }
  { authorized: bool, authorized-at: uint }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-broker (broker principal))
  (default-to false (get authorized (map-get? authorized-data-brokers { broker: broker })))
)

(define-private (has-data-access (agreement-id uint) (data-id uint))
  (match (map-get? access-permissions { agreement-id: agreement-id, data-id: data-id })
    permission (and
      (get permission-granted permission)
      (< (get access-count permission) (get access-limit permission))
    )
    false
  )
)

;; Public Functions
(define-public (authorize-data-broker (broker principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-data-brokers
      { broker: broker }
      { authorized: true, authorized-at: block-height }
    ))
  )
)

(define-public (create-data-sharing-agreement
  (data-consumer principal)
  (data-type (string-ascii 50))
  (access-level uint)
  (revenue-share-percentage uint)
  (validity-period uint)
  (terms (string-ascii 300))
)
  (let ((agreement-id (var-get next-agreement-id)))
    (asserts! (<= access-level u5) ERR-INVALID-INPUT)
    (asserts! (<= revenue-share-percentage u100) ERR-INVALID-INPUT)
    (asserts! (> validity-period u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? data-sharing-agreements { agreement-id: agreement-id })) ERR-AGREEMENT-EXISTS)

    (map-set data-sharing-agreements
      { agreement-id: agreement-id }
      {
        data-provider: tx-sender,
        data-consumer: data-consumer,
        data-type: data-type,
        access-level: access-level,
        revenue-share-percentage: revenue-share-percentage,
        agreement-date: block-height,
        expiry-date: (+ block-height validity-period),
        status: "active",
        terms: terms
      }
    )

    ;; Initialize revenue tracking
    (map-set revenue-tracking
      { agreement-id: agreement-id }
      {
        total-revenue: u0,
        provider-share: u0,
        platform-share: u0,
        last-payment: u0
      }
    )

    (var-set next-agreement-id (+ agreement-id u1))
    (ok agreement-id)
  )
)

(define-public (grant-data-access
  (agreement-id uint)
  (data-id uint)
  (access-limit uint)
)
  (let ((agreement (unwrap! (map-get? data-sharing-agreements { agreement-id: agreement-id }) ERR-AGREEMENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get data-provider agreement)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status agreement) "active") ERR-ACCESS-DENIED)
    (asserts! (> (get expiry-date agreement) block-height) ERR-ACCESS-DENIED)

    (ok (map-set access-permissions
      { agreement-id: agreement-id, data-id: data-id }
      {
        permission-granted: true,
        access-count: u0,
        last-accessed: u0,
        access-limit: access-limit
      }
    ))
  )
)

(define-public (access-shared-data
  (agreement-id uint)
  (data-id uint)
  (data-hash (string-ascii 64))
)
  (let ((agreement (unwrap! (map-get? data-sharing-agreements { agreement-id: agreement-id }) ERR-AGREEMENT-NOT-FOUND))
        (permission (unwrap! (map-get? access-permissions { agreement-id: agreement-id, data-id: data-id }) ERR-ACCESS-DENIED)))

    (asserts! (is-eq tx-sender (get data-consumer agreement)) ERR-NOT-AUTHORIZED)
    (asserts! (has-data-access agreement-id data-id) ERR-ACCESS-DENIED)
    (asserts! (> (get expiry-date agreement) block-height) ERR-ACCESS-DENIED)

    ;; Log the access
    (let ((log-id (var-get next-access-log-id)))
      (map-set access-logs
        { log-id: log-id }
        {
          agreement-id: agreement-id,
          data-id: data-id,
          accessor: tx-sender,
          access-timestamp: block-height,
          access-type: "data-access",
          data-hash: data-hash
        }
      )
      (var-set next-access-log-id (+ log-id u1))
    )

    ;; Update access count
    (ok (map-set access-permissions
      { agreement-id: agreement-id, data-id: data-id }
      (merge permission {
        access-count: (+ (get access-count permission) u1),
        last-accessed: block-height
      })
    ))
  )
)

(define-public (process-revenue-payment
  (agreement-id uint)
  (payment-amount uint)
)
  (let ((agreement (unwrap! (map-get? data-sharing-agreements { agreement-id: agreement-id }) ERR-AGREEMENT-NOT-FOUND))
        (revenue (unwrap! (map-get? revenue-tracking { agreement-id: agreement-id }) ERR-AGREEMENT-NOT-FOUND)))

    (asserts! (or (is-authorized-broker tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (> payment-amount u0) ERR-INVALID-INPUT)

    (let ((provider-payment (/ (* payment-amount (get revenue-share-percentage agreement)) u100))
          (platform-payment (- payment-amount provider-payment)))

      (ok (map-set revenue-tracking
        { agreement-id: agreement-id }
        {
          total-revenue: (+ (get total-revenue revenue) payment-amount),
          provider-share: (+ (get provider-share revenue) provider-payment),
          platform-share: (+ (get platform-share revenue) platform-payment),
          last-payment: block-height
        }
      ))
    )
  )
)

(define-public (revoke-data-access (agreement-id uint) (data-id uint))
  (let ((agreement (unwrap! (map-get? data-sharing-agreements { agreement-id: agreement-id }) ERR-AGREEMENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get data-provider agreement)) ERR-NOT-AUTHORIZED)

    (ok (map-set access-permissions
      { agreement-id: agreement-id, data-id: data-id }
      {
        permission-granted: false,
        access-count: u0,
        last-accessed: u0,
        access-limit: u0
      }
    ))
  )
)

;; Read-only Functions
(define-read-only (get-data-sharing-agreement (agreement-id uint))
  (map-get? data-sharing-agreements { agreement-id: agreement-id })
)

(define-read-only (get-access-permission (agreement-id uint) (data-id uint))
  (map-get? access-permissions { agreement-id: agreement-id, data-id: data-id })
)

(define-read-only (get-access-log (log-id uint))
  (map-get? access-logs { log-id: log-id })
)

(define-read-only (get-revenue-tracking (agreement-id uint))
  (map-get? revenue-tracking { agreement-id: agreement-id })
)

(define-read-only (is-broker-authorized (broker principal))
  (is-authorized-broker broker)
)

(define-read-only (can-access-data (agreement-id uint) (data-id uint))
  (has-data-access agreement-id data-id)
)

(define-read-only (get-next-agreement-id)
  (var-get next-agreement-id)
)
