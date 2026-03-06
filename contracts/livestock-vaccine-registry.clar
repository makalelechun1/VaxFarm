;; VaxFarm - Livestock Vaccine Registry Smart Contract
;; A comprehensive system for tracking animal health histories and vaccination records

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-NOT-VETERINARIAN (err u104))
(define-constant ERR-EXPIRED-VACCINE (err u105))
(define-constant ERR-INVALID-DATE (err u106))

;; Data Variables
(define-data-var next-animal-id uint u1)
(define-data-var next-vaccination-id uint u1)
(define-data-var contract-admin principal tx-sender)

;; Data Maps

;; Animal registry - stores basic animal information
(define-map animals 
  uint ;; animal-id
  {
    owner: principal,
    species: (string-ascii 50),
    breed: (string-ascii 50),
    birth-date: uint,
    registration-date: uint,
    health-status: (string-ascii 20),
    tag-number: (string-ascii 20),
    active: bool
  }
)

;; Vaccination records - stores detailed vaccination information
(define-map vaccination-records
  uint ;; vaccination-id
  {
    animal-id: uint,
    vaccine-type: (string-ascii 100),
    manufacturer: (string-ascii 100),
    batch-number: (string-ascii 50),
    administration-date: uint,
    expiry-date: uint,
    veterinarian: principal,
    next-due-date: uint,
    notes: (string-ascii 200),
    verified: bool
  }
)

;; Veterinarian registry - authorized practitioners
(define-map veterinarians
  principal
  {
    license-number: (string-ascii 50),
    practice-name: (string-ascii 100),
    certification-date: uint,
    authorized: bool,
    specialization: (string-ascii 100)
  }
)

;; Animal vaccination history tracking
(define-map animal-vaccinations
  uint ;; animal-id
  (list 50 uint) ;; list of vaccination-ids
)

;; Ownership history tracking
(define-map ownership-history
  uint ;; animal-id
  (list 20 {owner: principal, transfer-date: uint})
)

;; Health status tracking
(define-map health-records
  uint ;; animal-id
  (list 100 {status: (string-ascii 20), date: uint, veterinarian: principal, notes: (string-ascii 200)})
)

;; Compliance tracking
(define-map compliance-status
  uint ;; animal-id
  {
    up-to-date: bool,
    last-check: uint,
    required-vaccines: (list 10 (string-ascii 50)),
    completed-vaccines: (list 10 (string-ascii 50)),
    next-required-date: uint
  }
)

;; Public Functions

;; Register a new animal in the system
(define-public (register-animal 
  (species (string-ascii 50))
  (breed (string-ascii 50))
  (birth-date uint)
  (tag-number (string-ascii 20))
  )
  (let 
    (
      (animal-id (var-get next-animal-id))
      (current-time stacks-block-height)
    )
    (begin
      ;; Validate inputs
      (asserts! (> (len species) u0) ERR-INVALID-INPUT)
      (asserts! (> (len breed) u0) ERR-INVALID-INPUT)
      (asserts! (<= birth-date current-time) ERR-INVALID-DATE)
      (asserts! (> (len tag-number) u0) ERR-INVALID-INPUT)
      
      ;; Store animal record
      (map-set animals animal-id
        {
          owner: tx-sender,
          species: species,
          breed: breed,
          birth-date: birth-date,
          registration-date: current-time,
          health-status: "healthy",
          tag-number: tag-number,
          active: true
        }
      )
      
      ;; Initialize vaccination history
      (map-set animal-vaccinations animal-id (list))
      
      ;; Initialize ownership history
      (map-set ownership-history animal-id 
        (list {owner: tx-sender, transfer-date: current-time})
      )
      
      ;; Initialize health records
      (map-set health-records animal-id 
        (list {status: "healthy", date: current-time, veterinarian: tx-sender, notes: "Initial registration"})
      )
      
      ;; Initialize compliance status
      (map-set compliance-status animal-id
        {
          up-to-date: false,
          last-check: current-time,
          required-vaccines: (list),
          completed-vaccines: (list),
          next-required-date: (+ current-time u86400) ;; 1 day from now
        }
      )
      
      ;; Increment animal ID counter
      (var-set next-animal-id (+ animal-id u1))
      
      (ok animal-id)
    )
  )
)

