;; BuildChain Tracker - Construction Supply & Progress Audit System
;; A decentralized system for tracking construction projects, supplies, and progress milestones

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-invalid-percentage (err u104))
(define-constant err-project-not-active (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-invalid-budget (err u107))
(define-constant err-invalid-quantity (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-already-verified (err u110))
(define-constant err-insufficient-permissions (err u111))

;; Project status constants
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-completed u2)
(define-constant status-cancelled u3)

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var supply-nonce uint u0)
(define-data-var milestone-nonce uint u0)

;; Data Maps

;; Projects Map - Stores all construction project details
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    manager: principal,
    name: (string-ascii 100),
    location: (string-ascii 200),
    budget: uint,
    spent: uint,
    start-block: uint,
    duration-days: uint,
    status: uint,
    completion-percentage: uint,
    created-at: uint
  }
)

;; Supply Deliveries Map - Tracks all material deliveries
(define-map supply-deliveries
  { delivery-id: uint }
  {
    project-id: uint,
    supplier: principal,
    material-type: (string-ascii 100),
    quantity: uint,
    cost: uint,
    delivered-at: uint,
    verified: bool,
    verified-by: (optional principal),
    notes: (string-ascii 200)
  }
)

;; Progress Milestones Map - Records construction progress checkpoints
(define-map progress-milestones
  { milestone-id: uint }
  {
    project-id: uint,
    submitted-by: principal,
    completion-percentage: uint,
    description: (string-ascii 300),
    submitted-at: uint,
    verified: bool,
    verified-by: (optional principal),
    verified-at: (optional uint)
  }
)

;; Project Participants Map - Tracks authorized users per project
(define-map project-participants
  { project-id: uint, participant: principal }
  { role: (string-ascii 20), active: bool }
)

;; Supply Index Map - Links supplies to projects
(define-map project-supplies
  { project-id: uint, index: uint }
  { delivery-id: uint }
)

(define-map project-supply-count
  { project-id: uint }
  { count: uint }
)

;; Milestone Index Map - Links milestones to projects
(define-map project-milestones
  { project-id: uint, index: uint }
  { milestone-id: uint }
)

(define-map project-milestone-count
  { project-id: uint }
  { count: uint }
)

;; Read-only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get supply delivery details
(define-read-only (get-supply-delivery (delivery-id uint))
  (ok (map-get? supply-deliveries { delivery-id: delivery-id }))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (ok (map-get? progress-milestones { milestone-id: milestone-id }))
)

;; Get participant role
(define-read-only (get-participant-role (project-id uint) (participant principal))
  (ok (map-get? project-participants { project-id: project-id, participant: participant }))
)

;; Get project supply count
(define-read-only (get-project-supply-count (project-id uint))
  (default-to u0 (get count (map-get? project-supply-count { project-id: project-id })))
)

;; Get project milestone count
(define-read-only (get-project-milestone-count (project-id uint))
  (default-to u0 (get count (map-get? project-milestone-count { project-id: project-id })))
)

;; Get specific supply by project index
(define-read-only (get-project-supply-at-index (project-id uint) (index uint))
  (match (map-get? project-supplies { project-id: project-id, index: index })
    supply-ref (map-get? supply-deliveries { delivery-id: (get delivery-id supply-ref) })
    none
  )
)

;; Get specific milestone by project index
(define-read-only (get-project-milestone-at-index (project-id uint) (index uint))
  (match (map-get? project-milestones { project-id: project-id, index: index })
    milestone-ref (map-get? progress-milestones { milestone-id: (get milestone-id milestone-ref) })
    none
  )
)

;; Get current project nonce
(define-read-only (get-project-nonce)
  (ok (var-get project-nonce))
)

;; Get current supply nonce
(define-read-only (get-supply-nonce)
  (ok (var-get supply-nonce))
)

;; Get current milestone nonce
(define-read-only (get-milestone-nonce)
  (ok (var-get milestone-nonce))
)

