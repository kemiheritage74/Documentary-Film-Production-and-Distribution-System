;; Documentary Film Registry Contract
;; Manages registration and metadata for documentary film projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-FILM-NOT-FOUND (err u101))
(define-constant ERR-FILM-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INVALID-STATUS (err u104))

;; Data Variables
(define-data-var next-film-id uint u1)

;; Data Maps
(define-map films
  { film-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    director: principal,
    production-company: (optional (string-ascii 100)),
    estimated-budget: uint,
    genre: (string-ascii 50),
    target-audience: (string-ascii 50),
    production-status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    is-active: bool
  }
)

(define-map film-permissions
  { film-id: uint, user: principal }
  {
    can-edit: bool,
    can-manage-funding: bool,
    can-manage-rights: bool,
    granted-at: uint,
    granted-by: principal
  }
)

(define-map user-films
  { user: principal, film-id: uint }
  { role: (string-ascii 20) }
)

;; Private Functions
(define-private (is-film-owner (film-id uint) (user principal))
  (match (map-get? films { film-id: film-id })
    film-data (is-eq (get director film-data) user)
    false
  )
)

(define-private (has-film-permission (film-id uint) (user principal) (permission (string-ascii 20)))
  (match (map-get? film-permissions { film-id: film-id, user: user })
    permissions
    (if (is-eq permission "edit")
      (get can-edit permissions)
      (if (is-eq permission "funding")
        (get can-manage-funding permissions)
        (if (is-eq permission "rights")
          (get can-manage-rights permissions)
          false
        )
      )
    )
    false
  )
)

(define-private (validate-production-status (status (string-ascii 20)))
  (or
    (is-eq status "development")
    (or
      (is-eq status "pre-production")
      (or
        (is-eq status "production")
        (or
          (is-eq status "post-production")
          (or
            (is-eq status "distribution")
            (is-eq status "completed")
          )
        )
      )
    )
  )
)

;; Public Functions

;; Register a new documentary film project
(define-public (register-film
  (title (string-ascii 100))
  (description (string-ascii 500))
  (estimated-budget uint)
  (genre (string-ascii 50))
  (target-audience (string-ascii 50))
)
  (let
    (
      (film-id (var-get next-film-id))
      (current-block block-height)
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> estimated-budget u0) ERR-INVALID-INPUT)

    ;; Create film record
    (map-set films
      { film-id: film-id }
      {
        title: title,
        description: description,
        director: tx-sender,
        production-company: none,
        estimated-budget: estimated-budget,
        genre: genre,
        target-audience: target-audience,
        production-status: "development",
        created-at: current-block,
        updated-at: current-block,
        is-active: true
      }
    )

    ;; Set director permissions
    (map-set film-permissions
      { film-id: film-id, user: tx-sender }
      {
        can-edit: true,
        can-manage-funding: true,
        can-manage-rights: true,
        granted-at: current-block,
        granted-by: tx-sender
      }
    )

    ;; Add to user films
    (map-set user-films
      { user: tx-sender, film-id: film-id }
      { role: "director" }
    )

    ;; Increment film ID counter
    (var-set next-film-id (+ film-id u1))

    (ok film-id)
  )
)

