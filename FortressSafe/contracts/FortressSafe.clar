;; FortressSafe - Military-Grade Asset Protection
;; Secure your wealth in an impenetrable digital fortress with sentinel backup

(define-data-var fortress-commander principal tx-sender)

;; Defense parameters
(define-constant MIN-SIEGE-DURATION u144)
(define-constant MAX-SIEGE-DURATION u52560)
(define-constant MIN-BREACH-WINDOW u144)
(define-constant DEFAULT-BREACH-WINDOW u4320)

;; Sentinel status
(define-constant SENTINEL-DEPLOYED u1)
(define-constant SENTINEL-STANDBY u0)

;; Fortress registry
(define-map fortresses
    { commander: principal }
    {
        treasury: uint,
        siege-end: uint,
        siege-length: uint,
        sentinel: (optional principal),
        sentinel-status: uint,
        breach-window: uint,
        last-patrol: uint
    }
)

;; Defense errors
(define-constant ERR-ACCESS-BREACH (err u100))
(define-constant ERR-FORTRESS-MISSING (err u101))
(define-constant ERR-FORTRESS-EXISTS (err u102))
(define-constant ERR-UNDER-SIEGE (err u103))
(define-constant ERR-WINDOW-CLOSED (err u104))
(define-constant ERR-TREASURY-DEPLETED (err u105))
(define-constant ERR-INVALID-SIEGE (err u106))
(define-constant ERR-INVALID-EXTENSION (err u107))
(define-constant ERR-NO-SENTINEL (err u109))
(define-constant ERR-SENTINEL-INACTIVE (err u110))

;; Intelligence functions
(define-read-only (get-fortress-status (commander principal))
    (map-get? fortresses { commander: commander })
)

(define-read-only (is-siege-over (commander principal))
    (match (get-fortress-status commander)
        fortress (>= block-height (get siege-end fortress))
        false
    )
)

(define-read-only (siege-countdown (commander principal))
    (match (get-fortress-status commander)
        fortress (if (>= block-height (get siege-end fortress))
                u0
                (- (get siege-end fortress) block-height))
        u0
    )
)

(define-read-only (can-sentinel-breach (commander principal) (sentinel principal))
    (match (get-fortress-status commander)
        fortress (let (
            (window-end (+ (get siege-end fortress) (get breach-window fortress)))
            (patrol-gap (- block-height (get last-patrol fortress)))
        )
        (and
            (is-eq (some sentinel) (get sentinel fortress))
            (is-eq (get sentinel-status fortress) SENTINEL-DEPLOYED)
            (or (>= block-height window-end)
                (>= patrol-gap (get breach-window fortress)))
        ))
        false
    )
)

;; Command functions
(define-public (build-fortress (siege-length uint) (sentinel (optional principal)) (breach-window uint))
    (let (
        (siege-end (+ block-height siege-length))
        (final-window (if (< breach-window MIN-BREACH-WINDOW) DEFAULT-BREACH-WINDOW breach-window))
    )
    (asserts! (is-none (get-fortress-status tx-sender)) ERR-FORTRESS-EXISTS)
    (asserts! (and (>= siege-length MIN-SIEGE-DURATION) (<= siege-length MAX-SIEGE-DURATION)) ERR-INVALID-SIEGE)
    
    (ok (map-set fortresses
        { commander: tx-sender }
        {
            treasury: u0,
            siege-end: siege-end,
            siege-length: siege-length,
            sentinel: sentinel,
            sentinel-status: (if (is-some sentinel) SENTINEL-DEPLOYED SENTINEL-STANDBY),
            breach-window: final-window,
            last-patrol: block-height
        }
    ))
    )
)

(define-public (reinforce-siege (extra-blocks uint))
    (let (
        (fortress (unwrap! (get-fortress-status tx-sender) ERR-FORTRESS-MISSING))
        (new-end (+ (get siege-end fortress) extra-blocks))
        (new-length (+ (get siege-length fortress) extra-blocks))
    )
    (asserts! (>= extra-blocks MIN-SIEGE-DURATION) ERR-INVALID-EXTENSION)
    (asserts! (<= new-length MAX-SIEGE-DURATION) ERR-INVALID-SIEGE)
    
    (ok (map-set fortresses
        { commander: tx-sender }
        (merge fortress {
            siege-end: new-end,
            siege-length: new-length,
            last-patrol: block-height
        })
    ))
    )
)

(define-public (assign-sentinel (new-sentinel (optional principal)))
    (let (
        (fortress (unwrap! (get-fortress-status tx-sender) ERR-FORTRESS-MISSING))
    )
    (ok (map-set fortresses
        { commander: tx-sender }
        (merge fortress {
            sentinel: new-sentinel,
            sentinel-status: (if (is-some new-sentinel) SENTINEL-DEPLOYED SENTINEL-STANDBY),
            last-patrol: block-height
        })
    ))
    )
)

(define-public (deposit-treasury (amount uint))
    (let (
        (fortress (unwrap! (get-fortress-status tx-sender) ERR-FORTRESS-MISSING))
    )
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok (map-set fortresses
        { commander: tx-sender }
        (merge fortress {
            treasury: (+ (get treasury fortress) amount),
            last-patrol: block-height
        })
    ))
    )
)

(define-public (withdraw-treasury (amount uint))
    (let (
        (fortress (unwrap! (get-fortress-status tx-sender) ERR-FORTRESS-MISSING))
    )
    (asserts! (>= block-height (get siege-end fortress)) ERR-UNDER-SIEGE)
    (asserts! (<= amount (get treasury fortress)) ERR-TREASURY-DEPLETED)
    
    (try! (as-contract (stx-transfer? amount tx-sender contract-caller)))
    (ok (map-set fortresses
        { commander: tx-sender }
        (merge fortress {
            treasury: (- (get treasury fortress) amount),
            last-patrol: block-height
        })
    ))
    )
)

(define-public (sentinel-breach (commander principal))
    (let (
        (fortress (unwrap! (get-fortress-status commander) ERR-FORTRESS-MISSING))
        (window-end (+ (get siege-end fortress) (get breach-window fortress)))
        (patrol-gap (- block-height (get last-patrol fortress)))
    )
    (asserts! (is-some (get sentinel fortress)) ERR-NO-SENTINEL)
    (asserts! (is-eq (some tx-sender) (get sentinel fortress)) ERR-ACCESS-BREACH)
    (asserts! (is-eq (get sentinel-status fortress) SENTINEL-DEPLOYED) ERR-SENTINEL-INACTIVE)
    (asserts! (or (>= block-height window-end)
                  (>= patrol-gap (get breach-window fortress))) ERR-UNDER-SIEGE)
    
    (try! (as-contract (stx-transfer? (get treasury fortress) tx-sender contract-caller)))
    (ok (map-delete fortresses { commander: commander }))
    )
)

(define-public (patrol)
    (let (
        (fortress (unwrap! (get-fortress-status tx-sender) ERR-FORTRESS-MISSING))
    )
    (ok (map-set fortresses
        { commander: tx-sender }
        (merge fortress { last-patrol: block-height })
    ))
    )
)