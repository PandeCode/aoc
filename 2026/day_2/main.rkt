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
               [n (first acc)]
               [c (second acc)]
               [v cur])
           (if
             (string=? c cur)
             (list (+ n 1) c)
             (list (+ n 1) (g)))))
       (list 0 (g))
       input)


1
