;; TrailQuest - Decentralized Hiking & Trail Discovery Platform
;; A blockchain-powered ecosystem for trail locations, expedition logs,
;; and outdoor enthusiast community incentives

;; Contract constants
(define-constant admin-address tx-sender)
(define-constant err-admin-access-required (err u100))
(define-constant err-resource-missing (err u101))
(define-constant err-duplicate-entry (err u102))
(define-constant err-permission-denied (err u103))
(define-constant err-validation-failed (err u104))

;; Token constants
(define-constant reward-token-name "TrailQuest Explorer Token")
(define-constant reward-token-symbol "TQE")
(define-constant reward-token-precision u6)
(define-constant max-token-circulation u39000000000) ;; 39k tokens with 6 decimals

;; Incentive amounts (in micro-tokens)
(define-constant expedition-log-bonus u1800000) ;; 1.8 TQE
(define-constant trail-discovery-bonus u2500000) ;; 2.5 TQE
(define-constant achievement-unlock-bonus u8900000) ;; 8.9 TQE

;; State variables
(define-data-var circulating-supply uint u0)
(define-data-var trail-counter uint u1)
(define-data-var expedition-counter uint u1)

;; Token holdings
(define-map user-balances principal uint)

;; Explorer profiles
(define-map explorer-accounts
  principal
  {
    display-name: (string-ascii 24),
    experience-tier: (string-ascii 12), ;; "novice", "intermediate", "advanced", "expert", "lifelong"
    trails-discovered: uint,
    locations-contributed: uint,
    expeditions-logged: uint,
    reputation-score: uint, ;; 1-5
    registration-height: uint
  }
)

;; Trail locations
(define-map trail-registry
  uint
  {
    trail-designation: (string-ascii 38),
    terrain-category: (string-ascii 16), ;; "forest", "wetland", "grassland", "urban", "coastal"
    geographic-data: (string-ascii 28),
    optimal-period: (string-ascii 8), ;; "spring", "summer", "fall", "winter"
    challenge-level: (string-ascii 8), ;; "easy", "moderate", "hard"
    amenities-info: (string-ascii 24),
    contributor: principal,
    expedition-tally: uint,
    community-score: uint
  }
)

;; Expedition records
(define-map expedition-logs
  uint
  {
    trail-reference: uint,
    explorer: principal,
    discovery-type: (string-ascii 32),
    quantity-observed: uint,
    activity-descriptor: (string-ascii 16), ;; "feeding", "nesting", "migrating", "singing"
    detailed-remarks: (string-ascii 120),
    timestamp-recorded: uint,
    verification-status: bool
  }
)

;; Trail feedback
(define-map trail-assessments
  { trail-reference: uint, assessor: principal }
  {
    quality-rating: uint, ;; 1-10
    written-feedback: (string-ascii 150),
    discoveries-made: uint,
    assessment-timestamp: uint,
    helpfulness-count: uint
  }
)

;; Explorer achievements
(define-map achievement-records
  { explorer: principal, achievement-key: (string-ascii 12) }
  {
    completion-timestamp: uint,
    discovery-total: uint
  }
)

;; Utility function to retrieve or initialize profile
(define-private (fetch-or-initialize-account (explorer principal))
  (match (map-get? explorer-accounts explorer)
    existing-profile existing-profile
    {
      display-name: "",
      experience-tier: "novice",
      trails-discovered: u0,
      locations-contributed: u0,
      expeditions-logged: u0,
      reputation-score: u1,
      registration-height: stacks-block-height
    }
  )
)

;; Token interface functions
(define-read-only (fetch-token-name)
  (ok reward-token-name)
)

(define-read-only (fetch-token-symbol)
  (ok reward-token-symbol)
)

(define-read-only (fetch-token-precision)
  (ok reward-token-precision)
)

(define-read-only (fetch-user-balance (account principal))
  (ok (default-to u0 (map-get? user-balances account)))
)

(define-private (distribute-tokens (beneficiary principal) (quantity uint))
  (let (
    (existing-balance (default-to u0 (map-get? user-balances beneficiary)))
    (updated-balance (+ existing-balance quantity))
    (updated-circulation (+ (var-get circulating-supply) quantity))
  )
    (asserts! (<= updated-circulation max-token-circulation) err-validation-failed)
    (map-set user-balances beneficiary updated-balance)
    (var-set circulating-supply updated-circulation)
    (ok quantity)
  )
)

