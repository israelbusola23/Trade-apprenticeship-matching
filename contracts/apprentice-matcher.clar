;; apprentice-matcher
;; Skilled trades platform connecting apprentices with union contractors
;; and tracking on-the-job training hours

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-APPRENTICE-NOT-FOUND (err u101))
(define-constant ERR-CONTRACTOR-NOT-FOUND (err u102))
(define-constant ERR-PLACEMENT-NOT-FOUND (err u103))
(define-constant ERR-HOURS-NOT-FOUND (err u104))
(define-constant ERR-MILESTONE-NOT-FOUND (err u105))
(define-constant ERR-INVALID-HOURS (err u106))
(define-constant ERR-INVALID-LEVEL (err u107))
(define-constant ERR-ALREADY-PLACED (err u108))
(define-constant ERR-NOT-VERIFIED (err u109))
(define-constant ERR-INSUFFICIENT-HOURS (err u110))

;; Trade types
(define-constant TRADE-ELECTRICIAN "electrician")
(define-constant TRADE-PLUMBER "plumber")
(define-constant TRADE-CARPENTER "carpenter")
(define-constant TRADE-HVAC "hvac")
(define-constant TRADE-WELDER "welder")

;; Apprentice levels
(define-constant LEVEL-1 u1)
(define-constant LEVEL-2 u2)
(define-constant LEVEL-3 u3)
(define-constant LEVEL-4 u4)
(define-constant JOURNEYMAN u5)

;; Required hours per level
(define-constant HOURS-LEVEL-1 u2000)
(define-constant HOURS-LEVEL-2 u2000)
(define-constant HOURS-LEVEL-3 u2000)
(define-constant HOURS-LEVEL-4 u2000)

;; Placement status
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-COMPLETED "completed")
(define-constant STATUS-TERMINATED "terminated")

;; Data Variables
(define-data-var apprentice-id-counter uint u0)
(define-data-var contractor-id-counter uint u0)
(define-data-var placement-id-counter uint u0)
(define-data-var hours-id-counter uint u0)
(define-data-var milestone-id-counter uint u0)

;; Data Maps

;; Apprentices map
(define-map apprentices
  uint
  {
    name: (string-ascii 100),
    trade: (string-ascii 50),
    current-level: uint,
    total-hours: uint,
    registered-by: principal,
    registered-date: uint,
    is-active: bool,
    certifications: (list 10 (string-ascii 100))
  }
)

;; Contractors map
(define-map contractors
  uint
  {
    name: (string-ascii 100),
    trade-specialty: (string-ascii 50),
    max-apprentices: uint,
    current-apprentices: uint,
    union-number: (string-ascii 50),
    registered-by: principal,
    registered-date: uint,
    is-verified: bool,
    is-active: bool
  }
)

;; Placements map - tracks apprentice assignments
(define-map placements
  uint
  {
    apprentice-id: uint,
    contractor-id: uint,
    start-date: uint,
    end-date: (optional uint),
    status: (string-ascii 20),
    placement-supervisor: principal,
    total-hours-logged: uint
  }
)

;; Training hours map
(define-map training-hours
  uint
  {
    apprentice-id: uint,
    placement-id: uint,
    hours: uint,
    work-date: uint,
    logged-by: principal,
    logged-date: uint,
    supervisor: principal,
    verified: bool,
    description: (string-ascii 200)
  }
)

;; Milestones map - skill verification
(define-map milestones
  uint
  {
    apprentice-id: uint,
    level: uint,
    skills-demonstrated: (string-ascii 500),
    verified-by: principal,
    verification-date: uint,
    hours-at-verification: uint,
    passed: bool
  }
)

;; Program administrators
(define-map program-admins principal bool)

;; Verified supervisors
(define-map supervisors principal bool)

;; Read-only functions

(define-read-only (get-apprentice (apprentice-id uint))
  (map-get? apprentices apprentice-id)
)

(define-read-only (get-contractor (contractor-id uint))
  (map-get? contractors contractor-id)
)

(define-read-only (get-placement (placement-id uint))
  (map-get? placements placement-id)
)

(define-read-only (get-training-hours (hours-id uint))
  (map-get? training-hours hours-id)
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones milestone-id)
)

(define-read-only (get-apprentice-counter)
  (var-get apprentice-id-counter)
)

(define-read-only (get-contractor-counter)
  (var-get contractor-id-counter)
)

(define-read-only (get-placement-counter)
  (var-get placement-id-counter)
)

(define-read-only (get-hours-counter)
  (var-get hours-id-counter)
)

(define-read-only (get-milestone-counter)
  (var-get milestone-id-counter)
)

