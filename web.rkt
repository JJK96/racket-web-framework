#lang racket

(require web-server/dispatch web-server/servlet web-server/servlet-env)
(require syntax/parse (for-syntax syntax/parse))
(require (for-syntax racket/base))

(provide start route (all-from-out web-server/dispatch))

(begin-for-syntax 
    (define routes '(
                     [else (lambda (req) (response/output (lambda (out) (display "404" out))))]))
    

    (define (add-route route)
        (set! routes (cons route routes)))

    (define-syntax-class element
        #:attributes (type name)
        (pattern str:string
            #:with type #'str
            #:with name #'str)
        (pattern [t:id name:id]
            #:with type #'(t))
        (pattern name:id
            #:with type #'(string-arg))))

(define-syntax (route stx)
    (syntax-parse stx
        [(_ (e:element ...) body ...+) 
         (with-syntax ([(var ...)
                        (filter (lambda (name) (not (string? (syntax-e name))))
                                (syntax->list #'(e.name ...)))])
            (add-route #'[(e.type ...) 
                          (lambda (req var ...) 
                              (define output (begin body ...))
                              (response/output (lambda (out) (display output out))))])
            #''())]))

(define-syntax (start stx)
    (with-syntax ([(route ...)
                   routes])
        (define res 
          #'(begin
                (define-values (dispatch-url generate-url)
                    (dispatch-rules route ...))
                (serve/servlet dispatch-url #:servlet-regexp #rx"")))
        ;(print res)
        res))
