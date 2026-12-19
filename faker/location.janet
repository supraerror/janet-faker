(import ./core)
(import ./helpers)
(import ./person)

(defn- from [key] (helpers/array-element (core/defs :location key)))

(defn- own? [key]
  # true when the current locale defines a non empty list itself
  (not (empty? (or (core/own-defs :location key) []))))

(defn city
  "Random city name."
  []
  (case (if (own? :city-suffix) (core/int 0 2) 0)
    0 (from :city-name)
    1 (string (from :city-prefix) " " (person/first-name) (from :city-suffix))
    (string (person/last-name) (from :city-suffix))))

(defn street
  "Random street name."
  []
  (if (own? :street-prefix)
    (string (from :street-prefix) " " (person/first-name) " " (person/last-name))
    (string (person/last-name) " " (from :street-suffix))))

(defn building-number "Random building number." []
  (helpers/replace-symbols (from :building-number)))

(defn secondary-address "Apartment or suite." []
  (helpers/replace-symbols (from :secondary-address)))

(defn street-address
  "Number and street. :use-full-address appends a secondary address."
  [&named use-full-address]
  (def base (string (building-number) " " (street)))
  (if use-full-address (string base " " (secondary-address)) base))

(defn zip-code "Random zip code." []
  (helpers/replace-symbols (from :zip-code)))

(defn state "Random state or region." [] (from :state))
(defn state-abbr "Random state abbreviation." [] (from :state-abbr))
(defn country "Random country name." [] (from :country))
(defn direction "Random cardinal or ordinal direction." [] (from :direction))

(defn latitude
  "Random latitude. :min -90, :max 90, :precision 4 decimals by default."
  [&named min max precision]
  (def p (math/pow 10 (or precision 4)))
  (def lo (or min -90))
  (def hi (or max 90))
  (/ (math/round (* p (+ lo (* (core/float) (- hi lo))))) p))

(defn longitude
  "Random longitude. :min -180, :max 180, :precision 4 decimals by default."
  [&named min max precision]
  (latitude :min (or min -180) :max (or max 180) :precision precision))

(defn nearby-gps-coordinate
  "[lat lon] at most radius km (default 10) from origin [lat lon].
  Latitude stays in [-90, 90] and longitude wraps into [-180, 180)."
  [origin &named radius]
  (def [lat lon] origin)
  (def km-per-degree 111.32)
  # sqrt keeps the points evenly spread over the disc, not packed at the center
  (def d (* (or radius 10) (math/sqrt (core/float))))
  (def angle (* 2 math/pi (core/float)))
  (def dlat (/ (* d (math/cos angle)) km-per-degree))
  # a degree of longitude shrinks with latitude; avoid dividing by 0 at the poles
  (def dlon (/ (* d (math/sin angle))
               (* km-per-degree (max 1e-6 (math/cos (* lat (/ math/pi 180)))))))
  [(max -90 (min 90 (+ lat dlat)))
   (- (mod (+ lon dlon 180) 360) 180)])
