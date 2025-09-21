
;; title: CourseSelect
;; version: 1.0.0
;; summary: A collaborative system for educational pathway development and academic offering selection
;; description: Smart contract for managing courses, student enrollments, and educational pathways on Stacks blockchain

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_CAPACITY_FULL (err u422))
(define-constant ERR_NOT_ENROLLED (err u403))

;; data vars
;;
(define-data-var next-course-id uint u1)
(define-data-var next-pathway-id uint u1)

;; data maps
;;
;; Course information
(define-map courses
  { course-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    instructor: principal,
    capacity: uint,
    enrolled-count: uint,
    credits: uint,
    is-active: bool,
    created-at: uint
  }
)

;; Student enrollments
(define-map enrollments
  { student: principal, course-id: uint }
  {
    enrolled-at: uint,
    completed: bool,
    grade: (optional (string-ascii 2))
  }
)

;; Educational pathways
(define-map pathways
  { pathway-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    required-courses: (list 20 uint),
    creator: principal,
    is-active: bool,
    created-at: uint
  }
)

;; Student pathway progress
(define-map student-pathways
  { student: principal, pathway-id: uint }
  {
    enrolled-at: uint,
    completed-courses: (list 20 uint),
    is-completed: bool
  }
)

;; Instructor permissions
(define-map instructors
  { instructor: principal }
  {
    approved: bool,
    approved-by: principal,
    approved-at: uint
  }
)

;; public functions
;;

;; Course Management Functions
(define-public (create-course (title (string-ascii 100)) (description (string-ascii 500)) (capacity uint) (credits uint))
  (let
    (
      (course-id (var-get next-course-id))
    )
    (asserts! (> capacity u0) ERR_INVALID_INPUT)
    (asserts! (> credits u0) ERR_INVALID_INPUT)
    (asserts! (> (len title) u0) ERR_INVALID_INPUT)

    (map-set courses
      { course-id: course-id }
      {
        title: title,
        description: description,
        instructor: tx-sender,
        capacity: capacity,
        enrolled-count: u0,
        credits: credits,
        is-active: true,
        created-at: block-height
      }
    )

    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

(define-public (update-course (course-id uint) (title (string-ascii 100)) (description (string-ascii 500)) (capacity uint) (credits uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) ERR_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get instructor course)) ERR_UNAUTHORIZED)
    (asserts! (> capacity u0) ERR_INVALID_INPUT)
    (asserts! (> credits u0) ERR_INVALID_INPUT)
    (asserts! (>= capacity (get enrolled-count course)) ERR_INVALID_INPUT)

    (map-set courses
      { course-id: course-id }
      (merge course {
        title: title,
        description: description,
        capacity: capacity,
        credits: credits
      })
    )
    (ok true)
  )
)

(define-public (deactivate-course (course-id uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) ERR_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender (get instructor course)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)

    (map-set courses
      { course-id: course-id }
      (merge course { is-active: false })
    )
    (ok true)
  )
)

;; Enrollment Functions
(define-public (enroll-in-course (course-id uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) ERR_NOT_FOUND))
      (existing-enrollment (map-get? enrollments { student: tx-sender, course-id: course-id }))
    )
    (asserts! (get is-active course) ERR_NOT_FOUND)
    (asserts! (is-none existing-enrollment) ERR_ALREADY_EXISTS)
    (asserts! (< (get enrolled-count course) (get capacity course)) ERR_CAPACITY_FULL)

    (map-set enrollments
      { student: tx-sender, course-id: course-id }
      {
        enrolled-at: block-height,
        completed: false,
        grade: none
      }
    )

    (map-set courses
      { course-id: course-id }
      (merge course { enrolled-count: (+ (get enrolled-count course) u1) })
    )
    (ok true)
  )
)

(define-public (withdraw-from-course (course-id uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) ERR_NOT_FOUND))
      (enrollment (unwrap! (map-get? enrollments { student: tx-sender, course-id: course-id }) ERR_NOT_ENROLLED))
    )
    (asserts! (not (get completed enrollment)) ERR_UNAUTHORIZED)

    (map-delete enrollments { student: tx-sender, course-id: course-id })

    (map-set courses
      { course-id: course-id }
      (merge course { enrolled-count: (- (get enrolled-count course) u1) })
    )
    (ok true)
  )
)

(define-public (complete-course (student principal) (course-id uint) (grade (string-ascii 2)))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) ERR_NOT_FOUND))
      (enrollment (unwrap! (map-get? enrollments { student: student, course-id: course-id }) ERR_NOT_ENROLLED))
    )
    (asserts! (is-eq tx-sender (get instructor course)) ERR_UNAUTHORIZED)
    (asserts! (not (get completed enrollment)) ERR_INVALID_INPUT)

    (map-set enrollments
      { student: student, course-id: course-id }
      (merge enrollment {
        completed: true,
        grade: (some grade)
      })
    )
    (ok true)
  )
)

;; Pathway Management Functions
(define-public (create-pathway (name (string-ascii 100)) (description (string-ascii 500)) (required-courses (list 20 uint)))
  (let
    (
      (pathway-id (var-get next-pathway-id))
    )
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len required-courses) u0) ERR_INVALID_INPUT)

    (map-set pathways
      { pathway-id: pathway-id }
      {
        name: name,
        description: description,
        required-courses: required-courses,
        creator: tx-sender,
        is-active: true,
        created-at: block-height
      }
    )

    (var-set next-pathway-id (+ pathway-id u1))
    (ok pathway-id)
  )
)

(define-public (enroll-in-pathway (pathway-id uint))
  (let
    (
      (pathway (unwrap! (map-get? pathways { pathway-id: pathway-id }) ERR_NOT_FOUND))
      (existing-enrollment (map-get? student-pathways { student: tx-sender, pathway-id: pathway-id }))
    )
    (asserts! (get is-active pathway) ERR_NOT_FOUND)
    (asserts! (is-none existing-enrollment) ERR_ALREADY_EXISTS)

    (map-set student-pathways
      { student: tx-sender, pathway-id: pathway-id }
      {
        enrolled-at: block-height,
        completed-courses: (list),
        is-completed: false
      }
    )
    (ok true)
  )
)

;; Instructor Management
(define-public (approve-instructor (instructor principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)

    (map-set instructors
      { instructor: instructor }
      {
        approved: true,
        approved-by: tx-sender,
        approved-at: block-height
      }
    )
    (ok true)
  )
)

;; read only functions
;;

(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-enrollment (student principal) (course-id uint))
  (map-get? enrollments { student: student, course-id: course-id })
)

(define-read-only (get-pathway (pathway-id uint))
  (map-get? pathways { pathway-id: pathway-id })
)

(define-read-only (get-student-pathway (student principal) (pathway-id uint))
  (map-get? student-pathways { student: student, pathway-id: pathway-id })
)

(define-read-only (is-enrolled (student principal) (course-id uint))
  (is-some (map-get? enrollments { student: student, course-id: course-id }))
)

(define-read-only (get-instructor-status (instructor principal))
  (map-get? instructors { instructor: instructor })
)

(define-read-only (get-next-course-id)
  (var-get next-course-id)
)

(define-read-only (get-next-pathway-id)
  (var-get next-pathway-id)
)

;; private functions
;;

(define-private (is-course-in-list (course-id uint) (course-list (list 20 uint)))
  (is-some (index-of course-list course-id))
)

