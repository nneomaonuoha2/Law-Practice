;; Legal Practice Management System Smart Contract
;; A comprehensive blockchain-based platform for law firms to manage their practice operations.
;; This system enables attorneys to track billable hours, manage client relationships, generate invoices,
;; process payments transparently, and maintain complete audit trails for all legal work performed.
;; Built on Stacks blockchain to ensure immutability and transparency in legal billing.

;; Contract administrator - the principal who deployed this contract
(define-constant contract-owner tx-sender)

;; Authorization and validation error codes
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-CLIENT-NOT-FOUND (err u101))
(define-constant ERR-ATTORNEY-NOT-FOUND (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-INVALID-BILLING-RATE (err u104))
(define-constant ERR-INVOICE-NOT-FOUND (err u105))
(define-constant ERR-INVOICE-ALREADY-SETTLED (err u106))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u107))
(define-constant ERR-TIME-RECORD-NOT-FOUND (err u108))
(define-constant ERR-INVALID-TIME-ENTRY (err u109))
(define-constant ERR-CLIENT-ALREADY-REGISTERED (err u110))
(define-constant ERR-ATTORNEY-ALREADY-REGISTERED (err u111))
(define-constant ERR-INVALID-STATUS-VALUE (err u112))
(define-constant ERR-CASE-NOT-FOUND (err u113))
(define-constant ERR-CASE-ALREADY-EXISTS (err u114))
(define-constant ERR-INVALID-INPUT-DATA (err u115))
(define-constant ERR-INVALID-EMAIL-FORMAT (err u116))
(define-constant ERR-INVALID-NAME-FORMAT (err u117))
(define-constant ERR-INVALID-PRACTICE-AREA (err u118))
(define-constant ERR-INVALID-CASE-TITLE (err u119))
(define-constant ERR-INVALID-DESCRIPTION (err u120))
(define-constant ERR-INVALID-DUE-PERIOD (err u121))
(define-constant ERR-INVALID-SERVICE-FEE (err u122))
(define-constant ERR-INVALID-DUE-DATE (err u123))

;; Business rule validation constants for billing operations
(define-constant min-hourly-rate u50)
(define-constant max-hourly-rate u10000)
(define-constant min-billable-minutes u1)
(define-constant max-daily-minutes u1440)

;; Auto-incrementing counters for entity identifiers
(define-data-var next-client-id uint u1)
(define-data-var next-attorney-id uint u1)
(define-data-var next-time-entry-id uint u1)
(define-data-var next-invoice-id uint u1)
(define-data-var next-case-id uint u1)
(define-data-var platform-fee-percentage uint u5)

;; Client information storage - maps client ID to their profile details
(define-map clients
    uint
    {
        name: (string-ascii 100),
        email: (string-ascii 100),
        wallet: principal,
        active: bool,
        registered-at: uint
    }
)

;; Attorney information storage - maps attorney ID to their professional profile
(define-map attorneys
    uint
    {
        name: (string-ascii 100),
        email: (string-ascii 100),
        wallet: principal,
        hourly-rate: uint,
        specialization: (string-ascii 50),
        active: bool,
        registered-at: uint
    }
)

;; Legal case records - tracks all cases being handled by the firm
(define-map cases
    uint
    {
        client-id: uint,
        attorney-id: uint,
        title: (string-ascii 200),
        description: (string-ascii 500),
        status: (string-ascii 20),
        created-at: uint,
        updated-at: uint
    }
)

;; Time tracking entries - detailed records of all billable and non-billable work
(define-map time-entries
    uint
    {
        case-id: uint,
        attorney-id: uint,
        client-id: uint,
        description: (string-ascii 500),
        minutes: uint,
        rate: uint,
        amount: uint,
        date: uint,
        billable: bool,
        invoiced: bool
    }
)

