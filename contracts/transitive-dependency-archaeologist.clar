;; transitive-dependency-archaeologist
;; Discovers packages that depend on libraries older than the internet
;; An archaeological expedition into ancient dependency graphs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-year (err u203))
(define-constant err-expedition-not-active (err u204))
(define-constant err-insufficient-discoveries (err u205))
(define-constant err-badge-already-claimed (err u206))
(define-constant err-invalid-age (err u207))

;; Minimum year for valid packages (internet era)
(define-constant min-valid-year u1990)
(define-constant ancient-threshold u2000)
(define-constant badge-requirement u10)

;; Data Variables
(define-data-var total-expeditions uint u0)
(define-data-var total-artifacts uint u0)
(define-data-var total-archaeologists uint u0)
(define-data-var oldest-artifact-year uint u9999)

;; Data Maps
(define-map expeditions
  { expedition-id: uint }
  {
    archaeologist: principal,
    name: (string-ascii 100),
    start-block: uint,
    end-block: (optional uint),
    artifacts-discovered: uint,
    total-age-score: uint,
    is-active: bool,
    status: (string-ascii 20)
  }
)

(define-map artifacts
  { artifact-id: uint }
  {
    expedition-id: uint,
    package-name: (string-ascii 50),
    version: (string-ascii 20),
    release-year: uint,
    age-score: uint,
    dependency-count: uint,
    discoverer: principal,
    discovery-block: uint,
    is-ancient: bool
  }
)

(define-map archaeologist-records
  { archaeologist: principal }
  {
    total-expeditions: uint,
    total-artifacts: uint,
    oldest-found: uint,
    age-score-sum: uint,
    ancient-artifacts: uint,
    badges-earned: uint,
    reputation: uint
  }
)

(define-map expedition-artifacts
  { expedition-id: uint, artifact-index: uint }
  { artifact-id: uint }
)

(define-map badges-claimed
  { archaeologist: principal, tier: uint }
  { claimed: bool, block: uint }
)

(define-map dependency-graph
  { package-name: (string-ascii 50) }
  {
    oldest-version-year: uint,
    dependency-count: uint,
    times-discovered: uint
  }
)

;; Private Functions
(define-private (calculate-age-score (year uint))
  (if (< year ancient-threshold)
    (let ((age-diff (- ancient-threshold year)))
      (* age-diff u10))
    (- ancient-threshold year)
  )
)

(define-private (is-ancient (year uint))
  (< year ancient-threshold)
)

(define-private (calculate-reputation (artifact-count uint) (ancient-count uint))
  (+ artifact-count (* ancient-count u5))
)

;; Public Functions
(define-public (start-expedition (expedition-name (string-ascii 100)))
  (let (
    (expedition-id (+ (var-get total-expeditions) u1))
    (archaeologist tx-sender)
  )
    (var-set total-expeditions expedition-id)
    
    (map-set expeditions
      { expedition-id: expedition-id }
      {
        archaeologist: archaeologist,
        name: expedition-name,
        start-block: stacks-block-height,
        end-block: none,
        artifacts-discovered: u0,
        total-age-score: u0,
        is-active: true,
        status: "active"
      }
    )
    
    (match (map-get? archaeologist-records { archaeologist: archaeologist })
      record (map-set archaeologist-records
        { archaeologist: archaeologist }
        (merge record { total-expeditions: (+ (get total-expeditions record) u1) })
      )
      (begin
        (var-set total-archaeologists (+ (var-get total-archaeologists) u1))
        (map-set archaeologist-records
          { archaeologist: archaeologist }
          {
            total-expeditions: u1,
            total-artifacts: u0,
            oldest-found: u9999,
            age-score-sum: u0,
            ancient-artifacts: u0,
            badges-earned: u0,
            reputation: u0
          }
        )
      )
    )
    
    (ok expedition-id)
  )
)

