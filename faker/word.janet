(import ./core)
(import ./helpers)

(defn- from [key] (helpers/array-element (core/defs :word key)))

(defn adjective "Random English adjective." [] (from :adjective))
(defn adverb "Random English adverb." [] (from :adverb))
(defn noun "Random English noun." [] (from :noun))
(defn verb "Random English verb." [] (from :verb))
(defn conjunction "Random conjunction." [] (from :conjunction))
(defn interjection "Random interjection." [] (from :interjection))
(defn preposition "Random preposition." [] (from :preposition))

(defn sample
  "Random word of any kind."
  []
  ((helpers/array-element [adjective adverb noun verb conjunction interjection preposition])))

(defn words
  "count random words (default 1 to 3) joined by spaces."
  [&opt count]
  (string/join (seq [_ :range [0 (or count (core/int 1 3))]] (sample)) " "))
