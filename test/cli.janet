(import ../faker/cli)

(defn run [& args]
  (def out @"")
  (def err @"")
  (def code (with-dyns [:out out :err err] (cli/run args)))
  [code (string out) (string err)])

(def [code out] (run "person.first-name" "-n" "3" "--seed" "42"))
(assert (= 0 code) "exit 0")
(assert (= 3 (length (string/split "\n" (string/trimr out)))) "three lines")
(def [_ again] (run "person.first-name" "-n" "3" "--seed" "42"))
(assert (= out again) "--seed is reproducible")

(def [code out] (run "--template" "{{person.last-name}} & co"))
(assert (and (= 0 code) (string/has-suffix? " & co\n" out)) "template")

(def [code _ err] (run "nope.nope"))
(assert (and (= 1 code) (string/find "unknown generator" err)) "unknown generator")
(assert (= 1 (first (run))) "no args is an error")
(assert (= 0 (first (run "--help"))) "help")
(assert (= 1 (first (run "word.noun" "--locale"))) "option without value")
(assert (= 1 (first (run "word.noun" "-n" "lots"))) "non numeric count")
(def [code _ err] (run "word.noun" "--locale" "fe"))
(assert (and (= 1 code) (string/find "unknown locale fe" err)) "locale typo is an error")
(assert (= 0 (first (run "word.noun" "--locale" "fr"))) "known locale")
(assert (= 1 (first (run "word.noun" "-n" "-1"))) "negative count")
(assert (= 1 (first (run "word.noun" "-n" "2.5"))) "decimal count")
