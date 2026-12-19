# Every public binding of the library carries a docstring.
(def env (require "../faker"))

(def missing
  (seq [[sym b] :pairs env
        :when (symbol? sym)
        :when (table? b)
        :unless (b :private)
        :when (or (function? (b :value)) (b :macro))
        :unless (b :doc)]
    sym))
(assert (empty? missing) (string "undocumented: " (string/join (map string (sorted missing)) ", ")))
