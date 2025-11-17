;; SkillPath - Decentralized Learning Management System
;; A blockchain-based LMS for creating courses, tracking progress, and issuing verifiable certificates

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-enrolled (err u102))
(define-constant err-not-enrolled (err u103))
(define-constant err-invalid-progress (err u104))
(define-constant err-course-exists (err u105))
(define-constant err-insufficient-payment (err u106))
(define-constant err-already-completed (err u107))
(define-constant err-unauthorized (err u108))

;; Data Variables
(define-data-var course-counter uint u0)
(define-data-var total-enrollments uint u0)
(define-data-var total-certificates uint u0)

;; Data Maps
(define-map courses
    uint
    {
        instructor: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        price: uint,
        total-lessons: uint,
        active: bool,
        created-at: uint
    }
)

(define-map enrollments
    {course-id: uint, student: principal}
    {
        enrolled-at: uint,
        progress: uint,
        completed: bool,
        certificate-issued: bool
    }
)

(define-map certificates
    {course-id: uint, student: principal}
    {
        issued-at: uint,
        course-title: (string-ascii 100),
        instructor: principal
    }
)

(define-map instructor-courses principal (list 50 uint))
(define-map student-enrollments principal (list 100 uint))

;; Public Functions

;; Create a new course
(define-public (create-course (title (string-ascii 100)) (description (string-ascii 500)) 
                              (price uint) (total-lessons uint))
    (let
        (
            (course-id (+ (var-get course-counter) u1))
            (current-courses (default-to (list) (map-get? instructor-courses tx-sender)))
        )
        (asserts! (> total-lessons u0) err-invalid-progress)
        (map-set courses course-id
            {
                instructor: tx-sender,
                title: title,
                description: description,
                price: price,
                total-lessons: total-lessons,
                active: true,
                created-at: stacks-block-height
            }
        )
        (map-set instructor-courses tx-sender (unwrap-panic (as-max-len? (append current-courses course-id) u50)))
        (var-set course-counter course-id)
        (ok course-id)
    )
)

;; Enroll in a course
(define-public (enroll-in-course (course-id uint))
    (let
        (
            (course (unwrap! (map-get? courses course-id) err-not-found))
            (price (get price course))
            (existing-enrollment (map-get? enrollments {course-id: course-id, student: tx-sender}))
            (current-enrollments (default-to (list) (map-get? student-enrollments tx-sender)))
        )
        (asserts! (is-none existing-enrollment) err-already-enrolled)
        (asserts! (get active course) err-unauthorized)
        
        (if (> price u0)
            (try! (stx-transfer? price tx-sender (get instructor course)))
            true
        )
        
        (map-set enrollments {course-id: course-id, student: tx-sender}
            {
                enrolled-at: stacks-block-height,
                progress: u0,
                completed: false,
                certificate-issued: false
            }
        )
        (map-set student-enrollments tx-sender (unwrap-panic (as-max-len? (append current-enrollments course-id) u100)))
        (var-set total-enrollments (+ (var-get total-enrollments) u1))
        (ok true)
    )
)

;; Update learning progress
(define-public (update-progress (course-id uint) (lessons-completed uint))
    (let
        (
            (course (unwrap! (map-get? courses course-id) err-not-found))
            (enrollment (unwrap! (map-get? enrollments {course-id: course-id, student: tx-sender}) err-not-enrolled))
        )
        (asserts! (<= lessons-completed (get total-lessons course)) err-invalid-progress)
        (asserts! (not (get completed enrollment)) err-already-completed)
        
        (map-set enrollments {course-id: course-id, student: tx-sender}
            (merge enrollment {progress: lessons-completed})
        )
        (ok true)
    )
)

;; Complete course and request certificate
(define-public (complete-course (course-id uint))
    (let
        (
            (course (unwrap! (map-get? courses course-id) err-not-found))
            (enrollment (unwrap! (map-get? enrollments {course-id: course-id, student: tx-sender}) err-not-enrolled))
        )
        (asserts! (>= (get progress enrollment) (get total-lessons course)) err-invalid-progress)
        (asserts! (not (get completed enrollment)) err-already-completed)
        
        (map-set enrollments {course-id: course-id, student: tx-sender}
            (merge enrollment {completed: true})
        )
        (ok true)
    )
)

;; Issue certificate (instructor only)
(define-public (issue-certificate (course-id uint) (student principal))
    (let
        (
            (course (unwrap! (map-get? courses course-id) err-not-found))
            (enrollment (unwrap! (map-get? enrollments {course-id: course-id, student: student}) err-not-enrolled))
        )
        (asserts! (is-eq tx-sender (get instructor course)) err-unauthorized)
        (asserts! (get completed enrollment) err-invalid-progress)
        (asserts! (not (get certificate-issued enrollment)) err-already-completed)
        
        (map-set certificates {course-id: course-id, student: student}
            {
                issued-at: stacks-block-height,
                course-title: (get title course),
                instructor: tx-sender
            }
        )
        (map-set enrollments {course-id: course-id, student: student}
            (merge enrollment {certificate-issued: true})
        )
        (var-set total-certificates (+ (var-get total-certificates) u1))
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-course-details (course-id uint))
    (ok (map-get? courses course-id))
)

(define-read-only (get-enrollment-status (course-id uint) (student principal))
    (ok (map-get? enrollments {course-id: course-id, student: student}))
)

(define-read-only (get-certificate (course-id uint) (student principal))
    (ok (map-get? certificates {course-id: course-id, student: student}))
)

(define-read-only (get-instructor-courses (instructor principal))
    (ok (map-get? instructor-courses instructor))
)

(define-read-only (get-student-enrollments (student principal))
    (ok (map-get? student-enrollments student))
)

(define-read-only (get-total-certificates)
    (ok (var-get total-certificates))
)