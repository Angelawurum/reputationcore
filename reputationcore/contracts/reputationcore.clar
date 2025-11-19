;; ReputationCore - Advanced On-Chain Identity & Reputation System
;; A production-ready platform for verifiable credentials and reputation building

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-unauthorized (err u302))
(define-constant err-already-exists (err u303))
(define-constant err-invalid-input (err u304))
(define-constant err-expired (err u305))
(define-constant err-not-verified (err u306))
(define-constant err-insufficient-reputation (err u307))
(define-constant err-self-endorsement (err u308))
(define-constant err-already-endorsed (err u309))
(define-constant err-invalid-issuer (err u310))
(define-constant err-contract-paused (err u311))
(define-constant err-credential-revoked (err u312))
(define-constant err-invalid-score (err u313))

;; Credential Types
(define-constant type-skill u1)
(define-constant type-achievement u2)
(define-constant type-certification u3)
(define-constant type-contribution u4)
(define-constant type-participation u5)

;; Reputation Tiers
(define-constant tier-bronze u1)
(define-constant tier-silver u2)
(define-constant tier-gold u3)
(define-constant tier-platinum u4)
(define-constant tier-diamond u5)

;; Reputation Thresholds
(define-constant bronze-threshold u100)
(define-constant silver-threshold u500)
(define-constant gold-threshold u1500)
(define-constant platinum-threshold u5000)
(define-constant diamond-threshold u15000)

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var credential-counter uint u0)
(define-data-var endorsement-counter uint u0)
(define-data-var total-profiles uint u0)

;; Data Maps

;; User Profiles
(define-map user-profiles
    { user: principal }
    {
        reputation-score: uint,
        total-endorsements: uint,
        total-credentials: uint,
        tier: uint,
        verified: bool,
        created-at: uint,
        last-updated: uint
    }
)

;; Credentials
(define-map credentials
    { credential-id: uint }
    {
        holder: principal,
        issuer: principal,
        credential-type: uint,
        title: (string-ascii 128),
        description: (string-ascii 512),
        metadata-uri: (optional (string-ascii 256)),
        issued-at: uint,
        expires-at: (optional uint),
        revoked: bool,
        verification-count: uint
    }
)

;; Endorsements
(define-map endorsements
    { endorsement-id: uint }
    {
        endorser: principal,
        endorsed: principal,
        skill: (string-ascii 64),
        weight: uint,
        comment: (optional (string-ascii 256)),
        created-at: uint,
        active: bool
    }
)

;; Track endorsements between users for specific skills
(define-map user-endorsement-map
    { endorser: principal, endorsed: principal, skill: (string-ascii 64) }
    { endorsement-id: uint }
)

;; Authorized Issuers (Organizations/DAOs that can issue verified credentials)
(define-map authorized-issuers
    { issuer: principal }
    {
        name: (string-ascii 64),
        verified: bool,
        total-issued: uint,
        reputation: uint
    }
)

;; User's credentials by type
(define-map user-credentials-by-type
    { user: principal, credential-type: uint }
    { credential-ids: (list 100 uint) }
)

;; Skill endorsement counts
(define-map skill-endorsements
    { user: principal, skill: (string-ascii 64) }
    { count: uint, total-weight: uint }
)

;; Private Functions

(define-private (calculate-tier (reputation-score uint))
    (if (>= reputation-score diamond-threshold)
        tier-diamond
        (if (>= reputation-score platinum-threshold)
            tier-platinum
            (if (>= reputation-score gold-threshold)
                tier-gold
                (if (>= reputation-score silver-threshold)
                    tier-silver
                    tier-bronze
                )
            )
        )
    )
)

(define-private (calculate-endorsement-weight (endorser principal))
    (let (
        (profile (get-user-profile endorser))
    )
        (match profile
            prof (/ (+ (get reputation-score prof) u100) u100)
            u1
        )
    )
)

(define-private (update-reputation-score (user principal) (points uint) (add bool))
    (let (
        (profile (unwrap! (get-user-profile user) err-not-found))
        (current-score (get reputation-score profile))
        (new-score (if add 
            (+ current-score points)
            (if (>= current-score points) (- current-score points) u0)
        ))
        (new-tier (calculate-tier new-score))
    )
        (map-set user-profiles
            { user: user }
            (merge profile {
                reputation-score: new-score,
                tier: new-tier,
                last-updated: stacks-block-height
            })
        )
        (ok new-score)
    )
)

;; Read-only Functions

(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles { user: user })
)

(define-read-only (get-credential (credential-id uint))
    (map-get? credentials { credential-id: credential-id })
)

(define-read-only (get-endorsement (endorsement-id uint))
    (map-get? endorsements { endorsement-id: endorsement-id })
)

(define-read-only (get-authorized-issuer (issuer principal))
    (map-get? authorized-issuers { issuer: issuer })
)

(define-read-only (is-authorized-issuer (issuer principal))
    (is-some (get-authorized-issuer issuer))
)

