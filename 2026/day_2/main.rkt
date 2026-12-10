#lang racket
(require racket/generator)
(require racket/trace)

;; this is a really bad way of solving this but idc... i wanna use the generators

(define g
  (infinite-generator
    (yield "r") ;; 1
    (yield "o") ;; 2
    (yield "y") ;; 3
    (yield "g") ;; 4
    (yield "b") ;; 5
    (yield "v"))) ;; 6


;; (define raw-input (port->string (open-input-file "input.txt") #:close? #t))

(define raw-input "roygbv") ;; 11.
;; (define raw-input "vbgyor") ;; 30.
;; (define raw-input "vvvvvv") ;; 35.


(define input
  (filter (lambda (s) (and (not (string=? s "")) (not (string=? s "\n")))) (string-split raw-input "")))

(foldl (lambda (cur acc)
         (let (
               [tape (if (= cur (first acc)) (g) (first acc))]
               [distance_moved (second acc)]
               [(third acc)]
               [t (fourth acc)])
           (if
             (string=? c cur)
             (list (+ n 1) (g) 0 (cons d t))
             (list (+ n 1) (g) (+ d 1) t))))
       (list 0 (g) 0 '())
       input)
