;; title: property-and-lease-registry
;; summary: Registers properties, leases, tenants, and rent schedules.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_PROPERTY_EXISTS u101)
(define-constant ERR_PROPERTY_UNKNOWN u102)
(define-constant ERR_LEASE_UNKNOWN u103)

(define-data-var registry-admin principal tx-sender)
(define-data-var next-property-id uint u1)
(define-data-var next-lease-id uint u1)

(define-map properties
  { id: uint }
  { owner: principal,
    external-id: (string-ascii 32),
    address-line1: (string-ascii 64),
    address-line2: (string-ascii 64),
    city: (string-ascii 32),
    country: (string-ascii 32),
    active: bool })

(define-map leases
  { id: uint }
  { property-id: uint,
    tenant: principal,
    start-period: uint,
    end-period: uint,
    rent-amount: uint,
    currency-code: (string-ascii 8),
    schedule: (string-ascii 16),
    active: bool })

(define-private (is-admin (who principal))
  (is-eq who (var-get registry-admin)))

(define-private (only-admin)
  (if (is-admin tx-sender)
      (ok true)
      (err ERR_UNAUTHORIZED)))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set registry-admin new-admin)
    (ok true)))

(define-public (register-property
    (external-id (string-ascii 32))
    (address-line1 (string-ascii 64))
    (address-line2 (string-ascii 64))
    (city (string-ascii 32))
    (country (string-ascii 32)))
  (let ((pid (var-get next-property-id)))
    (if (is-some (map-get? properties { id: pid }))
        (err ERR_PROPERTY_EXISTS)
        (begin
          (map-set properties
            { id: pid }
            { owner: tx-sender,
              external-id: external-id,
              address-line1: address-line1,
              address-line2: address-line2,
              city: city,
              country: country,
              active: true })
          (var-set next-property-id (+ pid u1))
          (ok pid)))))

(define-public (set-property-active
    (property-id uint)
    (active bool))
  (begin
    (try! (only-admin))
    (match (map-get? properties { id: property-id })
      prop
      (begin
        (map-set properties
          { id: property-id }
          { owner: (get owner prop),
            external-id: (get external-id prop),
            address-line1: (get address-line1 prop),
            address-line2: (get address-line2 prop),
            city: (get city prop),
            country: (get country prop),
            active: active })
        (ok true))
      (err ERR_PROPERTY_UNKNOWN))))

(define-public (create-lease
    (property-id uint)
    (tenant principal)
    (start-period uint)
    (end-period uint)
    (rent-amount uint)
    (currency-code (string-ascii 8))
    (schedule (string-ascii 16)))
  (match (map-get? properties { id: property-id })
    prop
    (if (not (is-eq (get owner prop) tx-sender))
        (err ERR_UNAUTHORIZED)
        (let ((lid (var-get next-lease-id)))
          (begin
            (map-set leases
              { id: lid }
              { property-id: property-id,
                tenant: tenant,
                start-period: start-period,
                end-period: end-period,
                rent-amount: rent-amount,
                currency-code: currency-code,
                schedule: schedule,
                active: true })
            (var-set next-lease-id (+ lid u1))
            (ok lid))))
    (err ERR_PROPERTY_UNKNOWN)))

(define-public (set-lease-active
    (lease-id uint)
    (active bool))
  (match (map-get? leases { id: lease-id })
    lease
    (if (not (is-eq tx-sender (var-get registry-admin)))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set leases
            { id: lease-id }
            { property-id: (get property-id lease),
              tenant: (get tenant lease),
              start-period: (get start-period lease),
              end-period: (get end-period lease),
              rent-amount: (get rent-amount lease),
              currency-code: (get currency-code lease),
              schedule: (get schedule lease),
              active: active })
          (ok true)))
    (err ERR_LEASE_UNKNOWN)))

(define-read-only (get-property (property-id uint))
  (map-get? properties { id: property-id }))

(define-read-only (get-lease (lease-id uint))
  (map-get? leases { id: lease-id }))