(define-read-only (get-skill-endorsements (user principal) (skill (string-ascii 64)))
    (default-to 
        { count: u0, total-weight: u0 }
        (map-get? skill-endorsements { user: user, skill: skill })
    )
)

(define-read-only (get-user-tier (user principal))
    (let (
        (profile (get-user-profile user))
    )
        (match profile
            prof (ok (get tier prof))
            err-not-found
        )
    )
)

(define-read-only (get-platform-stats)
    {
        total-profiles: (var-get total-profiles),
        total-credentials: (var-get credential-counter),
        total-endorsements: (var-get endorsement-counter),
        contract-paused: (var-get contract-paused)
    }
)

(define-read-only (has-minimum-reputation (user principal) (minimum uint))
    (let (
        (profile (get-user-profile user))
    )
        (match profile
            prof (ok (>= (get reputation-score prof) minimum))
            (ok false)
        )
    )
)

(define-read-only (check-endorsement-exists (endorser principal) (endorsed principal) (skill (string-ascii 64)))
    (is-some (map-get? user-endorsement-map { endorser: endorser, endorsed: endorsed, skill: skill }))
)

(define-read-only (get-user-credentials-count (user principal))
    (let (
        (profile (get-user-profile user))
    )
        (match profile
            prof (ok (get total-credentials prof))
            (ok u0)
        )
    )
)

;; Public Functions

(define-public (create-profile)
    (let (
        (existing-profile (get-user-profile tx-sender))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (is-none existing-profile) err-already-exists)
        
        (map-set user-profiles
            { user: tx-sender }
            {
                reputation-score: u0,
                total-endorsements: u0,
                total-credentials: u0,
                tier: tier-bronze,
                verified: false,
                created-at: stacks-block-height,
                last-updated: stacks-block-height
            }
        )
        
        (var-set total-profiles (+ (var-get total-profiles) u1))
        (ok true)
    )
)

(define-public (issue-credential
    (holder principal)
    (credential-type uint)
    (title (string-ascii 128))
    (description (string-ascii 512))
    (metadata-uri (optional (string-ascii 256)))
    (expires-at (optional uint))
)
    (let (
        (credential-id (+ (var-get credential-counter) u1))
        (holder-profile (unwrap! (get-user-profile holder) err-not-found))
        (issuer-info (get-authorized-issuer tx-sender))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (or (is-eq tx-sender contract-owner) (is-some issuer-info)) err-invalid-issuer)
        (asserts! (and (>= credential-type type-skill) (<= credential-type type-participation)) err-invalid-input)
        
        ;; Validate expiry
        (match expires-at
            expiry (asserts! (> expiry stacks-block-height) err-invalid-input)
            true
        )
        
        (map-set credentials
            { credential-id: credential-id }
            {
                holder: holder,
                issuer: tx-sender,
                credential-type: credential-type,
                title: title,
                description: description,
                metadata-uri: metadata-uri,
                issued-at: stacks-block-height,
                expires-at: expires-at,
                revoked: false,
                verification-count: u0
            }
        )
        
        ;; Update holder's profile
        (map-set user-profiles
            { user: holder }
            (merge holder-profile {
                total-credentials: (+ (get total-credentials holder-profile) u1),
                last-updated: stacks-block-height
            })
        )
        
        ;; Update issuer stats if authorized
        (match issuer-info
            info (map-set authorized-issuers
                { issuer: tx-sender }
                (merge info { total-issued: (+ (get total-issued info) u1) })
            )
            true
        )
        
        (var-set credential-counter credential-id)
        
        ;; Award reputation points based on credential type
        (let (
            (points (if (is-eq credential-type type-certification) u50
                    (if (is-eq credential-type type-achievement) u30
                    (if (is-eq credential-type type-skill) u20
                    (if (is-eq credential-type type-contribution) u25
                    u15)))))
        )
            (unwrap! (update-reputation-score holder points true) err-invalid-input)
        )
        
        (ok credential-id)
    )
)

