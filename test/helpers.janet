(import ../faker/core)
(import ../faker/helpers)

(core/seed! 1)
(def xs [:a :b :c :d])
(loop [_ :range [0 200]]
  (assert (index-of (helpers/array-element xs) xs) "array-element picks from xs"))

(def s (helpers/shuffle xs))
(assert (deep= (sorted s) (sorted (array/slice xs))) "shuffle keeps elements")

(def two (helpers/array-elements xs 2))
(assert (= 2 (length two)) "array-elements count")
(assert (= 2 (length (distinct two))) "array-elements distinct")

(def freq (frequencies (seq [_ :range [0 2000]]
                         (helpers/weighted-array-element [[9 :often] [1 :rare]]))))
(assert (> (freq :often) (* 5 (freq :rare))) "weights respected")

(assert (nil? (helpers/maybe (fn [] 1) :probability 0)) "maybe 0")
(assert (= 1 (helpers/maybe (fn [] 1) :probability 1)) "maybe 1")
(assert (= 4 (length (helpers/multiple (fn [] 1) :count 4))) "multiple")

(assert (peg/match ~(* "ID-" :d :d (range "AZ") -1) (helpers/replace-symbols "ID-##?")) "replace-symbols")
(assert (= "hello-world-42" (helpers/slugify "Hello World! 42")) "slugify")
(assert (= "Hello" (helpers/capitalize "hello")) "capitalize")
(assert (= "helene-francois" (helpers/slugify "Hélène François")) "slugify folds accents")
(assert (= 3 (helpers/luhn-check-digit "7992739871")) "luhn")

(defn coin [] (helpers/array-element [:heads :tails]))
(def two-unique [(helpers/unique coin) (helpers/unique coin)])
(assert (= 2 (length (distinct two-unique))) "unique values")
(assert (not (first (protect (helpers/unique coin :max-retries 20)))) "exhausted source raises")
(helpers/reset-unique! coin)
(assert (keyword? (helpers/unique coin)) "reset")
(helpers/reset-unique!)
(assert (keyword? (helpers/unique coin)) "reset all")
(assert (= "joao-lukasz-soren-ozil" (helpers/slugify "João Łukasz Søren Özil")) "more accents")
(assert (= "plain" (helpers/fold-accents "plain")) "ascii fast path")
(assert (= "" (helpers/capitalize "")) "capitalize empty")
(assert (not (first (protect (helpers/weighted-array-element [])))) "weighted empty raises")