;; Register a veterinarian
(define-public (register-veterinarian
  (vet-principal principal)
  (license-number (string-ascii 50))
  (practice-name (string-ascii 100))
  (specialization (string-ascii 100))
  )
  (let
    (
      (current-time stacks-block-height)
    )
    (begin
      ;; Only contract admin can register veterinarians
      (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
      (asserts! (> (len license-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len practice-name) u0) ERR-INVALID-INPUT)
      
      ;; Check if veterinarian doesn't already exist
      (asserts! (is-none (map-get? veterinarians vet-principal)) ERR-ALREADY-EXISTS)
      
      (map-set veterinarians vet-principal
        {
          license-number: license-number,
          practice-name: practice-name,
          certification-date: current-time,
          authorized: true,
          specialization: specialization
        }
      )
      
      (ok true)
    )
  )
)

;; Add vaccination record
(define-public (add-vaccination-record
  (animal-id uint)
  (vaccine-type (string-ascii 100))
  (manufacturer (string-ascii 100))
  (batch-number (string-ascii 50))
  (administration-date uint)
  (expiry-date uint)
  (next-due-date uint)
  (notes (string-ascii 200))
  )
  (let
    (
      (vaccination-id (var-get next-vaccination-id))
      (animal (unwrap! (map-get? animals animal-id) ERR-NOT-FOUND))
      (vet-info (unwrap! (map-get? veterinarians tx-sender) ERR-NOT-VETERINARIAN))
      (current-vaccinations (default-to (list) (map-get? animal-vaccinations animal-id)))
      (current-time stacks-block-height)
    )
    (begin
      ;; Validate veterinarian is authorized
      (asserts! (get authorized vet-info) ERR-UNAUTHORIZED)
      
      ;; Validate dates
      (asserts! (<= administration-date current-time) ERR-INVALID-DATE)
      (asserts! (> expiry-date administration-date) ERR-INVALID-DATE)
      (asserts! (>= next-due-date administration-date) ERR-INVALID-DATE)
      
      ;; Validate inputs
      (asserts! (> (len vaccine-type) u0) ERR-INVALID-INPUT)
      (asserts! (> (len manufacturer) u0) ERR-INVALID-INPUT)
      (asserts! (> (len batch-number) u0) ERR-INVALID-INPUT)
      
      ;; Store vaccination record
      (map-set vaccination-records vaccination-id
        {
          animal-id: animal-id,
          vaccine-type: vaccine-type,
          manufacturer: manufacturer,
          batch-number: batch-number,
          administration-date: administration-date,
          expiry-date: expiry-date,
          veterinarian: tx-sender,
          next-due-date: next-due-date,
          notes: notes,
          verified: true
        }
      )
      
      ;; Update animal vaccination history
      (map-set animal-vaccinations animal-id 
        (unwrap! (as-max-len? (append current-vaccinations vaccination-id) u50) ERR-INVALID-INPUT)
      )
      
      ;; Update health status
      (try! (update-health-status animal-id "vaccinated" 
        (concat "Administered " vaccine-type)))
      
      ;; Increment vaccination ID counter
      (var-set next-vaccination-id (+ vaccination-id u1))
      
      (ok vaccination-id)
    )
  )
)

;; Transfer animal ownership
(define-public (transfer-ownership
  (animal-id uint)
  (new-owner principal)
  )
  (let
    (
      (animal (unwrap! (map-get? animals animal-id) ERR-NOT-FOUND))
      (current-history (default-to (list) (map-get? ownership-history animal-id)))
      (current-time stacks-block-height)
    )
    (begin
      ;; Only current owner can transfer
      (asserts! (is-eq tx-sender (get owner animal)) ERR-UNAUTHORIZED)
      (asserts! (not (is-eq tx-sender new-owner)) ERR-INVALID-INPUT)
      
      ;; Update animal owner
      (map-set animals animal-id
        (merge animal {owner: new-owner})
      )
      
      ;; Update ownership history
      (map-set ownership-history animal-id
        (unwrap! (as-max-len? 
          (append current-history {owner: new-owner, transfer-date: current-time}) u20) 
          ERR-INVALID-INPUT
        )
      )
      
      (ok true)
    )
  )
)

;; Update animal health status
(define-public (update-health-status
  (animal-id uint)
  (new-status (string-ascii 20))
  (notes (string-ascii 200))
  )
  (let
    (
      (animal (unwrap! (map-get? animals animal-id) ERR-NOT-FOUND))
      (vet-info (map-get? veterinarians tx-sender))
      (is-owner (is-eq tx-sender (get owner animal)))
      (is-vet (is-some vet-info))
      (current-health-records (default-to (list) (map-get? health-records animal-id)))
      (current-time stacks-block-height)
    )
    (begin
      ;; Only owner or authorized veterinarian can update health status
      (asserts! (or is-owner (and is-vet (get authorized (unwrap! vet-info ERR-NOT-VETERINARIAN)))) ERR-UNAUTHORIZED)
      (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)
      
      ;; Update animal health status
      (map-set animals animal-id
        (merge animal {health-status: new-status})
      )
      
      ;; Add to health records
      (map-set health-records animal-id
        (unwrap! (as-max-len? 
          (append current-health-records 
            {status: new-status, date: current-time, veterinarian: tx-sender, notes: notes}) 
          u100) 
          ERR-INVALID-INPUT
        )
      )
      
      (ok true)
    )
  )
)

;; Deactivate animal (for cases like death, sale outside system)
(define-public (deactivate-animal (animal-id uint))
  (let
    (
      (animal (unwrap! (map-get? animals animal-id) ERR-NOT-FOUND))
    )
    (begin
      ;; Only owner can deactivate
      (asserts! (is-eq tx-sender (get owner animal)) ERR-UNAUTHORIZED)
      
      (map-set animals animal-id
        (merge animal {active: false})
      )
      
      (ok true)
    )
  )
)

;; Read-only Functions

;; Get animal information
(define-read-only (get-animal-info (animal-id uint))
  (map-get? animals animal-id)
)

;; Get vaccination record
(define-read-only (get-vaccination-record (vaccination-id uint))
  (map-get? vaccination-records vaccination-id)
)

;; Get veterinarian information
(define-read-only (get-vet-info (vet-principal principal))
  (map-get? veterinarians vet-principal)
)

;; Get vaccination history for an animal
(define-read-only (get-vaccination-history (animal-id uint))
  (map-get? animal-vaccinations animal-id)
)

;; Get ownership history
(define-read-only (get-ownership-history (animal-id uint))
  (map-get? ownership-history animal-id)
)

;; Get health records
(define-read-only (get-health-records (animal-id uint))
  (map-get? health-records animal-id)
)

;; Get compliance status
(define-read-only (get-compliance-status (animal-id uint))
  (map-get? compliance-status animal-id)
)

;; Check if vaccination is current (not expired)
(define-read-only (is-vaccination-current (vaccination-id uint))
  (match (map-get? vaccination-records vaccination-id)
    vaccination-record
      (let
        (
          (current-time stacks-block-height)
        )
        (> (get expiry-date vaccination-record) current-time)
      )
    false
  )
)

;; Check vaccination compliance for an animal
(define-read-only (check-compliance (animal-id uint))
  (let
    (
      (vaccination-ids (default-to (list) (map-get? animal-vaccinations animal-id)))
      (current-time stacks-block-height)
    )
    (fold check-vaccination-current vaccination-ids true)
  )
)

;; Helper function for compliance checking
(define-private (check-vaccination-current (vaccination-id uint) (current-compliance bool))
  (and current-compliance (is-vaccination-current vaccination-id))
)

;; Get total number of animals registered
(define-read-only (get-total-animals)
  (- (var-get next-animal-id) u1)
)

;; Get total number of vaccination records
(define-read-only (get-total-vaccinations)
  (- (var-get next-vaccination-id) u1)
)

;; Check if principal is authorized veterinarian
(define-read-only (is-authorized-vet (vet-principal principal))
  (match (map-get? veterinarians vet-principal)
    vet-info (get authorized vet-info)
    false
  )
)

;; Get contract admin
(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

;; Administrative Functions

;; Update contract admin (only current admin)
(define-public (update-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

;; Revoke veterinarian authorization
(define-public (revoke-vet-authorization (vet-principal principal))
  (let
    (
      (vet-info (unwrap! (map-get? veterinarians vet-principal) ERR-NOT-FOUND))
    )
    (begin
      (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
      
      (map-set veterinarians vet-principal
        (merge vet-info {authorized: false})
      )
      
      (ok true)
    )
  )
)

;; title: livestock-vaccine-registry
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

