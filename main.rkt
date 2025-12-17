#lang racket
(require "web.rkt")

(route ("api" "v1" "books" (number-arg num))
  (~a "Contents of book: " num))

(start)
