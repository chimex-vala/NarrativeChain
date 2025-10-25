;; title: NarrativeChain
;; version: 1.0.0
;; summary: Community-driven narrative framework for fiction creation
;; description: A decentralized platform for collaborative storytelling where community members
;;              can create stories, contribute chapters, vote on contributions, and build narratives together.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-story-locked (err u105))
(define-constant err-already-voted (err u106))

;; Data Variables
(define-data-var story-counter uint u0)
(define-data-var chapter-counter uint u0)

;; Data Maps
;; Stories: track narrative projects
(define-map stories
    { story-id: uint }
    {
        title: (string-ascii 100),
        creator: principal,
        description: (string-utf8 500),
        genre: (string-ascii 50),
        created-at: uint,
        is-open: bool,
        chapter-count: uint,
        total-votes: uint
    }
)

;; Chapters: individual contributions to stories
(define-map chapters
    { chapter-id: uint }
    {
        story-id: uint,
        author: principal,
        content-hash: (string-ascii 64),  ;; IPFS hash or similar
        chapter-number: uint,
        title: (string-ascii 100),
        created-at: uint,
        votes: uint,
        is-approved: bool
    }
)

;; Story contributors: track who contributed to each story
(define-map story-contributors
    { story-id: uint, contributor: principal }
    { chapter-count: uint, total-votes: uint }
)

;; Chapter votes: track voting on chapters
(define-map chapter-votes
    { chapter-id: uint, voter: principal }
    { voted: bool, timestamp: uint }
)

;; Story authors: track original story creators
(define-map story-authors
    { author: principal }
    { story-count: uint, total-contributions: uint }
)

;; Public Functions

;; Create a new story
(define-public (create-story (title (string-ascii 100))
                             (description (string-utf8 500))
                             (genre (string-ascii 50)))
    (let
        (
            (new-story-id (+ (var-get story-counter) u1))
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)

        ;; Create the story
        (map-set stories
            { story-id: new-story-id }
            {
                title: title,
                creator: tx-sender,
                description: description,
                genre: genre,
                created-at: stacks-block-height,
                is-open: true,
                chapter-count: u0,
                total-votes: u0
            }
        )

        ;; Update story counter
        (var-set story-counter new-story-id)

        ;; Update author stats
        (match (map-get? story-authors { author: tx-sender })
            author-data (map-set story-authors
                { author: tx-sender }
                {
                    story-count: (+ (get story-count author-data) u1),
                    total-contributions: (get total-contributions author-data)
                }
            )
            (map-set story-authors
                { author: tx-sender }
                { story-count: u1, total-contributions: u0 }
            )
        )

        (ok new-story-id)
    )
)

;; Add a chapter to a story
(define-public (add-chapter (story-id uint)
                           (title (string-ascii 100))
                           (content-hash (string-ascii 64)))
    (let
        (
            (story (unwrap! (map-get? stories { story-id: story-id }) err-not-found))
            (new-chapter-id (+ (var-get chapter-counter) u1))
            (new-chapter-number (+ (get chapter-count story) u1))
        )
        ;; Validate story is open
        (asserts! (get is-open story) err-story-locked)

        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len content-hash) u0) err-invalid-input)

        ;; Create the chapter
        (map-set chapters
            { chapter-id: new-chapter-id }
            {
                story-id: story-id,
                author: tx-sender,
                content-hash: content-hash,
                chapter-number: new-chapter-number,
                title: title,
                created-at: stacks-block-height,
                votes: u0,
                is-approved: false
            }
        )

        ;; Update chapter counter
        (var-set chapter-counter new-chapter-id)

        ;; Update story chapter count
        (map-set stories
            { story-id: story-id }
            (merge story { chapter-count: new-chapter-number })
        )

        ;; Update contributor stats
        (match (map-get? story-contributors { story-id: story-id, contributor: tx-sender })
            contrib-data (map-set story-contributors
                { story-id: story-id, contributor: tx-sender }
                {
                    chapter-count: (+ (get chapter-count contrib-data) u1),
                    total-votes: (get total-votes contrib-data)
                }
            )
            (map-set story-contributors
                { story-id: story-id, contributor: tx-sender }
                { chapter-count: u1, total-votes: u0 }
            )
        )

        ;; Update author stats
        (match (map-get? story-authors { author: tx-sender })
            author-data (map-set story-authors
                { author: tx-sender }
                {
                    story-count: (get story-count author-data),
                    total-contributions: (+ (get total-contributions author-data) u1)
                }
            )
            (map-set story-authors
                { author: tx-sender }
                { story-count: u0, total-contributions: u1 }
            )
        )

        (ok new-chapter-id)
    )
)

