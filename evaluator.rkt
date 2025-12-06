#lang racket

(require "result.rkt"
         "environment.rkt")

(provide eval-expr)

;;----------------------------------------------------------
;; Safe division (Result-based)
;;----------------------------------------------------------
(define (safe-div x y env)
  (if (= y 0)
      (failure (list "division by zero" env))
      (success (list (/ x y) env))))

;;----------------------------------------------------------
;; eval-expr : Expr Env -> (success (list value env)) | failure
;;----------------------------------------------------------
(define (eval-expr expr env)
  (cond
    ;; ------------------------------------------------------
    ;; Numbers: (num n)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'num))
     (success (list (second expr) env))]

    ;; ------------------------------------------------------
    ;; Identifiers: (id a)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'id))
     (let* ([name (second expr)]
            [value (lookup-id name env)])
       (cond
         [(false? value)
          (failure (list (format "identifier ~a not defined" name)
                         env))]
         [(equal? value 'undefined)
          (failure (list (format "identifier ~a is undefined" name)
                         env))]
         [else
          (success (list value env))]))]

    ;; ------------------------------------------------------
    ;; (define a)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'define)
          (= (length expr) 2))
     (let ([name (second expr)])
       (if (not (false? (lookup-id name env)))
           (failure (list (format "identifier ~a already defined" name)
                          env))
           (success (list 'ok (extend-env name 'undefined env)))))]


    ;; ------------------------------------------------------
    ;; (define a expr)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'define)
          (= (length expr) 3))
     (let ([name (second expr)]
           [rhs  (third expr)])
       (if (not (false? (lookup-id name env)))
           (failure (list (format "identifier ~a already defined" name)
                          env))
           (let ([res (eval-expr rhs env)])
             (if (failure? res)
                 res
                 (let* ([payload (success-payload res)]
                        [value   (first payload)]
                        [new-env (second payload)])
                   (success (list value
                                  (extend-env name value new-env))))))))]


    ;; ------------------------------------------------------
    ;; (assign a expr)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'assign))
     (let* ([name (second expr)]
            [value (lookup-id name env)])
       (cond
         [(false? value)
          (failure (list (format "identifier ~a not defined" name)
                         env))]

         [(not (equal? value 'undefined))
          (failure (list (format "identifier ~a already has a value and cannot be reassigned"
                                 name)
                         env))]

         [else
          (let ([res (eval-expr (third expr) env)])
            (if (failure? res)
                res
                (let* ([payload (success-payload res)]
                       [val (first payload)]
                       [new-env (second payload)])
                  (success (list val
                                 (update-env name val new-env))))))]))]


    ;; ------------------------------------------------------
    ;; (remove a)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (equal? (first expr) 'remove))
     (let ([name (second expr)])
       (if (false? (lookup-id name env))
           (failure (list (format "remove ~a: identifier not defined, ignoring" name)
                          env))
           (success (list 'ok (remove-id name env)))))]


    ;; ------------------------------------------------------
    ;; Arithmetic expressions
    ;; (add ...), (sub ...), (mult ...), (div ...)
    ;; ------------------------------------------------------
    [(and (list? expr)
          (member (first expr) '(add sub mult div)))
     (let* ([x (eval-expr (second expr) env)]
            [env1 (second (if (success? x)
                              (success-payload x)
                              (failure-payload x)))]
            [y (eval-expr (third expr) env1)]
            [env2 (second (if (success? y)
                              (success-payload y)
                              (failure-payload y)))])
       (cond
         [(failure? x) x]
         [(failure? y) y]

         [(equal? (first expr) 'add)
          (success (list (+ (first (success-payload x))
                            (first (success-payload y)))
                         env2))]

         [(equal? (first expr) 'sub)
          (success (list (- (first (success-payload x))
                            (first (success-payload y)))
                         env2))]

         [(equal? (first expr) 'mult)
          (success (list (* (first (success-payload x))
                            (first (success-payload y)))
                         env2))]

         [(equal? (first expr) 'div)
          (safe-div (first (success-payload x))
                    (first (success-payload y))
                    env2)]))]


    ;; ------------------------------------------------------
    ;; Unknown expression
    ;; ------------------------------------------------------
    [else
     (failure (list "unknown expression" env))]))
