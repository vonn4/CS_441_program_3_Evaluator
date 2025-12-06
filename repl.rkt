#lang racket

(require "result.rkt"
         "evaluator.rkt")

(provide repl)

;; User can type: quit
(define (quit? x)
  (eq? x 'quit))

(define (repl env)
  (display "> ")
  (flush-output)

  ;; Read user input
  (define raw (read))

  ;; If input is quoted, unwrap it:
  ;; '(num 5) → (num 5)
  (define expr
    (if (and (list? raw) (equal? (first raw) 'quote))
        (second raw)
        raw))

  (cond
    ;; Quit command
    [(quit? expr)
     (displayln "Goodbye!")]

    ;; Otherwise evaluate
    [else
     (define result (eval-expr expr env))

     (cond
       [(success? result)
        (define payload (success-payload result))
        (printf "Success: ~a\n" (first payload))
        (printf "State: ~a\n" (second payload))
        (repl (second payload))]

       [(failure? result)
        (define payload (failure-payload result))
        (printf "Failure: ~a\n" (first payload))
        (printf "State: ~a\n" (second payload))
        (repl (second payload))])]))
