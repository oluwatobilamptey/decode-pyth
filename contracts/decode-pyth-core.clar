;; decode-pyth-core.clar
;; Core contract for managing Pyth Network price feeds on the Stacks blockchain
;; Provides fundamental price data retrieval and validation mechanisms

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PRICE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-PRICE (err u102))
(define-constant ERR-PRICE-STALE (err u103))
(define-constant ERR-UNAUTHORIZED-UPDATE (err u104))
(define-constant ERR-INVALID-CONFIDENCE (err u105))

;; Data space definitions

;; Map to store price feed details
(define-map price-feeds
  { asset-id: principal }
  {
    price: uint,
    confidence: uint,
    last-updated-timestamp: uint,
    decimal-places: uint,
    admin: principal
  }
)

;; Map to track price feed permissions
(define-map price-feed-admins
  { asset-id: principal }
  { allowed-updaters: (list 20 principal) }
)

;; Counter for tracking unique price feed configurations
(define-data-var total-price-feeds uint u0)

;; Private functions

;; Validate price data before update
(define-private (validate-price-update 
                  (asset-id principal)
                  (new-price uint)
                  (new-confidence uint)
                  (current-timestamp uint))
  (let ((feed (unwrap! (map-get? price-feeds { asset-id: asset-id }) false)))
    (and 
      (> new-price u0)
      (< new-confidence (get-max-confidence))
      (> current-timestamp (get last-updated-timestamp feed))
    )
  )
)

;; Determine maximum allowed confidence level
(define-private (get-max-confidence)
  (/ (* (var-get total-price-feeds) u1000) u100)
)

;; Read-only functions

;; Get current price for a specific asset
(define-read-only (get-price (asset-id principal))
  (match (map-get? price-feeds { asset-id: asset-id })
    price-data (ok {
      price: (get price price-data),
      timestamp: (get last-updated-timestamp price-data),
      confidence: (get confidence price-data)
    })
    (err ERR-PRICE-NOT-FOUND)
  )
)

;; Public functions

;; Register a new price feed configuration
(define-public (register-price-feed 
                 (asset-id principal)
                 (initial-price uint)
                 (initial-confidence uint)
                 (decimal-places uint))
  (begin
    (asserts! (is-eq tx-sender contract-caller) ERR-NOT-AUTHORIZED)
    (map-set price-feeds 
      { asset-id: asset-id }
      {
        price: initial-price,
        confidence: initial-confidence,
        last-updated-timestamp: block-height,
        decimal-places: decimal-places,
        admin: tx-sender
      }
    )
    (var-set total-price-feeds (+ (var-get total-price-feeds) u1))
    (ok true)
  )
)