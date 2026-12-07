#lang racket

(struct rel-const (name pos) #:transparent)
(struct rel-offset (name delta ref) #:transparent)
(struct rel-between (name ref1 ref2) #:transparent)

(define (parse-line s)
  (match s
    [(regexp #px"([A-Z]+) is at ([0-9]+),([0-9]+)" (list _ name x y))
     (define coord (make-rectangular (string->number x) (string->number y)))
     (rel-const name coord)]
    [(regexp #px"([A-Z]+) is ([+-]?[0-9]+),([+-]?[0-9]+) from ([A-Z]+)" (list _ name dx dy ref))
     (define delta (make-rectangular (string->number dx) (string->number dy)))
     (rel-offset name delta ref)
     ]
    [(regexp #px"([A-Z]+) is between ([A-Z]+) and ([A-Z]+)" (list _ name ref1 ref2))
     (rel-between name ref1 ref2)
    ]
    [_ (error "Invalid line format" s)]))

(define lines (port->lines))
(define rules (map parse-line lines))

; Gauss-Jordan elimination, not mine, pulled from somewhere.
(define (rref! eqs)
  (for ([e (in-list eqs)])
    (define p (for/first ([(r v) (in-hash e)] #:when (and r (not (zero? v)))) r))
    (when p
      (define c (hash-ref e p))
      (for ([(x v) (in-hash e)])
        (hash-set! e x (/ v c)))
      (for ([f (in-list eqs)]
            #:when (and (not (eq? f e)) (not (zero? (hash-ref f p 0)))))
        (define c (hash-ref f p))
        (for ([(x v) (in-hash e)] #:unless (zero? v))
          (define nv (- (hash-ref f x 0) (* v c)))
          (if (zero? nv) (hash-remove! f x) (hash-set! f x nv)))))))

(define (rule-to-eq r)
  ; Equations are phrased in form like a*x + b*y + c = 0
  ; In particular:
  ;   x = c -> x - c = 0
  ;   x = y + c -> x - y - c = 0
  ;   x = (y + z)/2 -> 2*x - y - z = 0
  (define h (make-hash))
  (define (term! n c) (hash-set! h n c))
  (match r
    [(rel-offset name delta ref)
      (term! name 1) (term! ref -1) (term! #f (- delta))]
    [(rel-between name ref1 ref2)
      (term! name 2) (term! ref1 -1) (term! ref2 -1)]
    [(rel-const name pos)
      (term! name 1) (term! #f (- pos))])
  h)

(define eqs (map rule-to-eq rules))
(rref! eqs)

(define (get-val eqs var)
  (define row (findf (λ (e) (hash-has-key? e var)) eqs))
  (hash-ref row #f -1))
(define (print-coord c) (printf "~a,~a\n" (real-part c) (imag-part c)))
(print-coord (get-val eqs "SHOVEL"))
(print-coord (get-val eqs "X"))
