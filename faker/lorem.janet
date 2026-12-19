(import ./core)
(import ./helpers)

(defn word
  "Random lorem word."
  []
  (helpers/array-element (core/defs :lorem :word)))

(defn words
  "count lorem words joined by spaces (default 3)."
  [&opt count]
  (string/join (seq [_ :range [0 (or count 3)]] (word)) " "))

(defn sentence
  "Capitalized sentence of word-count words (default 3 to 10), ending with a dot."
  [&opt word-count]
  (string (helpers/capitalize (words (or word-count (core/int 3 10)))) "."))

(defn sentences
  "count sentences (default 2 to 6) joined by sep (default a space)."
  [&opt count sep]
  (string/join (seq [_ :range [0 (or count (core/int 2 6))]] (sentence)) (or sep " ")))

(defn paragraph
  "Paragraph of sentence-count sentences (default 3)."
  [&opt sentence-count]
  (sentences (or sentence-count 3)))

(defn paragraphs
  "count paragraphs (default 3) joined by sep (default a newline)."
  [&opt count sep]
  (string/join (seq [_ :range [0 (or count 3)]] (paragraph)) (or sep "\n")))

(defn slug
  "Dash separated lorem words (default 3)."
  [&opt count]
  (string/join (seq [_ :range [0 (or count 3)]] (word)) "-"))

(defn lines
  "line-count sentences (default 1 to 5) separated by newlines."
  [&opt line-count]
  (sentences (or line-count (core/int 1 5)) "\n"))
