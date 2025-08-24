;; decode-pyth-utils.clar
;; Utility functions and helpers for Pyth price feed interactions
;; Provides price transformation, error handling, and security checks

;; Error constants
(define-constant ERR-PRICE-CONVERSION-FAILED (err u300))
(define-constant ERR-INVALID-PRECISION (err u301))
(define-constant ERR-CIRCUIT-BREAKER-ACTIVE (err u302))

;; Circuit breaker configuration
(define-data-var circuit-breaker-active bool false)
(define-data-var volatility-threshold uint u10)  ;; 10% max volatility

;; Price transformation map
(define-map price-transformations
  { from-asset: principal, to-asset: principal }
  {
    conversion-rate: uint,
    last-updated: uint
  }
)

;; Utility functions for price manipulation

;; Convert price between assets with specified precision
(define-public (convert-price
                 (from-asset principal)
                 (to-asset principal)
                 (amount uint)
                 (precision uint))
  (let 
    ((conversion-rate 
      (unwrap! 
        (get-conversion-rate from-asset to-asset) 
        ERR-PRICE-CONVERSION-FAILED))
     (converted-price 
      (/ (* amount conversion-rate) (pow u10 precision))))
    (ok converted-price)
  )
)

;; Retrieve conversion rate between assets
(define-private (get-conversion-rate 
                  (from-asset principal)
                  (to-asset principal))
  (match (map-get? price-transformations 
           { from-asset: from-asset, to-asset: to-asset })
    rate-data (some (get conversion-rate rate-data))
    none
  )
)

;; Update conversion rate for asset pair
(define-public (update-conversion-rate
                 (from-asset principal)
                 (to-asset principal)
                 (rate uint))
  (begin
    (map-set price-transformations
      { from-asset: from-asset, to-asset: to-asset }
      {
        conversion-rate: rate,
        last-updated: block-height
      }
    )
    (ok true)
  )
)

;; Volatility circuit breaker
(define-public (check-price-volatility
                 (asset-id principal)
                 (current-price uint)
                 (previous-price uint))
  (let 
    ((price-change-percent 
      (/ (* (abs (- current-price previous-price)) u100) previous-price)))
    (if (> price-change-percent (var-get volatility-threshold))
        (begin
          (var-set circuit-breaker-active true)
          (err ERR-CIRCUIT-BREAKER-ACTIVE)
        )
        (ok true)
    )
  )
)

;; Reset circuit breaker
(define-public (reset-circuit-breaker)
  (begin
    (var-set circuit-breaker-active false)
    (ok true)
  )
)

;; Configure volatility threshold
(define-public (set-volatility-threshold (threshold uint))
  (begin
    (var-set volatility-threshold threshold)
    (ok true)
  )
)