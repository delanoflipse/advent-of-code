#lang racket
;; Usage: ./run.sh [input-file]  (defaults to input.txt)

(define (var? x) (or (eq? x 'acc) (number? x)))
(define (op? x) (memq x '(+ -)))
(define (cmp? x) (memq x '(< >)))

(define (tokenize line)
  (port->list read (open-input-string line)))

(define (compile-line line)
  (match (tokenize line)
    ;; acc = acc + 5
    [(list 'acc '= (? var? a) (? op? op) (? var? b))
     `(set! acc (,op ,a ,b))]

    ;; acc = acc + 5 if acc < 10
    [(list 'acc '= (? var? a) (? op? op) (? var? b)
           'if 'acc (? cmp? cmp) (? number? n))
     `(when (,cmp acc ,n)
        (set! acc (,op ,a ,b)))]

    [_ (error 'compile-line "invalid line: ~a" line)]))

;; Compile the whole file to one program and eval it in a fresh namespace
(define (run path)
  (define lines (filter non-empty-string? (map string-trim (file->lines path))))
  (eval `(let ([acc 2026]) ,@(map compile-line lines) acc)
        (make-base-namespace)))

(module+ main
  (define args (current-command-line-arguments))
  (define path (if (> (vector-length args) 0) (vector-ref args 0) "input.txt"))
  (printf "solution1: ~a\n" (run path)))