;; Check if user is project owner
(define-read-only (is-project-owner (project-id uint) (user principal))
  (match (map-get? projects { project-id: project-id })
    project (ok (is-eq (get owner project) user))
    (err err-not-found)
  )
)

;; Check if user is project manager
(define-read-only (is-project-manager (project-id uint) (user principal))
  (match (map-get? projects { project-id: project-id })
    project (ok (is-eq (get manager project) user))
    (err err-not-found)
  )
)

;; Check if user is authorized for project
(define-read-only (is-authorized (project-id uint) (user principal))
  (match (map-get? projects { project-id: project-id })
    project (ok (or 
      (is-eq (get owner project) user)
      (is-eq (get manager project) user)
      (match (map-get? project-participants { project-id: project-id, participant: user })
        participant-data (get active participant-data)
        false
      )
    ))
    (err err-not-found)
  )
)

;; Private functions

;; Helper to increment supply count
(define-private (increment-supply-count (project-id uint))
  (let
    (
      (current-count (get-project-supply-count project-id))
    )
    (map-set project-supply-count
      { project-id: project-id }
      { count: (+ current-count u1) }
    )
    current-count
  )
)

;; Helper to increment milestone count
(define-private (increment-milestone-count (project-id uint))
  (let
    (
      (current-count (get-project-milestone-count project-id))
    )
    (map-set project-milestone-count
      { project-id: project-id }
      { count: (+ current-count u1) }
    )
    current-count
  )
)

;; Public functions

;; Create a new construction project
(define-public (create-project 
  (name (string-ascii 100))
  (location (string-ascii 200))
  (budget uint)
  (duration-days uint)
  (manager principal)
)
  (let
    (
      (new-project-id (+ (var-get project-nonce) u1))
    )
    (asserts! (> budget u0) err-invalid-budget)
    (asserts! (> duration-days u0) err-invalid-budget)
    
    (map-set projects
      { project-id: new-project-id }
      {
        owner: tx-sender,
        manager: manager,
        name: name,
        location: location,
        budget: budget,
        spent: u0,
        start-block: stacks-block-height,
        duration-days: duration-days,
        status: status-pending,
        completion-percentage: u0,
        created-at: stacks-block-height
      }
    )
    
    ;; Initialize counts
    (map-set project-supply-count { project-id: new-project-id } { count: u0 })
    (map-set project-milestone-count { project-id: new-project-id } { count: u0 })
    
    ;; Add manager as participant
    (map-set project-participants
      { project-id: new-project-id, participant: manager }
      { role: "manager", active: true }
    )
    
    (var-set project-nonce new-project-id)
    (ok new-project-id)
  )
)

;; Activate a project
(define-public (activate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-pending) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-active })
    )
    (ok true)
  )
)

;; Record a supply delivery
(define-public (record-supply
  (project-id uint)
  (supplier principal)
  (material-type (string-ascii 100))
  (quantity uint)
  (cost uint)
  (notes (string-ascii 200))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (new-delivery-id (+ (var-get supply-nonce) u1))
      (new-spent (+ (get spent project) cost))
      (supply-index (increment-supply-count project-id))
    )
    (asserts! (unwrap! (is-authorized project-id tx-sender) err-unauthorized) err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-project-not-active)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (<= new-spent (get budget project)) err-invalid-budget)
    
    (map-set supply-deliveries
      { delivery-id: new-delivery-id }
      {
        project-id: project-id,
        supplier: supplier,
        material-type: material-type,
        quantity: quantity,
        cost: cost,
        delivered-at: stacks-block-height,
        verified: false,
        verified-by: none,
        notes: notes
      }
    )
    
    ;; Link supply to project
    (map-set project-supplies
      { project-id: project-id, index: supply-index }
      { delivery-id: new-delivery-id }
    )
    
    ;; Update project spent amount
    (map-set projects
      { project-id: project-id }
      (merge project { spent: new-spent })
    )
    
    (var-set supply-nonce new-delivery-id)
    (ok new-delivery-id)
  )
)

