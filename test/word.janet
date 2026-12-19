(import ../faker/core)
(import ../faker/word)

(core/seed! 8)
(each f [word/adjective word/adverb word/noun word/verb word/conjunction
         word/interjection word/preposition word/sample]
  (assert (and (string? (f)) (not (empty? (f)))) "word kind"))
(assert (= 4 (length (string/split " " (word/words 4)))) "words")
