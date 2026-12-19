# Command line front end, used by bin/faker.
(import ./init :as faker)

(def- usage
  ``usage: faker <module.function> [-n count] [--seed n] [--locale en|fr]
       faker --template "{{person.first-name}} {{person.last-name}}"

examples:
  faker person.full-name -n 3
  faker internet.email --seed 42 --locale fr``)

(defn run
  "Run the CLI with args (without the program name). Returns an exit code."
  [args]
  (var count 1)
  (var template nil)
  (var i 0)
  (label res
    (while (< i (length args))
      (def a (args i))
      (def v (get args (inc i)))
      (when (and (index-of a ["-n" "--seed" "--locale" "--template"]) (nil? v))
        (eprint "faker: " a " needs a value")
        (return res 1))
      (case a
        "-n" (do
               (set count (scan-number v))
               (unless (and (int? count) (pos? count)) (return res (do (eprint usage) 1)))
               (++ i))
        "--seed" (do (faker/seed! (or (scan-number v) v)) (++ i))
        "--locale" (do
                     (def [ok err] (protect (faker/set-locale! v)))
                     (unless ok (eprint err) (return res 1))
                     (++ i))
        "--template" (do (set template v) (++ i))
        "-h" (return res (do (print usage) 0))
        "--help" (return res (do (print usage) 0))
        (set template (string "{{" a "}}")))
      (++ i))
    (unless template (eprint usage) (return res 1))
    (def [ok err] (protect (repeat count (print (faker/fake template)))))
    (if ok 0 (do (eprint "faker: " err) 1))))
