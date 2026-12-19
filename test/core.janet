(import ../faker/core :as c)

(c/seed! 42)
(def a (seq [_ :range [0 10]] (c/int 0 1000)))
(c/seed! 42)
(def b (seq [_ :range [0 10]] (c/int 0 1000)))
(assert (deep= a b) "same seed, same sequence")

(loop [_ :range [0 1000]]
  (def n (c/int 3 7))
  (assert (and (>= n 3) (<= n 7)) "int stays in range"))

(loop [_ :range [0 1000]]
  (def f (c/float))
  (assert (and (>= f 0) (< f 1)) "float in [0, 1)"))

(assert (= :en (c/locale)) "default locale")
(c/with-locale "fr"
  (assert (= :fr (c/locale)) "with-locale takes a string too"))
(def [ok err] (protect (c/with-locale :xx (c/locale))))
(assert (and (not ok) (string/find "unknown locale xx" err)) "unknown locale is an error")
(assert (= :en (c/locale)) "with-locale restores")
(assert (not (first (protect (c/defs :nope :nope)))) "missing data raises")
(assert (deep= @[:en :fr] (c/available-locales)) "available locales")

(assert (deep= @[3 3 3] (seq [_ :range [0 3]] (c/int 2.5 3.9))) "int rounds bounds inward")
(assert (not (first (protect (c/int 5 1)))) "empty range raises")
