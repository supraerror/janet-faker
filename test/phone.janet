(import ../faker/core)
(import ../faker/phone)

(core/seed! 4)
(loop [_ :range [0 50]]
  (def n (phone/number))
  (assert (>= (length (filter |(<= 48 $ 57) n)) 10) "at least 10 digits"))
(assert (peg/match ~(* "+" :d+ -1) (phone/number :style :international)) "international")

(defn luhn? [s]
  (var total 0)
  (eachp [i c] (reverse s)
    (def d (- c 48))
    (def x (if (odd? i) (* 2 d) d))
    (+= total (if (> x 9) (- x 9) x)))
  (zero? (% total 10)))
(loop [_ :range [0 50]]
  (def i (phone/imei))
  (assert (= 15 (length i)) "imei length")
  (assert (luhn? i) "imei luhn"))

(core/with-locale :fr
  (assert (peg/match ~(* "0" :d (4 (* " " (2 :d))) -1) (phone/number)) "fr phone")
  (assert (string/has-prefix? "+33 " (phone/number :style :international)) "fr international"))
