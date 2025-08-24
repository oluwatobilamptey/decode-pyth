;; decode-pyth-feeds.clar
;; Advanced price feed management and multi-asset price tracking
;; Provides mechanisms for updating and tracking multiple price feeds

(use-trait pyth-price-feed-trait .decode-pyth-core.price-feed-trait)

;; Error constants
(define-constant ERR-ASSET-NOT-CONFIGURED (err u200))
(define-constant ERR-FEED-UPDATE-FAILED (err u201))
(define-constant ERR-INVALID-FEED-CONFIGURATION (err u202))

;; Map to store multi-asset price feed configurations
(define-map multi-asset-feeds
  { feed-id: (string-ascii 50) }
  {
    assets: (list 10 principal),
    update-threshold: uint,
    last-aggregated-timestamp: uint
  }
)

;; Track price feed aggregation configs
(define-map feed-aggregation-configs
  { feed-id: (string-ascii 50) }
  {
    aggregation-type: (string-ascii 20),
    weighting-factor: uint
  }
)

;; Public functions

;; Create a new multi-asset price feed configuration
(define-public (create-multi-asset-feed
                 (feed-id (string-ascii 50))
                 (assets (list 10 principal))
                 (update-threshold uint))
  (begin
    (asserts! (> (len assets) u1) ERR-INVALID-FEED-CONFIGURATION)
    (map-set multi-asset-feeds 
      { feed-id: feed-id }
      {
        assets: assets,
        update-threshold: update-threshold,
        last-aggregated-timestamp: block-height
      }
    )
    (ok true)
  )
)

;; Aggregate prices for a multi-asset feed
(define-public (aggregate-feed-prices (feed-id (string-ascii 50)))
  (let 
    ((feed-config (unwrap! 
                    (map-get? multi-asset-feeds { feed-id: feed-id }) 
                    ERR-ASSET-NOT-CONFIGURED))
     (assets (get assets feed-config))
     (prices (try! (get-asset-prices assets))))
    (ok prices)
  )
)

;; Helper function to retrieve prices for multiple assets
(define-private (get-asset-prices (assets (list 10 principal)))
  (let ((retrieved-prices 
          (map get-single-asset-price assets)))
    (ok retrieved-prices)
  )
)

;; Retrieve price for a single asset
(define-private (get-single-asset-price (asset-id principal))
  (match (contract-call? .decode-pyth-core get-price asset-id)
    price-data (get price price-data)
    u0  ;; Return 0 if price retrieval fails
  )
)

;; Configure price feed aggregation strategy
(define-public (configure-feed-aggregation
                 (feed-id (string-ascii 50))
                 (aggregation-type (string-ascii 20))
                 (weighting-factor uint))
  (begin
    (map-set feed-aggregation-configs
      { feed-id: feed-id }
      {
        aggregation-type: aggregation-type,
        weighting-factor: weighting-factor
      }
    )
    (ok true)
  )
)