(define-read-only (is-program-admin (admin principal))
  (default-to false (map-get? program-admins admin))
)

(define-read-only (is-supervisor (supervisor principal))
  (default-to false (map-get? supervisors supervisor))
)

;; Private functions

(define-private (calculate-required-hours (level uint))
  (if (is-eq level LEVEL-1)
    HOURS-LEVEL-1
    (if (is-eq level LEVEL-2)
      HOURS-LEVEL-2
      (if (is-eq level LEVEL-3)
        HOURS-LEVEL-3
        (if (is-eq level LEVEL-4)
          HOURS-LEVEL-4
          u8000
        )
      )
    )
  )
)

;; Public functions

;; Initialize contract owner as admin and supervisor
(begin
  (map-set program-admins CONTRACT-OWNER true)
  (map-set supervisors CONTRACT-OWNER true)
)

;; Register apprentice
(define-public (register-apprentice
    (name (string-ascii 100))
    (trade (string-ascii 50))
  )
  (let
    (
      (new-apprentice-id (+ (var-get apprentice-id-counter) u1))
      (caller tx-sender)
    )
    ;; Store apprentice
    (map-set apprentices new-apprentice-id
      {
        name: name,
        trade: trade,
        current-level: LEVEL-1,
        total-hours: u0,
        registered-by: caller,
        registered-date: block-height,
        is-active: true,
        certifications: (list)
      }
    )
    
    (var-set apprentice-id-counter new-apprentice-id)
    (ok new-apprentice-id)
  )
)

;; Register contractor
(define-public (register-contractor
    (name (string-ascii 100))
    (trade-specialty (string-ascii 50))
    (max-apprentices uint)
    (union-number (string-ascii 50))
  )
  (let
    (
      (new-contractor-id (+ (var-get contractor-id-counter) u1))
      (caller tx-sender)
    )
    ;; Validate caller is admin
    (asserts! (is-program-admin caller) ERR-NOT-AUTHORIZED)
    
    ;; Store contractor
    (map-set contractors new-contractor-id
      {
        name: name,
        trade-specialty: trade-specialty,
        max-apprentices: max-apprentices,
        current-apprentices: u0,
        union-number: union-number,
        registered-by: caller,
        registered-date: block-height,
        is-verified: true,
        is-active: true
      }
    )
    
    (var-set contractor-id-counter new-contractor-id)
    (ok new-contractor-id)
  )
)

