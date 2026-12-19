(import ./locales/en)
(import ./locales/fr)

(def- locales {:en en/locale :fr fr/locale})

(defdyn *faker-rng* "Random generator of the current fiber, see seed! and with-seed.")

(defn- rng []
  (or (dyn *faker-rng*)
      (setdyn *faker-rng* (math/rng (os/cryptorand 8)))))

(defn seed!
  "Seed the generator of the current fiber (and of the fibers it spawns
  afterwards) so that every following call is reproducible.
  Without argument, reseed from the OS entropy source. Returns the seed."
  [&opt seed]
  (setdyn *faker-rng* (math/rng (or seed (os/cryptorand 8))))
  seed)

(defmacro with-seed
  "Evaluate body with its own generator seeded with seed. Values drawn in
  body are reproducible whatever other fibers do, and the outer generator
  is left untouched."
  [seed & body]
  ~(with-dyns [,*faker-rng* (,math/rng ,seed)] ,;body))

(defn float
  "Random float in [0, 1)."
  []
  (math/rng-uniform (rng)))

(defn int
  "Random integer between lo and hi, both included."
  [lo hi]
  (def lo (math/ceil lo))
  (def hi (math/floor hi))
  (when (> lo hi) (errorf "faker: no integer between %v and %v" lo hi))
  (def span (+ 1 (- hi lo)))
  # math/rng-int only takes 32 bit limits
  (if (< span 0x7fffffff)
    (+ lo (math/rng-int (rng) span))
    # float scaling keeps 53 bits of resolution, enough up to math/int-max
    (+ lo (math/floor (* (math/rng-uniform (rng)) span)))))

(defdyn *faker-locale* "Current locale keyword, :en by default.")

(defn locale
  "Current locale keyword."
  []
  (dyn *faker-locale* :en))

(defn available-locales
  "Locale keywords that have data, e.g. @[:en :fr]."
  []
  (sorted (keys locales)))

(defn- check-locale [loc]
  (def k (keyword loc))
  (unless (locales k)
    (errorf "faker: unknown locale %s, available: %s"
            (string loc) (string/join (map string (available-locales)) " ")))
  k)

(defn set-locale!
  "Set the locale (:fr or \"fr\") for the current fiber and the fibers it spawns."
  [loc]
  (setdyn *faker-locale* (check-locale loc)))

(defmacro with-locale
  "Evaluate body with loc as the current locale."
  [loc & body]
  ~(with-dyns [,*faker-locale* (,check-locale ,loc)] ,;body))

(defn own-defs
  "Locale data of the current locale only, without fallback."
  [section key]
  (get-in locales [(locale) section key]))

(defn defs
  "Locale data at section/key, e.g. (defs :person :last-name).
  Falls back to :en when the current locale lacks the entry or it is empty."
  [section key]
  (def own (own-defs section key))
  (or (unless (empty? (or own [])) own)
      (get-in locales [:en section key])
      (errorf "faker: no locale data for %s.%s" section key)))