(define-public (endorse-skill
    (endorsed principal)
    (skill (string-ascii 64))
    (comment (optional (string-ascii 256)))
)
    (let (
        (endorsement-id (+ (var-get endorsement-counter) u1))
        (endorser-profile (unwrap! (get-user-profile tx-sender) err-not-found))
        (endorsed-profile (unwrap! (get-user-profile endorsed) err-not-found))
        (endorsement-weight (calculate-endorsement-weight tx-sender))
        (skill-stats (get-skill-endorsements endorsed skill))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (not (is-eq tx-sender endorsed)) err-self-endorsement)
        (asserts! (not (check-endorsement-exists tx-sender endorsed skill)) err-already-endorsed)
        
        (map-set endorsements
            { endorsement-id: endorsement-id }
            {
                endorser: tx-sender,
                endorsed: endorsed,
                skill: skill,
                weight: endorsement-weight,
                comment: comment,
                created-at: stacks-block-height,
                active: true
            }
        )
        
        ;; Track endorsement
        (map-set user-endorsement-map
            { endorser: tx-sender, endorsed: endorsed, skill: skill }
            { endorsement-id: endorsement-id }
        )
        
        ;; Update skill endorsement stats
        (map-set skill-endorsements
            { user: endorsed, skill: skill }
            {
                count: (+ (get count skill-stats) u1),
                total-weight: (+ (get total-weight skill-stats) endorsement-weight)
            }
        )
        
        ;; Update endorsed profile
        (map-set user-profiles
            { user: endorsed }
            (merge endorsed-profile {
                total-endorsements: (+ (get total-endorsements endorsed-profile) u1),
                last-updated: stacks-block-height
            })
        )
        
        (var-set endorsement-counter endorsement-id)
        
        ;; Award reputation points
        (unwrap! (update-reputation-score endorsed (* endorsement-weight u5) true) err-invalid-input)
        
        (ok endorsement-id)
    )
)

(define-public (verify-credential (credential-id uint))
    (let (
        (credential (unwrap! (get-credential credential-id) err-not-found))
        (verifier-profile (unwrap! (get-user-profile tx-sender) err-not-found))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (not (get revoked credential)) err-credential-revoked)
        (asserts! (>= (get reputation-score verifier-profile) silver-threshold) err-insufficient-reputation)
        
        ;; Check expiry
        (match (get expires-at credential)
            expiry (asserts! (< stacks-block-height expiry) err-expired)
            true
        )
        
        (map-set credentials
            { credential-id: credential-id }
            (merge credential {
                verification-count: (+ (get verification-count credential) u1)
            })
        )
        
        ;; Award small reputation bonus to holder
        (unwrap! (update-reputation-score (get holder credential) u2 true) err-invalid-input)
        
        (ok true)
    )
)

(define-public (revoke-credential (credential-id uint))
    (let (
        (credential (unwrap! (get-credential credential-id) err-not-found))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (is-eq tx-sender (get issuer credential)) err-unauthorized)
        (asserts! (not (get revoked credential)) err-credential-revoked)
        
        (map-set credentials
            { credential-id: credential-id }
            (merge credential { revoked: true })
        )
        
        ;; Deduct reputation points from holder
        (unwrap! (update-reputation-score (get holder credential) u10 false) err-invalid-input)
        
        (ok true)
    )
)

(define-public (remove-endorsement (endorsement-id uint))
    (let (
        (endorsement (unwrap! (get-endorsement endorsement-id) err-not-found))
        (endorsed-profile (unwrap! (get-user-profile (get endorsed endorsement)) err-not-found))
        (skill-stats (get-skill-endorsements (get endorsed endorsement) (get skill endorsement)))
    )
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        (asserts! (is-eq tx-sender (get endorser endorsement)) err-unauthorized)
        (asserts! (get active endorsement) err-invalid-input)
        
        (map-set endorsements
            { endorsement-id: endorsement-id }
            (merge endorsement { active: false })
        )
        
        ;; Update skill stats
        (map-set skill-endorsements
            { user: (get endorsed endorsement), skill: (get skill endorsement) }
            {
                count: (if (> (get count skill-stats) u0) (- (get count skill-stats) u1) u0),
                total-weight: (if (>= (get total-weight skill-stats) (get weight endorsement))
                    (- (get total-weight skill-stats) (get weight endorsement))
                    u0
                )
            }
        )
        
        ;; Deduct reputation points
        (unwrap! (update-reputation-score 
            (get endorsed endorsement) 
            (* (get weight endorsement) u5) 
            false
        ) err-invalid-input)
        
        (ok true)
    )
)

;; Admin Functions

(define-public (add-authorized-issuer
    (issuer principal)
    (name (string-ascii 64))
)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-authorized-issuer issuer)) err-already-exists)
        
        (map-set authorized-issuers
            { issuer: issuer }
            {
                name: name,
                verified: true,
                total-issued: u0,
                reputation: u100
            }
        )
        
        (ok true)
    )
)

(define-public (remove-authorized-issuer (issuer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-authorized-issuer issuer) err-not-found)
        
        (map-delete authorized-issuers { issuer: issuer })
        (ok true)
    )
)

(define-public (verify-user (user principal))
    (let (
        (profile (unwrap! (get-user-profile user) err-not-found))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (get verified profile)) err-already-exists)
        
        (map-set user-profiles
            { user: user }
            (merge profile { verified: true })
        )
        
        ;; Award verification bonus
        (unwrap! (update-reputation-score user u100 true) err-invalid-input)
        
        (ok true)
    )
)

(define-public (pause-contract)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (var-get contract-paused)) err-contract-paused)
        
        (var-set contract-paused true)
        (ok true)
    )
)

(define-public (unpause-contract)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (var-get contract-paused) err-contract-paused)
        
        (var-set contract-paused false)
        (ok true)
    )
)