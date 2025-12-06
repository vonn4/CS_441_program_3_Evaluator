#lang racket

(provide success
         failure
         success?
         failure?
         success-payload
         failure-payload
         from-success
         from-failure)

(struct success (payload) #:transparent)
(struct failure (payload) #:transparent)

(define (from-success default r)
  (cond [(success? r) (success-payload r)]
        [else default]))

(define (from-failure default r)
  (cond [(failure? r) (failure-payload r)]
        [else default]))
