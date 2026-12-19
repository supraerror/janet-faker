(import ../faker/core)
(import ../faker/finance)

(core/seed! 17)
(assert (peg/match ~(* (8 :d) -1) (finance/account-number)) "account number")
(assert (peg/match ~(* (6 :d) -1) (finance/pin :length 6)) "pin")
(def a (finance/amount :min 10 :max 20 :symbol "$"))
(assert (peg/match ~(* "$" :d+ "." (2 :d) -1) a) "amount format")
(assert (<= 10 (scan-number (string/slice a 1)) 20) "amount range")
(assert (= 3 (length (finance/currency-code))) "currency code")
(assert (index-of (finance/transaction-type) ["deposit" "withdrawal" "payment" "invoice"]) "transaction type")

(defn luhn? [s]
  (var total 0)
  (eachp [i c] (reverse s)
    (def d (- c 48))
    (def x (if (odd? i) (* 2 d) d))
    (+= total (if (> x 9) (- x 9) x)))
  (zero? (% total 10)))
(loop [_ :range [0 100]]
  (assert (luhn? (finance/credit-card-number)) "card passes luhn"))
(assert (string/has-prefix? "4" (finance/credit-card-number :issuer :visa)) "visa")
(assert (= 15 (length (finance/credit-card-number :issuer :amex))) "amex length")
(assert (= 3 (length (finance/credit-card-cvv))) "cvv")

(defn iban-valid? [s]
  (def r (string (string/slice s 4) (string/slice s 0 4)))
  (var m 0)
  (each c r
    (def v (if (<= 65 c 90) (- c 55) (- c 48)))
    (set m (% (+ (* m (if (> v 9) 100 10)) v) 97)))
  (= m 1))
(loop [_ :range [0 100]]
  (assert (iban-valid? (finance/iban)) "iban checksum"))
(def be (finance/iban :country-code "BE"))
(assert (and (string/has-prefix? "BE" be) (= 16 (length be))) "BE iban")
(assert (peg/match ~(* "FR" :d :d (some (* " " (between 1 4 :d))) -1) (finance/iban :country-code "FR" :formatted true)) "formatted")
(assert (peg/match ~(* (4 (range "AZ")) (2 (range "AZ")) (2 :w) (? (3 :w)) -1) (finance/bic)) "bic")

# national check digits, as strict validators check them
(defn num [s] (scan-number s))
(loop [_ :range [0 200]]
  (def be (finance/iban :country-code "BE"))
  (def c (% (num (string/slice be 4 14)) 97))
  (assert (= (num (string/slice be 14)) (if (zero? c) 97 c)) "BE national check")
  (def fr (finance/iban :country-code "FR"))
  (assert (zero? (% (+ (* 89 (num (string/slice fr 4 9))) (* 15 (num (string/slice fr 9 14)))
                       (* 3 (num (string/slice fr 14 25))) (num (string/slice fr 25)))
                    97)) "FR RIB key")
  (def es (finance/iban :country-code "ES"))
  (defn es-digit [ds]
    (def r (- 11 (% (sum (map * (map |(- $ 48) ds) [1 2 4 8 5 10 9 7 3 6])) 11)))
    (case r 11 0 10 1 r))
  (assert (= (string (es-digit (string "00" (string/slice es 4 12))) (es-digit (string/slice es 14)))
             (string/slice es 12 14)) "ES check digits")
  (assert (peg/match ~(* "NL" :d :d (4 (range "AZ")) (10 :d) -1) (finance/iban :country-code "NL")) "NL format")
  (assert (iban-valid? (finance/iban)) "iban checksum"))
(assert (= 24 (length (finance/iban :country-code "ES"))) "ES length")
(assert (= 27 (length (finance/iban :country-code "FR"))) "FR length")
(assert (not (first (protect (finance/iban :country-code "IT")))) "unsupported country")