;; Verify a supply delivery
(define-public (verify-supply (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? supply-deliveries { delivery-id: delivery-id }) err-not-found))
      (project-id (get project-id delivery))
    )
    (asserts! (unwrap! (is-project-manager project-id tx-sender) err-not-found) err-insufficient-permissions)
    (asserts! (not (get verified delivery)) err-already-verified)
    
    (map-set supply-deliveries
      { delivery-id: delivery-id }
      (merge delivery {
        verified: true,
        verified-by: (some tx-sender)
      })
    )
    (ok true)
  )
)

;; Submit a progress milestone
(define-public (submit-milestone
  (project-id uint)
  (completion-percentage uint)
  (description (string-ascii 300))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (new-milestone-id (+ (var-get milestone-nonce) u1))
      (milestone-index (increment-milestone-count project-id))
    )
    (asserts! (unwrap! (is-authorized project-id tx-sender) err-unauthorized) err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-project-not-active)
    (asserts! (<= completion-percentage u100) err-invalid-percentage)
    (asserts! (>= completion-percentage (get completion-percentage project)) err-invalid-percentage)
    
    (map-set progress-milestones
      { milestone-id: new-milestone-id }
      {
        project-id: project-id,
        submitted-by: tx-sender,
        completion-percentage: completion-percentage,
        description: description,
        submitted-at: stacks-block-height,
        verified: false,
        verified-by: none,
        verified-at: none
      }
    )
    
    ;; Link milestone to project
    (map-set project-milestones
      { project-id: project-id, index: milestone-index }
      { milestone-id: new-milestone-id }
    )
    
    (var-set milestone-nonce new-milestone-id)
    (ok new-milestone-id)
  )
)

;; Verify a milestone
(define-public (verify-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? progress-milestones { milestone-id: milestone-id }) err-not-found))
      (project-id (get project-id milestone))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (unwrap! (is-project-manager project-id tx-sender) err-not-found) err-insufficient-permissions)
    (asserts! (not (get verified milestone)) err-already-verified)
    
    (map-set progress-milestones
      { milestone-id: milestone-id }
      (merge milestone {
        verified: true,
        verified-by: (some tx-sender),
        verified-at: (some stacks-block-height)
      })
    )
    
    ;; Update project completion percentage
    (map-set projects
      { project-id: project-id }
      (merge project { completion-percentage: (get completion-percentage milestone) })
    )
    
    (ok true)
  )
)

;; Add a participant to a project
(define-public (add-participant
  (project-id uint)
  (participant principal)
  (role (string-ascii 20))
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    
    (map-set project-participants
      { project-id: project-id, participant: participant }
      { role: role, active: true }
    )
    (ok true)
  )
)

;; Remove a participant from a project
(define-public (remove-participant
  (project-id uint)
  (participant principal)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    (asserts! (not (is-eq (get manager project) participant)) err-unauthorized)
    
    (map-set project-participants
      { project-id: project-id, participant: participant }
      { role: "none", active: false }
    )
    (ok true)
  )
)

;; Update project manager
(define-public (update-project-manager
  (project-id uint)
  (new-manager principal)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    
    ;; Remove old manager participant
    (map-set project-participants
      { project-id: project-id, participant: (get manager project) }
      { role: "none", active: false }
    )
    
    ;; Add new manager
    (map-set project-participants
      { project-id: project-id, participant: new-manager }
      { role: "manager", active: true }
    )
    
    (map-set projects
      { project-id: project-id }
      (merge project { manager: new-manager })
    )
    (ok true)
  )
)

;; Complete a project
(define-public (complete-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-invalid-status)
    (asserts! (>= (get completion-percentage project) u100) err-invalid-percentage)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        status: status-completed,
        completion-percentage: u100
      })
    )
    (ok true)
  )
)

;; Cancel a project
(define-public (cancel-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
    (asserts! (not (is-eq (get status project) status-completed)) err-already-completed)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-cancelled })
    )
    (ok true)
  )
)

;; title: buildchain-tracker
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