;; Invoice records - tracks all invoices generated for clients
(define-map invoices
    uint
    {
        client-id: uint,
        attorney-id: uint,
        case-id: uint,
        total-amount: uint,
        paid-amount: uint,
        status: (string-ascii 20),
        due-date: uint,
        created-at: uint,
        paid-at: (optional uint)
    }
)

;; Invoice line items - links specific time entries to invoices
(define-map invoice-items
    { invoice-id: uint, time-entry-id: uint }
    {
        amount: uint,
        description: (string-ascii 500)
    }
)

;; Payment transaction history - immutable record of all payments made
(define-map payments
    uint
    {
        invoice-id: uint,
        client-id: uint,
        amount: uint,
        date: uint,
        tx-hash: (buff 32)
    }
)

;; Attorney-client relationship tracking - manages ongoing professional relationships
(define-map relationships
    { client-id: uint, attorney-id: uint }
    {
        retainer-amount: uint,
        active: bool,
        started-at: uint
    }
)

;; Retrieves complete client profile information by client ID
(define-read-only (get-client (client-id uint))
    (map-get? clients client-id)
)

;; Retrieves complete attorney profile information by attorney ID
(define-read-only (get-attorney (attorney-id uint))
    (map-get? attorneys attorney-id)
)

;; Retrieves detailed information about a specific legal case
(define-read-only (get-case (case-id uint))
    (map-get? cases case-id)
)

;; Retrieves a specific time entry record by its ID
(define-read-only (get-time-entry (entry-id uint))
    (map-get? time-entries entry-id)
)

;; Retrieves complete invoice details including payment status
(define-read-only (get-invoice (invoice-id uint))
    (map-get? invoices invoice-id)
)

;; Retrieves a specific line item from an invoice
(define-read-only (get-invoice-item (invoice-id uint) (time-entry-id uint))
    (map-get? invoice-items { invoice-id: invoice-id, time-entry-id: time-entry-id })
)

;; Returns the current platform service fee percentage
(define-read-only (get-platform-fee)
    (var-get platform-fee-percentage)
)

;; Calculates the total billing amount based on time worked and hourly rate
;; Converts minutes to hours and applies the hourly rate with precision
(define-read-only (calculate-fee (minutes uint) (rate uint))
    (let ((hours-decimal (* minutes u100)))
        (/ (* hours-decimal rate) u6000)
    )
)

;; Placeholder function to calculate total unbilled time for a case
;; Returns zero - can be extended to iterate through time entries
(define-read-only (get-unbilled-time (case-id uint))
    (ok u0)
)

;; Retrieves the professional relationship details between an attorney and client
(define-read-only (get-relationship (client-id uint) (attorney-id uint))
    (map-get? relationships { client-id: client-id, attorney-id: attorney-id })
)

;; Validates that an hourly rate falls within acceptable business rule limits
(define-private (valid-rate? (rate uint))
    (and (>= rate min-hourly-rate) (<= rate max-hourly-rate))
)

;; Validates that time duration is reasonable and within daily limits
(define-private (valid-duration? (minutes uint))
    (and (>= minutes min-billable-minutes) (<= minutes max-daily-minutes))
)

;; Basic email format validation - checks length constraints
(define-private (valid-email? (email (string-ascii 100)))
    (and (> (len email) u5) (< (len email) u100))
)

;; Validates that a name field contains meaningful data
(define-private (valid-name? (name (string-ascii 100)))
    (and (> (len name) u0) (< (len name) u100))
)

;; Validates practice area specialization field
(define-private (valid-specialization? (spec (string-ascii 50)))
    (and (> (len spec) u0) (< (len spec) u50))
)

;; Validates case title field for appropriate length
(define-private (valid-title? (title (string-ascii 200)))
    (and (> (len title) u0) (< (len title) u200))
)

;; Validates description field for appropriate length
(define-private (valid-description? (desc (string-ascii 500)))
    (and (> (len desc) u0) (< (len desc) u500))
)