;; Register new trail location
(define-public (register-trail-location (trail-designation (string-ascii 38)) (terrain-category (string-ascii 16)) (geographic-data (string-ascii 28)) (optimal-period (string-ascii 8)) (challenge-level (string-ascii 8)) (amenities-info (string-ascii 24)))
  (let (
    (trail-id (var-get trail-counter))
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (> (len trail-designation) u0) err-validation-failed)
    (asserts! (> (len terrain-category) u0) err-validation-failed)
    (asserts! (> (len geographic-data) u0) err-validation-failed)
    
    (map-set trail-registry trail-id {
      trail-designation: trail-designation,
      terrain-category: terrain-category,
      geographic-data: geographic-data,
      optimal-period: optimal-period,
      challenge-level: challenge-level,
      amenities-info: amenities-info,
      contributor: tx-sender,
      expedition-tally: u0,
      community-score: u0
    })
    
    ;; Update explorer profile
    (map-set explorer-accounts tx-sender
      (merge current-profile {locations-contributed: (+ (get locations-contributed current-profile) u1)})
    )
    
    ;; Distribute trail discovery tokens
    (try! (distribute-tokens tx-sender trail-discovery-bonus))
    
    (var-set trail-counter (+ trail-id u1))
    (print {event: "trail-location-registered", trail-id: trail-id, contributor: tx-sender})
    (ok trail-id)
  )
)

;; Record expedition entry
(define-public (record-expedition (trail-reference uint) (discovery-type (string-ascii 32)) (quantity-observed uint) (activity-descriptor (string-ascii 16)) (detailed-remarks (string-ascii 120)) (verification-status bool))
  (let (
    (expedition-id (var-get expedition-counter))
    (trail-data (unwrap! (map-get? trail-registry trail-reference) err-resource-missing))
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (> (len discovery-type) u0) err-validation-failed)
    (asserts! (> quantity-observed u0) err-validation-failed)
    
    (map-set expedition-logs expedition-id {
      trail-reference: trail-reference,
      explorer: tx-sender,
      discovery-type: discovery-type,
      quantity-observed: quantity-observed,
      activity-descriptor: activity-descriptor,
      detailed-remarks: detailed-remarks,
      timestamp-recorded: stacks-block-height,
      verification-status: verification-status
    })
    
    ;; Update trail expedition count
    (map-set trail-registry trail-reference
      (merge trail-data {expedition-tally: (+ (get expedition-tally trail-data) u1)})
    )
    
    ;; Update profile based on verification
    (if verification-status
      (begin
        (map-set explorer-accounts tx-sender
          (merge current-profile {
            trails-discovered: (+ (get trails-discovered current-profile) u1),
            expeditions-logged: (+ (get expeditions-logged current-profile) u1),
            reputation-score: (+ (get reputation-score current-profile) (/ quantity-observed u10))
          })
        )
        (try! (distribute-tokens tx-sender expedition-log-bonus))
        true
      )
      (begin
        (map-set explorer-accounts tx-sender
          (merge current-profile {expeditions-logged: (+ (get expeditions-logged current-profile) u1)})
        )
        (try! (distribute-tokens tx-sender (/ expedition-log-bonus u2)))
        true
      )
    )
    
    (var-set expedition-counter (+ expedition-id u1))
    (print {event: "expedition-recorded", expedition-id: expedition-id, trail-reference: trail-reference})
    (ok expedition-id)
  )
)

