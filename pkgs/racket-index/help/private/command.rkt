#lang racket/base

(require racket/cmdline
         racket/list
         racket/string
         raco/command-name
         "search.rkt"
         "family.rkt")

(define language-family #f)
;; The service requested by the user, either
;; #f or 'list-families
(define action #f)

;; Minimal command-line arguments, the query string can contain all
;; kinds of magic.
(command-line
 #:program (short-program+command-name)
 #:once-each
 [("-f" "--family") name ("Navigate documentation as language family <name>"
                          "or the best found match to <name>. When there are"
                          "no search terms, open the root documentation page")
                    (set! language-family name)]
 #:once-any
 ["--list-families" "Print the list of declared language families."
                    (set! action 'list-families)]
 #:handlers
 (lambda (_ . ts)
   (cond
     [(eq? action 'list-families)
      (define families (get-language-families))
      (cond
        [(null? families)
         (eprintf "~a: there are no language family definitions.\n"
                  (short-program+command-name))]
        [else
         (for ([family (in-list families)])
           (cond
             [(hash-ref family 'family) => displayln]
             [else
              (eprintf "~a: `language-family` definition has no `family` field\n"
                       (short-program+command-name))]))])]
     [else
      (define family-name (get-family-name language-family
                                           #:who (string->symbol (short-program+command-name))))
      (if (null? ts)
          (send-language-family-page family-name)
          (perform-search (string-append* (add-between ts " ")) #:language-family family-name))]))
 '("search-terms")
 (lambda (help-str)
   (display help-str)
   (display " See the search page for the syntax of queries\n")
   (exit 0)))

(module test racket/base)
