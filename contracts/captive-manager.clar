(define-map feasibility-studies
  { study-id: uint }
  {
    client-company: principal,
    estimated-premium-volume: uint,
    risk-profile: (string-ascii 100),
    feasibility-score: uint,
    study-date: uint
  }
)

(define-map domicile-selections
  { selection-id: uint }
  {
    study-id: uint,
    selected-domicile: (string-ascii 50),
    regulatory-environment: (string-ascii 150),
    tax-benefits: (string-ascii 100),
    operational-cost: uint
  }
)

(define-map formation-tasks
  { task-id: uint }
  {
    selection-id: uint,
    task-description: (string-ascii 200),
    task-status: (string-ascii 20),
    assigned-to: principal,
    due-date: uint
  }
)

(define-map ongoing-management
  { management-id: uint }
  {
    captive-entity: (string-ascii 100),
    management-year: uint,
    premium-collected: uint,
    claims-paid: uint,
    compliance-status: (string-ascii 20)
  }
)

(define-data-var study-counter uint u0)
(define-data-var selection-counter uint u0)
(define-data-var task-counter uint u0)
(define-data-var management-counter uint u0)

(define-public (create-feasibility-study (premium-volume uint) (risk-profile (string-ascii 100)))
  (let ((study-id (+ (var-get study-counter) u1)))
    (if (<= premium-volume u1000000000)
      (begin
        (map-insert feasibility-studies
          { study-id: study-id }
          {
            client-company: tx-sender,
            estimated-premium-volume: premium-volume,
            risk-profile: risk-profile,
            feasibility-score: u0,
            study-date: u0
          }
        )
        (var-set study-counter study-id)
        (ok study-id)
      )
      (err ERR_INVALID_PREMIUM_VOLUME)
    )
  )
)

(define-public (complete-feasibility-score (study-id uint) (score uint))
  (if (<= score u100)
    (match (map-get? feasibility-studies { study-id: study-id })
      study (begin
        (map-set feasibility-studies
          { study-id: study-id }
          (merge study { feasibility-score: score })
        )
        (ok true)
      )
      (err ERR_STUDY_NOT_FOUND)
    )
    (err ERR_INVALID_FEASIBILITY_SCORE)
  )
)

(define-public (select-domicile (study-id uint) (domicile (string-ascii 50)) (regulatory (string-ascii 150)) (tax-benefits (string-ascii 100)) (cost uint))
  (let ((selection-id (+ (var-get selection-counter) u1)))
    (match (map-get? feasibility-studies { study-id: study-id })
      study (begin
        (map-insert domicile-selections
          { selection-id: selection-id }
          {
            study-id: study-id,
            selected-domicile: domicile,
            regulatory-environment: regulatory,
            tax-benefits: tax-benefits,
            operational-cost: cost
          }
        )
        (var-set selection-counter selection-id)
        (ok selection-id)
      )
      (err ERR_STUDY_NOT_FOUND)
    )
  )
)

(define-public (create-formation-task (selection-id uint) (description (string-ascii 200)) (assignee principal) (due-date uint))
  (let ((task-id (+ (var-get task-counter) u1)))
    (match (map-get? domicile-selections { selection-id: selection-id })
      selection (begin
        (map-insert formation-tasks
          { task-id: task-id }
          {
            selection-id: selection-id,
            task-description: description,
            task-status: "pending",
            assigned-to: assignee,
            due-date: due-date
          }
        )
        (var-set task-counter task-id)
        (ok task-id)
      )
      (err ERR_SELECTION_NOT_FOUND)
    )
  )
)

(define-public (update-task-status (task-id uint) (new-status (string-ascii 20)))
  (match (map-get? formation-tasks { task-id: task-id })
    task (begin
      (map-set formation-tasks
        { task-id: task-id }
        (merge task { task-status: new-status })
      )
      (ok true)
    )
    (err ERR_TASK_NOT_FOUND)
  )
)

(define-public (begin-ongoing-management (captive-name (string-ascii 100)) (year uint))
  (let ((management-id (+ (var-get management-counter) u1)))
    (map-insert ongoing-management
      { management-id: management-id }
      {
        captive-entity: captive-name,
        management-year: year,
        premium-collected: u0,
        claims-paid: u0,
        compliance-status: "active"
      }
    )
    (var-set management-counter management-id)
    (ok management-id)
  )
)

(define-public (record-management-metrics (management-id uint) (premium uint) (claims uint))
  (match (map-get? ongoing-management { management-id: management-id })
    management (begin
      (map-set ongoing-management
        { management-id: management-id }
        (merge management { premium-collected: premium, claims-paid: claims })
      )
      (ok true)
    )
    (err ERR_MANAGEMENT_NOT_FOUND)
  )
)

(define-read-only (get-feasibility-study (study-id uint))
  (map-get? feasibility-studies { study-id: study-id })
)

(define-read-only (get-domicile-selection (selection-id uint))
  (map-get? domicile-selections { selection-id: selection-id })
)

(define-read-only (get-formation-task (task-id uint))
  (map-get? formation-tasks { task-id: task-id })
)

(define-read-only (get-management (management-id uint))
  (map-get? ongoing-management { management-id: management-id })
)

(define-constant ERR_STUDY_NOT_FOUND (err u1))
(define-constant ERR_SELECTION_NOT_FOUND (err u2))
(define-constant ERR_TASK_NOT_FOUND (err u3))
(define-constant ERR_MANAGEMENT_NOT_FOUND (err u4))
(define-constant ERR_INVALID_PREMIUM_VOLUME (err u5))
(define-constant ERR_INVALID_FEASIBILITY_SCORE (err u6))
