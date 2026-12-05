(use-modules (ice-9 rdelim))
(use-modules (ice-9 string-fun))
(use-modules (srfi srfi-171))

(define (digit-replace num f t)
  (define num-str (number->string num))
  (define replaced (string-replace-substring num-str f t))
  (string->number replaced))

(define (rebase num) (string->number (number->string num 8)))

(define (parse raw)
  (define s (string-trim-right (string-trim raw #\[) #\]))
  (cond
    ((string=? s "oct") rebase)
    ((string=? s "bksp") (lambda (x) (quotient x 10)))
    ((string-prefix? "*" s)  (lambda (x) (* x (string->number (substring s 1)))))
    ((string-prefix? "/" s)  (lambda (x) (quotient x (string->number (substring s 1)))))
    ((string-contains s "->")
      (define index (string-index s #\>))
      (define left (substring s 0 (- index 1)))
      (define right (substring s (+ index 1)))
      (lambda (x) (digit-replace x left right)))
    (else (lambda (x) (+ (* x 10) (string->number s))))))

(define (part1 parsed value d)
  (if (= d 0)
      value
      (list
        value
        (map (lambda (f) (part1 parsed (f value) (- d 1))) parsed))))

(define (part2 parsed value seen)
  (cond
    ((hash-ref seen value) 0)
    ((> value 9999) 0)
    (else
      (hash-set! seen value #t)
      (list
        value
        (map (lambda (f) (part2 parsed (f value) seen)) parsed)))))

(define (flatten lst)
  (list-transduce tflatten lst))

(define (digest tree)
  (list-transduce (compose tflatten (tdelete-duplicates))
                  +
                  tree))

(define input (read-line))
(define tokens (string-split input #\space))
(define parsed (map parse tokens))
(display (digest (part1 parsed 0 3)))
(newline)
(display (digest (part2 parsed 0 (make-hash-table))))
(newline)
