#lang racket

(provide empty-env
         lookup-id
         extend-env
         update-env
         remove-id)

;; Immutable environment represented as an association list
(define empty-env '())

;; lookup-id : symbol env -> value or #f if missing
(define (lookup-id name env)
  (cond
    [(null? env) #f]
    [(equal? (caar env) name) (cdar env)]
    [else (lookup-id name (cdr env))]))

;; extend-env : symbol value env -> new-env
(define (extend-env name value env)
  (cons (cons name value) env))

;; update-env : symbol value env -> new-env
(define (update-env name new-value env)
  (cond
    [(null? env) env]
    [(equal? (caar env) name)
     (cons (cons name new-value) (cdr env))]
    [else
     (cons (car env) (update-env name new-value (cdr env)))]))

;; remove-id : symbol env -> env without binding
(define (remove-id name env)
  (cond
    [(null? env) env]
    [(equal? (caar env) name)
     (cdr env)]
    [else
     (cons (car env) (remove-id name (cdr env)))]))