;; Submit trail assessment
(define-public (submit-trail-assessment (trail-reference uint) (quality-rating uint) (written-feedback (string-ascii 150)) (discoveries-made uint))
  (let (
    (trail-data (unwrap! (map-get? trail-registry trail-reference) err-resource-missing))
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (and (>= quality-rating u1) (<= quality-rating u10)) err-validation-failed)
    (asserts! (> (len written-feedback) u0) err-validation-failed)
    (asserts! (> discoveries-made u0) err-validation-failed)
    (asserts! (is-none (map-get? trail-assessments {trail-reference: trail-reference, assessor: tx-sender})) err-duplicate-entry)
    
    (map-set trail-assessments {trail-reference: trail-reference, assessor: tx-sender} {
      quality-rating: quality-rating,
      written-feedback: written-feedback,
      discoveries-made: discoveries-made,
      assessment-timestamp: stacks-block-height,
      helpfulness-count: u0
    })
    
    ;; Update trail community score (simplified calculation)
    (let (
      (existing-score (get community-score trail-data))
      (expedition-count (get expedition-tally trail-data))
      (calculated-score (if (> expedition-count u0)
                 (/ (+ (* existing-score expedition-count) quality-rating) (+ expedition-count u1))
                 quality-rating))
    )
      (map-set trail-registry trail-reference (merge trail-data {community-score: calculated-score}))
    )
    
    (print {event: "trail-assessment-submitted", trail-reference: trail-reference, assessor: tx-sender})
    (ok true)
  )
)

;; Mark assessment as helpful
(define-public (mark-assessment-helpful (trail-reference uint) (assessor principal))
  (let (
    (assessment-data (unwrap! (map-get? trail-assessments {trail-reference: trail-reference, assessor: assessor}) err-resource-missing))
  )
    (asserts! (not (is-eq tx-sender assessor)) err-permission-denied)
    
    (map-set trail-assessments {trail-reference: trail-reference, assessor: assessor}
      (merge assessment-data {helpfulness-count: (+ (get helpfulness-count assessment-data) u1)})
    )
    
    (print {event: "assessment-marked-helpful", trail-reference: trail-reference, assessor: assessor})
    (ok true)
  )
)

;; Modify experience tier
(define-public (modify-experience-tier (updated-tier (string-ascii 12)))
  (let (
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (> (len updated-tier) u0) err-validation-failed)
    
    (map-set explorer-accounts tx-sender (merge current-profile {experience-tier: updated-tier}))
    
    (print {event: "experience-tier-modified", explorer: tx-sender, tier: updated-tier})
    (ok true)
  )
)

;; Unlock achievement
(define-public (unlock-achievement (achievement-key (string-ascii 12)))
  (let (
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (is-none (map-get? achievement-records {explorer: tx-sender, achievement-key: achievement-key})) err-duplicate-entry)
    
    ;; Verify achievement eligibility
    (let (
      (eligibility-check
        (if (is-eq achievement-key "explorer-40") (>= (get trails-discovered current-profile) u40)
        (if (is-eq achievement-key "pathfinder-7") (>= (get locations-contributed current-profile) u7)
        false)))
    )
      (asserts! eligibility-check err-permission-denied)
      
      ;; Save achievement record
      (map-set achievement-records {explorer: tx-sender, achievement-key: achievement-key} {
        completion-timestamp: stacks-block-height,
        discovery-total: (get trails-discovered current-profile)
      })
      
      ;; Distribute achievement tokens
      (try! (distribute-tokens tx-sender achievement-unlock-bonus))
      
      (print {event: "achievement-unlocked", explorer: tx-sender, achievement: achievement-key})
      (ok true)
    )
  )
)

;; Modify display name
(define-public (modify-display-name (updated-name (string-ascii 24)))
  (let (
    (current-profile (fetch-or-initialize-account tx-sender))
  )
    (asserts! (> (len updated-name) u0) err-validation-failed)
    (map-set explorer-accounts tx-sender (merge current-profile {display-name: updated-name}))
    (print {event: "display-name-modified", explorer: tx-sender})
    (ok true)
  )
)

;; Query functions
(define-read-only (fetch-explorer-account (explorer principal))
  (map-get? explorer-accounts explorer)
)

(define-read-only (fetch-trail-location (trail-reference uint))
  (map-get? trail-registry trail-reference)
)

(define-read-only (fetch-expedition-log (expedition-id uint))
  (map-get? expedition-logs expedition-id)
)

(define-read-only (fetch-trail-assessment (trail-reference uint) (assessor principal))
  (map-get? trail-assessments {trail-reference: trail-reference, assessor: assessor})
)

(define-read-only (fetch-achievement-record (explorer principal) (achievement-key (string-ascii 12)))
  (map-get? achievement-records {explorer: explorer, achievement-key: achievement-key})
)