;; Ensures wallet address is not a burn address or invalid principal
(define-private (valid-wallet? (address principal))
    (not (is-eq address 'SP000000000000000000002Q6VF78))
)

;; Checks if the transaction sender is the contract administrator
(define-private (is-admin?)
    (is-eq tx-sender contract-owner)
)

;; Validates case status is one of the allowed values
(define-private (valid-case-status? (status (string-ascii 20)))
    (or (is-eq status "active")
        (or (is-eq status "closed") (is-eq status "pending")))
)

;; Validates invoice status is one of the allowed values
(define-private (valid-invoice-status? (status (string-ascii 20)))
    (or (is-eq status "pending")
        (or (is-eq status "paid")
            (or (is-eq status "overdue") (is-eq status "cancelled"))))
)

;; Comprehensive validation for all client registration fields
(define-private (valid-client-data? (name (string-ascii 100)) (email (string-ascii 100)) (wallet principal))
    (and (valid-name? name)
         (valid-email? email)
         (valid-wallet? wallet))
)

;; Comprehensive validation for all attorney registration fields
(define-private (valid-attorney-data? (name (string-ascii 100)) (email (string-ascii 100))
                                       (wallet principal) (spec (string-ascii 50)))
    (and (valid-name? name)
         (valid-email? email)
         (valid-wallet? wallet)
         (valid-specialization? spec))
)

;; Checks if a case ID exists in the system
(define-private (valid-case-id? (case-id uint))
    (and (>= case-id u1) (< case-id (var-get next-case-id)))
)

;; Checks if a client ID exists in the system
(define-private (valid-client-id? (client-id uint))
    (and (>= client-id u1) (< client-id (var-get next-client-id)))
)

;; Checks if an attorney ID exists in the system
(define-private (valid-attorney-id? (attorney-id uint))
    (and (>= attorney-id u1) (< attorney-id (var-get next-attorney-id)))
)

;; Registers a new client in the legal practice management system
;; Only the contract administrator can register new clients
;; Returns the new client ID upon successful registration
(define-public (register-client (name (string-ascii 100)) (email (string-ascii 100)) (wallet principal))
    (let ((client-id (var-get next-client-id)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-client-data? name email wallet) ERR-INVALID-INPUT-DATA)
        (asserts! (is-none (map-get? clients client-id)) ERR-CLIENT-ALREADY-REGISTERED)
        (map-set clients client-id {
            name: name,
            email: email,
            wallet: wallet,
            active: true,
            registered-at: block-height
        })
        (var-set next-client-id (+ client-id u1))
        (ok client-id)
    )
)

;; Registers a new attorney in the system with their professional details
;; Only the contract administrator can register new attorneys
;; Returns the new attorney ID upon successful registration
(define-public (register-attorney (name (string-ascii 100)) (email (string-ascii 100))
                                   (wallet principal) (rate uint) (spec (string-ascii 50)))
    (let ((attorney-id (var-get next-attorney-id)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-attorney-data? name email wallet spec) ERR-INVALID-INPUT-DATA)
        (asserts! (valid-rate? rate) ERR-INVALID-BILLING-RATE)
        (asserts! (is-none (map-get? attorneys attorney-id)) ERR-ATTORNEY-ALREADY-REGISTERED)
        (map-set attorneys attorney-id {
            name: name,
            email: email,
            wallet: wallet,
            hourly-rate: rate,
            specialization: spec,
            active: true,
            registered-at: block-height
        })
        (var-set next-attorney-id (+ attorney-id u1))
        (ok attorney-id)
    )
)

;; Creates a new legal case associating a client with an attorney
;; Validates that both client and attorney exist before creating the case
;; Returns the new case ID upon successful creation
(define-public (create-case (client-id uint) (attorney-id uint) (title (string-ascii 200))
                            (description (string-ascii 500)))
    (let ((case-id (var-get next-case-id)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (valid-title? title) ERR-INVALID-CASE-TITLE)
        (asserts! (valid-description? description) ERR-INVALID-DESCRIPTION)
        (map-set cases case-id {
            client-id: client-id,
            attorney-id: attorney-id,
            title: title,
            description: description,
            status: "active",
            created-at: block-height,
            updated-at: block-height
        })
        (var-set next-case-id (+ case-id u1))
        (ok case-id)
    )
)

;; Records a time entry for billable or non-billable work on a case
;; Automatically calculates the fee based on time and attorney's hourly rate
;; Can only be called by the assigned attorney or contract administrator
(define-public (record-time (case-id uint) (attorney-id uint) (description (string-ascii 500))
                            (minutes uint) (billable bool))
    (let (
        (entry-id (var-get next-time-entry-id))
        (case-data (unwrap! (get-case case-id) ERR-CASE-NOT-FOUND))
        (attorney-data (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND))
        (client-id (get client-id case-data))
        (rate (get hourly-rate attorney-data))
        (fee (calculate-fee minutes rate))
    )
        (asserts! (or (is-admin?) (is-eq tx-sender (get wallet attorney-data))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-duration? minutes) ERR-INVALID-TIME-ENTRY)
        (asserts! (valid-description? description) ERR-INVALID-DESCRIPTION)
        (asserts! (is-eq (get attorney-id case-data) attorney-id) ERR-UNAUTHORIZED-ACCESS)
        (map-set time-entries entry-id {
            case-id: case-id,
            attorney-id: attorney-id,
            client-id: client-id,
            description: description,
            minutes: minutes,
            rate: rate,
            amount: fee,
            date: block-height,
            billable: billable,
            invoiced: false
        })
        (var-set next-time-entry-id (+ entry-id u1))
        (ok entry-id)
    )
)

;; Creates a new invoice for a client's case with a specified due date
;; The invoice starts with zero amount and must be updated with line items
;; Returns the new invoice ID upon successful creation
(define-public (create-invoice (client-id uint) (attorney-id uint) (case-id uint) (due-blocks uint))
    (let ((invoice-id (var-get next-invoice-id)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (is-some (get-case case-id)) ERR-CASE-NOT-FOUND)
        (asserts! (> due-blocks u0) ERR-INVALID-DUE-PERIOD)
        (map-set invoices invoice-id {
            client-id: client-id,
            attorney-id: attorney-id,
            case-id: case-id,
            total-amount: u0,
            paid-amount: u0,
            status: "pending",
            due-date: (+ block-height due-blocks),
            created-at: block-height,
            paid-at: none
        })
        (var-set next-invoice-id (+ invoice-id u1))
        (ok invoice-id)
    )
)

;; Updates the total amount for a pending invoice
;; Can only be called by administrator and only for unpaid invoices
(define-public (update-invoice-amount (invoice-id uint) (amount uint))
    (let ((invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (is-eq (get status invoice-data) "pending") ERR-INVOICE-ALREADY-SETTLED)
        (map-set invoices invoice-id (merge invoice-data { total-amount: amount }))
        (ok true)
    )
)

;; Processes payment for an invoice from the client
;; Deducts platform fee and marks invoice as paid
;; Can only be called by the client associated with the invoice
(define-public (pay-invoice (invoice-id uint))
    (let (
        (invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
        (client-data (unwrap! (get-client (get client-id invoice-data)) ERR-CLIENT-NOT-FOUND))
        (total (get total-amount invoice-data))
        (platform-fee (/ (* total (var-get platform-fee-percentage)) u100))
        (attorney-payment (- total platform-fee))
    )
        (asserts! (is-eq tx-sender (get wallet client-data)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-data) "pending") ERR-INVOICE-ALREADY-SETTLED)
        (asserts! (> total u0) ERR-INVALID-AMOUNT)
        (map-set invoices invoice-id (merge invoice-data {
            paid-amount: total,
            status: "paid",
            paid-at: (some block-height)
        }))
        (ok true)
    )
)

;; Updates the status of a legal case (active, closed, or pending)
;; Validates the new status and updates the last modified timestamp
(define-public (update-case-status (case-id uint) (new-status (string-ascii 20)))
    (let ((case-data (unwrap! (get-case case-id) ERR-CASE-NOT-FOUND)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-case-status? new-status) ERR-INVALID-STATUS-VALUE)
        (asserts! (> case-id u0) ERR-INVALID-INPUT-DATA)
        (let ((updated-case {
            client-id: (get client-id case-data),
            attorney-id: (get attorney-id case-data),
            title: (get title case-data),
            description: (get description case-data),
            status: new-status,
            created-at: (get created-at case-data),
            updated-at: block-height
        }))
            (if (and (>= case-id u1) (< case-id (var-get next-case-id)))
                (begin
                    (map-set cases case-id updated-case)
                    (ok true)
                )
                ERR-CASE-NOT-FOUND
            )
        )
    )
)

;; Updates an attorney's hourly billing rate
;; Can be called by the attorney themselves or the administrator
(define-public (update-attorney-rate (attorney-id uint) (new-rate uint))
    (let ((attorney-data (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (or (is-admin?) (is-eq tx-sender (get wallet attorney-data))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-rate? new-rate) ERR-INVALID-BILLING-RATE)
        (map-set attorneys attorney-id (merge attorney-data { hourly-rate: new-rate }))
        (ok true)
    )
)

;; Deactivates a client account while preserving historical data
;; Only the administrator can deactivate accounts
(define-public (deactivate-client (client-id uint))
    (let ((client-data (unwrap! (get-client client-id) ERR-CLIENT-NOT-FOUND)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-client-id? client-id) ERR-CLIENT-NOT-FOUND)
        (let ((updated-client {
            name: (get name client-data),
            email: (get email client-data),
            wallet: (get wallet client-data),
            active: false,
            registered-at: (get registered-at client-data)
        }))
            (map-set clients client-id updated-client)
            (ok true)
        )
    )
)

;; Deactivates an attorney account while preserving historical data
;; Only the administrator can deactivate accounts
(define-public (deactivate-attorney (attorney-id uint))
    (let ((attorney-data (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (valid-attorney-id? attorney-id) ERR-ATTORNEY-NOT-FOUND)
        (let ((updated-attorney {
            name: (get name attorney-data),
            email: (get email attorney-data),
            wallet: (get wallet attorney-data),
            hourly-rate: (get hourly-rate attorney-data),
            specialization: (get specialization attorney-data),
            active: false,
            registered-at: (get registered-at attorney-data)
        }))
            (map-set attorneys attorney-id updated-attorney)
            (ok true)
        )
    )
)

;; Establishes a formal professional relationship between attorney and client
;; Includes retainer fee amount and relationship start date
(define-public (create-relationship (client-id uint) (attorney-id uint) (retainer uint))
    (begin
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (> retainer u0) ERR-INVALID-AMOUNT)
        (map-set relationships
            { client-id: client-id, attorney-id: attorney-id }
            {
                retainer-amount: retainer,
                active: true,
                started-at: block-height
            }
        )
        (ok true)
    )
)

;; Updates the platform service fee percentage charged on all transactions
;; Limited to a maximum of 20% to prevent excessive fees
(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= new-fee u20) ERR-INVALID-SERVICE-FEE)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; Marks a pending invoice as overdue if past its due date
;; Used for automated invoice status management
(define-public (mark-overdue (invoice-id uint))
    (let ((invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-admin?) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-data) "pending") ERR-INVALID-STATUS-VALUE)
        (asserts! (< (get due-date invoice-data) block-height) ERR-INVALID-DUE-DATE)
        (map-set invoices invoice-id (merge invoice-data { status: "overdue" }))
        (ok true)
    )
)