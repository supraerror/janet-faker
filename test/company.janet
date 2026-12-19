(import ../faker/core)
(import ../faker/company)

(core/seed! 12)
(loop [_ :range [0 50]]
  (def n (company/name))
  (assert (and (not (empty? n)) (not (string/find "{" n))) "name filled"))
(assert (= 3 (length (string/split " " (company/buzz-phrase)))) "buzz phrase")
(assert (string? (company/catch-phrase)) "catch phrase")
(core/with-locale :fr
  (assert (index-of (company/company-suffix) ["SARL" "SA" "SAS" "EURL" "SCOP" "et Associés"]) "fr suffix")
  (assert (string? (company/catch-phrase)) "fr catch phrase falls back to en"))
