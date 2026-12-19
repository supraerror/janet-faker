(import ../faker/core)
(import ../faker/number)

(core/seed! 7)
(loop [_ :range [0 500]]
  (def n (number/int :min -5 :max 5))
  (assert (and (int? n) (>= n -5) (<= n 5)) "int in range"))

(loop [_ :range [0 500]]
  (def f (number/float :min 10 :max 20 :fraction-digits 2))
  (assert (and (>= f 10) (<= f 20)) "float in range")
  (assert (= f (/ (math/round (* f 100)) 100)) "two fraction digits"))

(assert (not (first (protect (number/int :min 5 :max 1)))) "min > max raises")

# default range is wider than a 32 bit int
(loop [_ :range [0 100]]
  (def n (number/int))
  (assert (and (= n (math/floor n)) (>= n 0) (<= n math/int-max)) "default range"))
(def big (number/int :min 1e12 :max 2e12))
(assert (and (>= big 1e12) (<= big 2e12)) "big range")

(assert (= "ff" (number/hex :min 255 :max 255)) "hex")
(assert (= "17" (number/octal :min 15 :max 15)) "octal")
(assert (= "1010" (number/binary :min 10 :max 10)) "binary")
(assert (= "0" (number/binary :min 0 :max 0)) "binary zero")
(assert (= "-ff" (number/hex :min -255 :max -255)) "negative hex")
(assert (= "-17" (number/octal :min -15 :max -15)) "negative octal")
(assert (= "-101" (number/binary :min -5 :max -5)) "negative binary")
(assert (= "10000000000000" (number/hex :min (math/pow 2 52) :max (math/pow 2 52))) "hex of a 53 bit number")
