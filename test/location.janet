(import ../faker/core)
(import ../faker/location)

(core/seed! 33)
(loop [_ :range [0 50]]
  (assert (not (empty? (location/city))) "city")
  (assert (peg/match ~(* :d+ " " (some (+ :a " ")) -1) (location/street-address)) "street address")
  (assert (peg/match ~(* (5 :d) (? (* "-" (4 :d))) -1) (location/zip-code)) "zip code"))
(assert (string/find " Apt. " (string (location/street-address :use-full-address true) " Apt. ")) "full address")
(each f [location/state location/state-abbr location/country location/direction]
  (assert (string? (f)) "plain lists"))

(loop [_ :range [0 100]]
  (assert (<= -90 (location/latitude) 90) "latitude")
  (assert (<= -180 (location/longitude) 180) "longitude")
  (assert (<= 10 (location/latitude :min 10 :max 20) 20) "latitude bounds"))
(def [la lo] (location/nearby-gps-coordinate [50.85 4.35] :radius 1))
(assert (and (< (math/abs (- la 50.85)) 0.01) (< (math/abs (- lo 4.35)) 0.01)) "nearby")

(core/with-locale :fr
  (def fr-cities (core/defs :location :city-name))
  (loop [_ :range [0 30]]
    (assert (index-of (location/city) fr-cities) "fr cities come from the list")
    (assert (peg/match ~(* :d+ " " (+ "Rue" "Avenue" "Boulevard" "Place" "Allée" "Impasse" "Chemin" "Quai") " ")
                       (location/street-address)) "fr street address")
    (assert (peg/match ~(* (5 :d) -1) (location/zip-code)) "fr zip")))

(defn km [[la1 lo1] [la2 lo2]]
  # haversine distance
  (def r (/ math/pi 180))
  (def a (+ (math/pow (math/sin (/ (* r (- la2 la1)) 2)) 2)
            (* (math/cos (* r la1)) (math/cos (* r la2))
               (math/pow (math/sin (/ (* r (- lo2 lo1)) 2)) 2))))
  (* 2 6371 (math/asin (math/sqrt a))))
(each origin [[50.85 4.35] [64.1 -21.9] [-33.9 151.2] [0 0]]
  (loop [_ :range [0 300]]
    (assert (<= (km origin (location/nearby-gps-coordinate origin :radius 5)) 5.05) "within radius")))
(loop [_ :range [0 300]]
  (def [la _] (location/nearby-gps-coordinate [89.99 0] :radius 20))
  (assert (<= -90 la 90) "latitude stays valid at the pole")
  (def [_ lo] (location/nearby-gps-coordinate [10 179.99] :radius 20))
  (assert (and (>= lo -180) (< lo 180)) "longitude wraps at the antimeridian"))
