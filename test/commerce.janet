(import ../faker/core)
(import ../faker/commerce)

(core/seed! 23)
(assert (= 3 (length (string/split " " (commerce/product-name)))) "product name")
(assert (string? (commerce/department)) "department")
(def p (commerce/price :min 5 :max 10 :symbol "€"))
(assert (<= 5 (scan-number (string/slice p (length "€"))) 10) "price")
(assert (= "12" (commerce/price :min 12 :max 12 :dec 0)) "price dec 0")

(loop [_ :range [0 50]]
  (def digits (string/replace-all "-" "" (commerce/isbn)))
  (assert (= 13 (length digits)) "isbn length")
  (var total 0)
  (eachp [i c] digits (+= total (* (- c 48) (if (even? i) 1 3))))
  (assert (zero? (% total 10)) "isbn check digit"))

(core/with-locale :fr
  (assert (string? (commerce/product-name)) "fr product falls back to en"))
