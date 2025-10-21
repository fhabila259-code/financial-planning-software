;; Financial Advisor Toolkit Contract
;; Manages client portfolios, financial goals, and investment tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-goal-exists (err u103))

;; Data Variables
(define-data-var next-client-id uint u1)
(define-data-var next-goal-id uint u1)

;; Data Maps
(define-map authorized-advisors principal bool)
(define-map client-profiles {client-id: uint} {
  advisor: principal,
  name: (string-ascii 50),
  age: uint,
  risk-tolerance: uint,
  created-at: uint
})
(define-map financial-goals {goal-id: uint} {
  client-id: uint,
  goal-type: (string-ascii 30),
  target-amount: uint,
  current-amount: uint,
  target-date: uint,
  status: (string-ascii 20)
})
(define-map portfolio-allocations {client-id: uint} {
  stocks: uint,
  bonds: uint,
  real-estate: uint,
  cash: uint,
  total-value: uint
})
(define-map investment-performance {client-id: uint} {
  ytd-return: int,
  total-return: int,
  last-updated: uint
})

;; Read-only functions
(define-read-only (get-client-profile (client-id uint))
  (map-get? client-profiles {client-id: client-id})
)

(define-read-only (get-financial-goal (goal-id uint))
  (map-get? financial-goals {goal-id: goal-id})
)

(define-read-only (get-portfolio-allocation (client-id uint))
  (map-get? portfolio-allocations {client-id: client-id})
)

(define-read-only (get-investment-performance (client-id uint))
  (map-get? investment-performance {client-id: client-id})
)

(define-read-only (is-authorized-advisor (advisor principal))
  (default-to false (map-get? authorized-advisors advisor))
)

;; Private functions
(define-private (is-authorized)
  (or (is-eq tx-sender contract-owner)
      (is-authorized-advisor tx-sender))
)

(define-private (calculate-goal-progress (current uint) (target uint))
  (if (> target u0)
    (let ((progress (/ (* current u100) target)))
      (if (> progress u100) u100 progress)
    )
    u0
  )
)

;; Public functions
(define-public (add-authorized-advisor (advisor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set authorized-advisors advisor true)
    (ok true)
  )
)

(define-public (remove-authorized-advisor (advisor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-delete authorized-advisors advisor)
    (ok true)
  )
)

(define-public (create-client-profile (name (string-ascii 50)) (age uint) (risk-tolerance uint))
  (let ((client-id (var-get next-client-id)))
    (asserts! (is-authorized) err-not-authorized)
    (asserts! (<= risk-tolerance u10) err-invalid-amount)
    (map-set client-profiles
             {client-id: client-id}
             {advisor: tx-sender, name: name, age: age, risk-tolerance: risk-tolerance, created-at: stacks-block-height})
    (var-set next-client-id (+ client-id u1))
    (ok client-id)
  )
)

(define-public (set-financial-goal (client-id uint) (goal-type (string-ascii 30)) (target-amount uint) (target-date uint))
  (let ((goal-id (var-get next-goal-id))
        (client-profile (unwrap! (get-client-profile client-id) err-not-found)))
    (asserts! (or (is-eq tx-sender (get advisor client-profile)) (is-eq tx-sender contract-owner)) err-not-authorized)
    (asserts! (> target-amount u0) err-invalid-amount)
    (map-set financial-goals
             {goal-id: goal-id}
             {client-id: client-id, goal-type: goal-type, target-amount: target-amount, 
              current-amount: u0, target-date: target-date, status: "active"})
    (var-set next-goal-id (+ goal-id u1))
    (ok goal-id)
  )
)

(define-public (update-goal-progress (goal-id uint) (new-amount uint))
  (let ((goal (unwrap! (get-financial-goal goal-id) err-not-found))
        (client-profile (unwrap! (get-client-profile (get client-id goal)) err-not-found)))
    (asserts! (or (is-eq tx-sender (get advisor client-profile)) (is-eq tx-sender contract-owner)) err-not-authorized)
    (map-set financial-goals
             {goal-id: goal-id}
             (merge goal {current-amount: new-amount}))
    (ok true)
  )
)

(define-public (update-portfolio-allocation (client-id uint) (stocks uint) (bonds uint) (real-estate uint) (cash uint))
  (let ((client-profile (unwrap! (get-client-profile client-id) err-not-found))
        (total-value (+ stocks (+ bonds (+ real-estate cash)))))
    (asserts! (or (is-eq tx-sender (get advisor client-profile)) (is-eq tx-sender contract-owner)) err-not-authorized)
    (asserts! (> total-value u0) err-invalid-amount)
    (map-set portfolio-allocations
             {client-id: client-id}
             {stocks: stocks, bonds: bonds, real-estate: real-estate, cash: cash, total-value: total-value})
    (ok true)
  )
)

(define-public (update-investment-performance (client-id uint) (ytd-return int) (total-return int))
  (let ((client-profile (unwrap! (get-client-profile client-id) err-not-found)))
    (asserts! (or (is-eq tx-sender (get advisor client-profile)) (is-eq tx-sender contract-owner)) err-not-authorized)
    (map-set investment-performance
             {client-id: client-id}
             {ytd-return: ytd-return, total-return: total-return, last-updated: stacks-block-height})
    (ok true)
  )
)