;; Create placement
(define-public (create-placement
    (apprentice-id uint)
    (contractor-id uint)
    (supervisor principal)
  )
  (let
    (
      (new-placement-id (+ (var-get placement-id-counter) u1))
      (apprentice (unwrap! (map-get? apprentices apprentice-id) ERR-APPRENTICE-NOT-FOUND))
      (contractor (unwrap! (map-get? contractors contractor-id) ERR-CONTRACTOR-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is admin
    (asserts! (is-program-admin caller) ERR-NOT-AUTHORIZED)
    ;; Validate contractor has capacity
    (asserts! (< (get current-apprentices contractor) (get max-apprentices contractor)) ERR-ALREADY-PLACED)
    ;; Validate apprentice is active
    (asserts! (get is-active apprentice) ERR-NOT-VERIFIED)
    
    ;; Create placement
    (map-set placements new-placement-id
      {
        apprentice-id: apprentice-id,
        contractor-id: contractor-id,
        start-date: block-height,
        end-date: none,
        status: STATUS-ACTIVE,
        placement-supervisor: supervisor,
        total-hours-logged: u0
      }
    )
    
    ;; Update contractor count
    (map-set contractors contractor-id
      (merge contractor {
        current-apprentices: (+ (get current-apprentices contractor) u1)
      })
    )
    
    (var-set placement-id-counter new-placement-id)
    (ok new-placement-id)
  )
)

;; Log training hours
(define-public (log-training-hours
    (apprentice-id uint)
    (placement-id uint)
    (hours uint)
    (work-date uint)
    (description (string-ascii 200))
  )
  (let
    (
      (new-hours-id (+ (var-get hours-id-counter) u1))
      (apprentice (unwrap! (map-get? apprentices apprentice-id) ERR-APPRENTICE-NOT-FOUND))
      (placement (unwrap! (map-get? placements placement-id) ERR-PLACEMENT-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is supervisor
    (asserts! (is-supervisor caller) ERR-NOT-AUTHORIZED)
    ;; Validate placement is active
    (asserts! (is-eq (get status placement) STATUS-ACTIVE) ERR-INVALID-LEVEL)
    ;; Validate hours
    (asserts! (and (> hours u0) (<= hours u24)) ERR-INVALID-HOURS)
    
    ;; Log hours
    (map-set training-hours new-hours-id
      {
        apprentice-id: apprentice-id,
        placement-id: placement-id,
        hours: hours,
        work-date: work-date,
        logged-by: caller,
        logged-date: block-height,
        supervisor: caller,
        verified: true,
        description: description
      }
    )
    
    ;; Update apprentice total hours
    (map-set apprentices apprentice-id
      (merge apprentice {
        total-hours: (+ (get total-hours apprentice) hours)
      })
    )
    
    ;; Update placement hours
    (map-set placements placement-id
      (merge placement {
        total-hours-logged: (+ (get total-hours-logged placement) hours)
      })
    )
    
    (var-set hours-id-counter new-hours-id)
    (ok new-hours-id)
  )
)

;; Verify milestone
(define-public (verify-milestone
    (apprentice-id uint)
    (level uint)
    (skills-demonstrated (string-ascii 500))
    (passed bool)
  )
  (let
    (
      (new-milestone-id (+ (var-get milestone-id-counter) u1))
      (apprentice (unwrap! (map-get? apprentices apprentice-id) ERR-APPRENTICE-NOT-FOUND))
      (caller tx-sender)
      (required-hours (calculate-required-hours level))
    )
    ;; Validate caller is supervisor
    (asserts! (is-supervisor caller) ERR-NOT-AUTHORIZED)
    ;; Validate level progression
    (asserts! (is-eq level (+ (get current-level apprentice) u1)) ERR-INVALID-LEVEL)
    ;; Validate sufficient hours
    (asserts! (>= (get total-hours apprentice) required-hours) ERR-INSUFFICIENT-HOURS)
    
    ;; Record milestone
    (map-set milestones new-milestone-id
      {
        apprentice-id: apprentice-id,
        level: level,
        skills-demonstrated: skills-demonstrated,
        verified-by: caller,
        verification-date: block-height,
        hours-at-verification: (get total-hours apprentice),
        passed: passed
      }
    )
    
    ;; If passed, update apprentice level
    (if passed
      (map-set apprentices apprentice-id
        (merge apprentice {current-level: level})
      )
      true
    )
    
    (var-set milestone-id-counter new-milestone-id)
    (ok new-milestone-id)
  )
)

;; Complete placement
(define-public (complete-placement (placement-id uint))
  (let
    (
      (placement (unwrap! (map-get? placements placement-id) ERR-PLACEMENT-NOT-FOUND))
      (contractor (unwrap! (map-get? contractors (get contractor-id placement)) ERR-CONTRACTOR-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is admin or supervisor
    (asserts! (or
      (is-program-admin caller)
      (is-supervisor caller)
    ) ERR-NOT-AUTHORIZED)
    
    ;; Update placement
    (map-set placements placement-id
      (merge placement {
        status: STATUS-COMPLETED,
        end-date: (some block-height)
      })
    )
    
    ;; Update contractor count
    (map-set contractors (get contractor-id placement)
      (merge contractor {
        current-apprentices: (if (> (get current-apprentices contractor) u0)
          (- (get current-apprentices contractor) u1)
          u0
        )
      })
    )
    
    (ok true)
  )
)

;; Issue certification
(define-public (issue-certification
    (apprentice-id uint)
    (certification (string-ascii 100))
  )
  (let
    (
      (apprentice (unwrap! (map-get? apprentices apprentice-id) ERR-APPRENTICE-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is admin
    (asserts! (is-program-admin caller) ERR-NOT-AUTHORIZED)
    ;; Validate apprentice reached journeyman
    (asserts! (>= (get current-level apprentice) JOURNEYMAN) ERR-INVALID-LEVEL)
    
    ;; Add certification
    (map-set apprentices apprentice-id
      (merge apprentice {
        certifications: (unwrap-panic (as-max-len?
          (append (get certifications apprentice) certification)
          u10
        ))
      })
    )
    
    (ok true)
  )
)

;; Add program admin
(define-public (add-program-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set program-admins admin true)
    (ok true)
  )
)

;; Remove program admin
(define-public (remove-program-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set program-admins admin false)
    (ok true)
  )
)

;; Add supervisor
(define-public (add-supervisor (supervisor principal))
  (begin
    (asserts! (is-program-admin tx-sender) ERR-NOT-AUTHORIZED)
    (map-set supervisors supervisor true)
    (ok true)
  )
)

;; Remove supervisor
(define-public (remove-supervisor (supervisor principal))
  (begin
    (asserts! (is-program-admin tx-sender) ERR-NOT-AUTHORIZED)
    (map-set supervisors supervisor false)
    (ok true)
  )
)