;; Vote on a chapter
(define-public (vote-chapter (chapter-id uint))
    (let
        (
            (chapter (unwrap! (map-get? chapters { chapter-id: chapter-id }) err-not-found))
            (story-id (get story-id chapter))
            (story (unwrap! (map-get? stories { story-id: story-id }) err-not-found))
        )
        ;; Check if already voted
        (asserts! (is-none (map-get? chapter-votes { chapter-id: chapter-id, voter: tx-sender }))
                  err-already-voted)

        ;; Record vote
        (map-set chapter-votes
            { chapter-id: chapter-id, voter: tx-sender }
            { voted: true, timestamp: stacks-block-height }
        )

        ;; Update chapter votes
        (map-set chapters
            { chapter-id: chapter-id }
            (merge chapter { votes: (+ (get votes chapter) u1) })
        )

        ;; Update story total votes
        (map-set stories
            { story-id: story-id }
            (merge story { total-votes: (+ (get total-votes story) u1) })
        )

        ;; Update contributor votes
        (match (map-get? story-contributors { story-id: story-id, contributor: (get author chapter) })
            contrib-data (map-set story-contributors
                { story-id: story-id, contributor: (get author chapter) }
                {
                    chapter-count: (get chapter-count contrib-data),
                    total-votes: (+ (get total-votes contrib-data) u1)
                }
            )
            true  ;; Should always exist if chapter exists
        )

        (ok true)
    )
)

;; Approve a chapter (story creator only)
(define-public (approve-chapter (chapter-id uint))
    (let
        (
            (chapter (unwrap! (map-get? chapters { chapter-id: chapter-id }) err-not-found))
            (story (unwrap! (map-get? stories { story-id: (get story-id chapter) }) err-not-found))
        )
        ;; Only story creator can approve
        (asserts! (is-eq tx-sender (get creator story)) err-unauthorized)

        ;; Update chapter approval status
        (map-set chapters
            { chapter-id: chapter-id }
            (merge chapter { is-approved: true })
        )

        (ok true)
    )
)

;; Toggle story open/closed status (creator only)
(define-public (toggle-story-status (story-id uint))
    (let
        (
            (story (unwrap! (map-get? stories { story-id: story-id }) err-not-found))
        )
        ;; Only creator can toggle
        (asserts! (is-eq tx-sender (get creator story)) err-unauthorized)

        ;; Toggle status
        (map-set stories
            { story-id: story-id }
            (merge story { is-open: (not (get is-open story)) })
        )

        (ok true)
    )
)

;; Read-only Functions

;; Get story details
(define-read-only (get-story (story-id uint))
    (ok (map-get? stories { story-id: story-id }))
)

;; Get chapter details
(define-read-only (get-chapter (chapter-id uint))
    (ok (map-get? chapters { chapter-id: chapter-id }))
)

;; Get contributor stats for a story
(define-read-only (get-contributor-stats (story-id uint) (contributor principal))
    (ok (map-get? story-contributors { story-id: story-id, contributor: contributor }))
)

;; Get author stats
(define-read-only (get-author-stats (author principal))
    (ok (map-get? story-authors { author: author }))
)

;; Check if user voted on a chapter
(define-read-only (has-voted (chapter-id uint) (voter principal))
    (ok (is-some (map-get? chapter-votes { chapter-id: chapter-id, voter: voter })))
)

;; Get total story count
(define-read-only (get-story-count)
    (ok (var-get story-counter))
)

;; Get total chapter count
(define-read-only (get-chapter-count)
    (ok (var-get chapter-counter))
)

;; Check if story is open
(define-read-only (is-story-open (story-id uint))
    (match (map-get? stories { story-id: story-id })
        story (ok (get is-open story))
        err-not-found
    )
)

;; Check if chapter is approved
(define-read-only (is-chapter-approved (chapter-id uint))
    (match (map-get? chapters { chapter-id: chapter-id })
        chapter (ok (get is-approved chapter))
        err-not-found
    )
)
