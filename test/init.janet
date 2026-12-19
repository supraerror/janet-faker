(import ../faker)

(faker/seed! 42)
(def a [(faker/person/full-name) (faker/lorem/sentence) (faker/string/uuid)])
(faker/seed! 42)
(def b [(faker/person/full-name) (faker/lorem/sentence) (faker/string/uuid)])
(assert (= a b) "the whole library is reproducible from one seed")

(def s (faker/fake "Hello {{person.first-name}}, you live in {{ location.city }}!"))
(assert (peg/match ~(* "Hello " (some (if-not "," 1)) ", you live in " (some (if-not "!" 1)) "!" -1) s) "fake template")
(assert (= "no tags" (faker/fake "no tags")) "plain text")
(assert (not (first (protect (faker/fake "{{nope.nope}}")))) "unknown generator raises")
(assert (not (first (protect (faker/fake "{{seed!}}")))) "bare core names are not generators")