;; Update film metadata (only by owner or authorized users)
(define-public (update-film-metadata
  (film-id uint)
  (title (optional (string-ascii 100)))
  (description (optional (string-ascii 500)))
  (production-company (optional (string-ascii 100)))
  (genre (optional (string-ascii 50)))
  (target-audience (optional (string-ascii 50)))
)
  (let
    (
      (film-data (unwrap! (map-get? films { film-id: film-id }) ERR-FILM-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization
    (asserts!
      (or
        (is-film-owner film-id tx-sender)
        (has-film-permission film-id tx-sender "edit")
      )
      ERR-NOT-AUTHORIZED
    )

    ;; Update film data
    (map-set films
      { film-id: film-id }
      (merge film-data {
        title: (default-to (get title film-data) title),
        description: (default-to (get description film-data) description),
        production-company: (if (is-some production-company) production-company (get production-company film-data)),
        genre: (default-to (get genre film-data) genre),
        target-audience: (default-to (get target-audience film-data) target-audience),
        updated-at: current-block
      })
    )

    (ok true)
  )
)

;; Update production status
(define-public (update-production-status (film-id uint) (new-status (string-ascii 20)))
  (let
    (
      (film-data (unwrap! (map-get? films { film-id: film-id }) ERR-FILM-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check authorization
    (asserts!
      (or
        (is-film-owner film-id tx-sender)
        (has-film-permission film-id tx-sender "edit")
      )
      ERR-NOT-AUTHORIZED
    )

    ;; Validate status
    (asserts! (validate-production-status new-status) ERR-INVALID-STATUS)

    ;; Update status
    (map-set films
      { film-id: film-id }
      (merge film-data {
        production-status: new-status,
        updated-at: current-block
      })
    )

    (ok true)
  )
)

;; Grant permissions to another user
(define-public (grant-permissions
  (film-id uint)
  (user principal)
  (can-edit bool)
  (can-manage-funding bool)
  (can-manage-rights bool)
  (role (string-ascii 20))
)
  (let
    (
      (current-block block-height)
    )
    ;; Check if caller is film owner
    (asserts! (is-film-owner film-id tx-sender) ERR-NOT-AUTHORIZED)

    ;; Verify film exists
    (asserts! (is-some (map-get? films { film-id: film-id })) ERR-FILM-NOT-FOUND)

    ;; Set permissions
    (map-set film-permissions
      { film-id: film-id, user: user }
      {
        can-edit: can-edit,
        can-manage-funding: can-manage-funding,
        can-manage-rights: can-manage-rights,
        granted-at: current-block,
        granted-by: tx-sender
      }
    )

    ;; Add to user films
    (map-set user-films
      { user: user, film-id: film-id }
      { role: role }
    )

    (ok true)
  )
)

;; Revoke permissions from a user
(define-public (revoke-permissions (film-id uint) (user principal))
  (begin
    ;; Check if caller is film owner
    (asserts! (is-film-owner film-id tx-sender) ERR-NOT-AUTHORIZED)

    ;; Verify film exists
    (asserts! (is-some (map-get? films { film-id: film-id })) ERR-FILM-NOT-FOUND)

    ;; Remove permissions
    (map-delete film-permissions { film-id: film-id, user: user })
    (map-delete user-films { user: user, film-id: film-id })

    (ok true)
  )
)

;; Deactivate a film project
(define-public (deactivate-film (film-id uint))
  (let
    (
      (film-data (unwrap! (map-get? films { film-id: film-id }) ERR-FILM-NOT-FOUND))
      (current-block block-height)
    )
    ;; Check if caller is film owner
    (asserts! (is-film-owner film-id tx-sender) ERR-NOT-AUTHORIZED)

    ;; Update film status
    (map-set films
      { film-id: film-id }
      (merge film-data {
        is-active: false,
        updated-at: current-block
      })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get film details
(define-read-only (get-film (film-id uint))
  (map-get? films { film-id: film-id })
)

;; Get film permissions for a user
(define-read-only (get-film-permissions (film-id uint) (user principal))
  (map-get? film-permissions { film-id: film-id, user: user })
)

;; Get user role in a film
(define-read-only (get-user-role (user principal) (film-id uint))
  (map-get? user-films { user: user, film-id: film-id })
)

;; Check if user can perform action on film
(define-read-only (can-user-perform-action (film-id uint) (user principal) (action (string-ascii 20)))
  (or
    (is-film-owner film-id user)
    (has-film-permission film-id user action)
  )
)

;; Get next film ID
(define-read-only (get-next-film-id)
  (var-get next-film-id)
)

;; Get film count
(define-read-only (get-film-count)
  (- (var-get next-film-id) u1)
)