(define-public (discover-artifact
  (expedition-id uint)
  (package-name (string-ascii 50))
  (version (string-ascii 20))
  (release-year uint)
  (dependency-count uint)
)
  (let (
    (expedition (unwrap! (map-get? expeditions { expedition-id: expedition-id }) err-not-found))
    (artifact-id (+ (var-get total-artifacts) u1))
    (archaeologist tx-sender)
    (age-score (calculate-age-score release-year))
    (ancient (is-ancient release-year))
  )
    (asserts! (get is-active expedition) err-expedition-not-active)
    (asserts! (is-eq (get archaeologist expedition) archaeologist) err-owner-only)
    (asserts! (and (>= release-year min-valid-year) (<= release-year u2024)) err-invalid-year)
    
    (var-set total-artifacts artifact-id)
    
    (if (< release-year (var-get oldest-artifact-year))
      (var-set oldest-artifact-year release-year)
      false
    )
    
    (map-set artifacts
      { artifact-id: artifact-id }
      {
        expedition-id: expedition-id,
        package-name: package-name,
        version: version,
        release-year: release-year,
        age-score: age-score,
        dependency-count: dependency-count,
        discoverer: archaeologist,
        discovery-block: stacks-block-height,
        is-ancient: ancient
      }
    )
    
    (map-set expedition-artifacts
      { expedition-id: expedition-id, artifact-index: (get artifacts-discovered expedition) }
      { artifact-id: artifact-id }
    )
    
    (map-set expeditions
      { expedition-id: expedition-id }
      (merge expedition {
        artifacts-discovered: (+ (get artifacts-discovered expedition) u1),
        total-age-score: (+ (get total-age-score expedition) age-score)
      })
    )
    
    (match (map-get? archaeologist-records { archaeologist: archaeologist })
      record
      (begin
        (map-set archaeologist-records
          { archaeologist: archaeologist }
          {
            total-expeditions: (get total-expeditions record),
            total-artifacts: (+ (get total-artifacts record) u1),
            oldest-found: (if (< release-year (get oldest-found record)) release-year (get oldest-found record)),
            age-score-sum: (+ (get age-score-sum record) age-score),
            ancient-artifacts: (if ancient (+ (get ancient-artifacts record) u1) (get ancient-artifacts record)),
            badges-earned: (get badges-earned record),
            reputation: (calculate-reputation (+ (get total-artifacts record) u1) 
                                             (if ancient (+ (get ancient-artifacts record) u1) (get ancient-artifacts record)))
          }
        )
        true
      )
      true
    )
    
    (match (map-get? dependency-graph { package-name: package-name })
      graph
      (map-set dependency-graph
        { package-name: package-name }
        {
          oldest-version-year: (if (< release-year (get oldest-version-year graph)) 
                                  release-year 
                                  (get oldest-version-year graph)),
          dependency-count: (+ (get dependency-count graph) dependency-count),
          times-discovered: (+ (get times-discovered graph) u1)
        }
      )
      (map-set dependency-graph
        { package-name: package-name }
        {
          oldest-version-year: release-year,
          dependency-count: dependency-count,
          times-discovered: u1
        }
      )
    )
    
    (ok artifact-id)
  )
)

(define-public (carbon-date-dependency (artifact-id uint))
  (let (
    (artifact (unwrap! (map-get? artifacts { artifact-id: artifact-id }) err-not-found))
  )
    (ok {
      release-year: (get release-year artifact),
      age-score: (get age-score artifact),
      is-ancient: (get is-ancient artifact),
      estimated-age: (- u2024 (get release-year artifact))
    })
  )
)

(define-public (end-expedition (expedition-id uint))
  (let (
    (expedition (unwrap! (map-get? expeditions { expedition-id: expedition-id }) err-not-found))
  )
    (asserts! (is-eq (get archaeologist expedition) tx-sender) err-owner-only)
    (asserts! (get is-active expedition) err-expedition-not-active)
    
    (map-set expeditions
      { expedition-id: expedition-id }
      (merge expedition {
        is-active: false,
        end-block: (some stacks-block-height),
        status: "completed"
      })
    )
    
    (ok true)
  )
)

(define-public (claim-archaeologist-badge (tier uint))
  (let (
    (archaeologist tx-sender)
    (record (unwrap! (map-get? archaeologist-records { archaeologist: archaeologist }) err-not-found))
    (required-artifacts (* tier badge-requirement))
  )
    (asserts! (>= (get total-artifacts record) required-artifacts) err-insufficient-discoveries)
    (asserts! (is-none (map-get? badges-claimed { archaeologist: archaeologist, tier: tier })) err-badge-already-claimed)
    
    (map-set badges-claimed
      { archaeologist: archaeologist, tier: tier }
      { claimed: true, block: stacks-block-height }
    )
    
    (map-set archaeologist-records
      { archaeologist: archaeologist }
      (merge record { badges-earned: (+ (get badges-earned record) u1) })
    )
    
    (ok tier)
  )
)

;; Read-only Functions
(define-read-only (get-expedition (expedition-id uint))
  (map-get? expeditions { expedition-id: expedition-id })
)

(define-read-only (get-artifact (artifact-id uint))
  (map-get? artifacts { artifact-id: artifact-id })
)

(define-read-only (get-archaeologist-record (archaeologist principal))
  (map-get? archaeologist-records { archaeologist: archaeologist })
)

(define-read-only (get-expedition-artifact (expedition-id uint) (artifact-index uint))
  (map-get? expedition-artifacts { expedition-id: expedition-id, artifact-index: artifact-index })
)

(define-read-only (get-package-info (package-name (string-ascii 50)))
  (map-get? dependency-graph { package-name: package-name })
)

(define-read-only (has-badge (archaeologist principal) (tier uint))
  (match (map-get? badges-claimed { archaeologist: archaeologist, tier: tier })
    badge (ok (get claimed badge))
    (ok false)
  )
)

(define-read-only (get-global-stats)
  (ok {
    total-expeditions: (var-get total-expeditions),
    total-artifacts: (var-get total-artifacts),
    total-archaeologists: (var-get total-archaeologists),
    oldest-artifact-year: (var-get oldest-artifact-year)
  })
)

(define-read-only (calculate-artifact-age (artifact-id uint))
  (match (map-get? artifacts { artifact-id: artifact-id })
    artifact (ok (- u2024 (get release-year artifact)))
    err-not-found
  )
)

(define-read-only (get-expedition-summary (expedition-id uint))
  (match (map-get? expeditions { expedition-id: expedition-id })
    expedition (ok {
      archaeologist: (get archaeologist expedition),
      artifacts-discovered: (get artifacts-discovered expedition),
      total-age-score: (get total-age-score expedition),
      is-active: (get is-active expedition)
    })
    err-not-found
  )
)

;; title: transitive-dependency-archaeologist
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

