;; title: NutraMint
;; version: 1.0.0
;; summary: Nutrition biotech protocol for minting synthetic assets tracking personalized diet technology
;; description: A Clarity smart contract for minting and managing synthetic nutrition assets based on
;; nutrigenomics data, diet technology, and health food innovation metrics

;; traits
;; (none for this version)

;; token definitions
(define-fungible-token nutramint-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-asset (err u102))
(define-constant err-asset-exists (err u103))
(define-constant err-asset-not-found (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-mint-disabled (err u107))

;; data vars
(define-data-var minting-enabled bool true)
(define-data-var asset-nonce uint u0)
(define-data-var total-assets-minted uint u0)

;; data maps
;; Store synthetic nutrition asset metadata
(define-map nutrition-assets
  { asset-id: uint }
  {
    owner: principal,
    asset-type: (string-ascii 50),
    nutrigenomic-score: uint,
    diet-tech-category: (string-ascii 50),
    health-innovation-index: uint,
    mint-timestamp: uint,
    active: bool
  }
)

;; Track user asset portfolios
(define-map user-portfolio
  { user: principal, asset-id: uint }
  { quantity: uint }
)

;; Store nutrigenomic profiles
(define-map nutrigenomic-profiles
  { user: principal }
  {
    genetic-markers: (string-ascii 100),
    metabolic-type: (string-ascii 30),
    dietary-sensitivity: uint,
    last-updated: uint
  }
)

;; Track health innovation metrics
(define-map innovation-metrics
  { metric-id: uint }
  {
    metric-name: (string-ascii 50),
    value: uint,
    timestamp: uint
  }
)

;; public functions

;; Mint a new synthetic nutrition asset
(define-public (mint-nutrition-asset
    (asset-type (string-ascii 50))
    (nutrigenomic-score uint)
    (diet-tech-category (string-ascii 50))
    (health-innovation-index uint))
  (let
    (
      (new-asset-id (+ (var-get asset-nonce) u1))
    )
    (asserts! (var-get minting-enabled) err-mint-disabled)
    (asserts! (> nutrigenomic-score u0) err-invalid-asset)
    (asserts! (> health-innovation-index u0) err-invalid-asset)

    ;; Create the nutrition asset
    (map-set nutrition-assets
      { asset-id: new-asset-id }
      {
        owner: tx-sender,
        asset-type: asset-type,
        nutrigenomic-score: nutrigenomic-score,
        diet-tech-category: diet-tech-category,
        health-innovation-index: health-innovation-index,
        mint-timestamp: stacks-block-height,
        active: true
      }
    )

    ;; Add to user portfolio
    (map-set user-portfolio
      { user: tx-sender, asset-id: new-asset-id }
      { quantity: u1 }
    )

    ;; Update counters
    (var-set asset-nonce new-asset-id)
    (var-set total-assets-minted (+ (var-get total-assets-minted) u1))

    (ok new-asset-id)
  )
)

;; Transfer nutrition asset to another user
(define-public (transfer-asset (asset-id uint) (recipient principal))
  (let
    (
      (asset-data (unwrap! (map-get? nutrition-assets { asset-id: asset-id }) err-asset-not-found))
      (sender-portfolio (default-to { quantity: u0 }
        (map-get? user-portfolio { user: tx-sender, asset-id: asset-id })))
    )
    (asserts! (is-eq (get owner asset-data) tx-sender) err-not-authorized)
    (asserts! (> (get quantity sender-portfolio) u0) err-insufficient-balance)

    ;; Update asset owner
    (map-set nutrition-assets
      { asset-id: asset-id }
      (merge asset-data { owner: recipient })
    )

    ;; Remove from sender portfolio
    (map-delete user-portfolio { user: tx-sender, asset-id: asset-id })

    ;; Add to recipient portfolio
    (map-set user-portfolio
      { user: recipient, asset-id: asset-id }
      { quantity: u1 }
    )

    (ok true)
  )
)

;; Register or update nutrigenomic profile
(define-public (update-nutrigenomic-profile
    (genetic-markers (string-ascii 100))
    (metabolic-type (string-ascii 30))
    (dietary-sensitivity uint))
  (begin
    (map-set nutrigenomic-profiles
      { user: tx-sender }
      {
        genetic-markers: genetic-markers,
        metabolic-type: metabolic-type,
        dietary-sensitivity: dietary-sensitivity,
        last-updated: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Record health innovation metric
(define-public (record-innovation-metric
    (metric-id uint)
    (metric-name (string-ascii 50))
    (value uint))
  (begin
    (map-set innovation-metrics
      { metric-id: metric-id }
      {
        metric-name: metric-name,
        value: value,
        timestamp: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Deactivate a nutrition asset
(define-public (deactivate-asset (asset-id uint))
  (let
    (
      (asset-data (unwrap! (map-get? nutrition-assets { asset-id: asset-id }) err-asset-not-found))
    )
    (asserts! (is-eq (get owner asset-data) tx-sender) err-not-authorized)

    (map-set nutrition-assets
      { asset-id: asset-id }
      (merge asset-data { active: false })
    )

    (ok true)
  )
)

;; Toggle minting (owner only)
(define-public (toggle-minting (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set minting-enabled enabled)
    (ok true)
  )
)

;; read only functions

;; Get nutrition asset details
(define-read-only (get-nutrition-asset (asset-id uint))
  (map-get? nutrition-assets { asset-id: asset-id })
)

;; Get user's nutrigenomic profile
(define-read-only (get-nutrigenomic-profile (user principal))
  (map-get? nutrigenomic-profiles { user: user })
)

;; Get user portfolio for specific asset
(define-read-only (get-user-asset-quantity (user principal) (asset-id uint))
  (default-to { quantity: u0 }
    (map-get? user-portfolio { user: user, asset-id: asset-id }))
)

;; Get innovation metric
(define-read-only (get-innovation-metric (metric-id uint))
  (map-get? innovation-metrics { metric-id: metric-id })
)

;; Get total assets minted
(define-read-only (get-total-assets-minted)
  (ok (var-get total-assets-minted))
)

;; Check if minting is enabled
(define-read-only (is-minting-enabled)
  (ok (var-get minting-enabled))
)

;; Get current asset nonce
(define-read-only (get-asset-nonce)
  (ok (var-get asset-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions

;; Calculate composite health score (for future use)
(define-private (calculate-health-score (nutrigenomic-score uint) (innovation-index uint))
  (/ (+ nutrigenomic-score innovation-index) u2)
)
