(import ../faker/core)
(import ../faker/string :as s)

(core/seed! 3)
(assert (peg/match ~(* (5 (range "az")) -1) (s/alpha :length 5 :casing :lower)) "alpha lower")
(assert (peg/match ~(* (8 (range "AZ")) -1) (s/alpha :length 8 :casing :upper)) "alpha upper")
(assert (peg/match ~(* (12 :w) -1) (s/alphanumeric :length 12)) "alphanumeric")
(assert (peg/match ~(* (6 :d) -1) (s/numeric :length 6)) "numeric")
(loop [_ :range [0 100]]
  (assert (not= (chr "0") (first (s/numeric :length 3 :allow-leading-zeros false))) "no leading zero"))
(assert (peg/match ~(* "0x" (4 :h) -1) (s/hexadecimal :length 4)) "hexadecimal")
(assert (= 10 (length (s/sample))) "sample")

(def uuid-peg (peg/compile ~(* (8 :h) "-" (4 :h) "-4" (3 :h) "-" (set "89ab") (3 :h) "-" (12 :h) -1)))
(loop [_ :range [0 50]]
  (assert (peg/match uuid-peg (s/uuid)) "uuid v4"))
(assert (= 21 (length (s/nanoid))) "nanoid")
(assert (= 3 (length (s/symbol :length 3))) "symbol")
(assert (= "" (s/numeric :length 0 :allow-leading-zeros false)) "numeric length 0")
