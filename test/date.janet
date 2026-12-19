(import ../faker/core)
(import ../faker/date)

(core/seed! 99)
(def ref 1767225600) # 2026-01-01T00:00:00Z
(loop [_ :range [0 200]]
  (def p (date/past :ref ref))
  (assert (and (< p ref) (> p (- ref (* 366 86400)))) "past within a year")
  (def f (date/future :years 2 :ref ref))
  (assert (and (> f ref) (< f (+ ref (* 731 86400)))) "future within 2 years")
  (def b (date/between :from 100 :to 200))
  (assert (<= 100 b 200) "between")
  (assert (< (- ref 86400) (date/recent :ref ref) ref) "recent")
  (assert (< ref (date/soon :days 3 :ref ref) (+ ref (* 3 86400))) "soon"))

(assert (= "2026-01-01T00:00:00Z" (date/iso ref)) "iso")
(assert (string? (date/month)) "month")
(core/with-locale :fr
  (assert (index-of (date/weekday) ["dimanche" "lundi" "mardi" "mercredi" "jeudi" "vendredi" "samedi"]) "fr weekday"))

(defn age [t] (/ (- ref t) (* 365.25 86400)))
(loop [_ :range [0 200]]
  (def a (age (date/birthdate :min-age 20 :max-age 30 :ref ref)))
  (assert (and (>= a 20) (< a 31)) "birthdate age"))
(assert (number? (date/anytime)) "anytime")
