# Dates are epoch seconds (UTC), like os/time. Use date/iso to format.
(import ./core)
(import ./helpers)

(def- day 86400)
(def- year (* 365.25 day))

(defn- now [ref] (or ref (os/time)))

(defn between
  "Random time between from and to (epoch seconds)."
  [&named from to]
  (assert (and from to) "date/between: :from and :to are required")
  (core/int (min from to) (max from to)))

(defn past
  "Random time within the last :years (default 1) before :ref (default now)."
  [&named years ref]
  (def r (now ref))
  (between :from (- r (math/floor (* (or years 1) year))) :to (- r 1)))

(defn future
  "Random time within the next :years (default 1) after :ref (default now)."
  [&named years ref]
  (def r (now ref))
  (between :from (+ r 1) :to (+ r (math/floor (* (or years 1) year)))))

(defn recent
  "Random time within the last :days (default 1)."
  [&named days ref]
  (def r (now ref))
  (between :from (- r (* (or days 1) day)) :to (- r 1)))

(defn soon
  "Random time within the next :days (default 1)."
  [&named days ref]
  (def r (now ref))
  (between :from (+ r 1) :to (+ r (* (or days 1) day))))

(defn iso
  "Format epoch seconds as an ISO 8601 UTC string."
  [t]
  (def d (os/date t))
  (string/format "%04d-%02d-%02dT%02d:%02d:%02dZ"
                 (d :year) (inc (d :month)) (inc (d :month-day))
                 (d :hours) (d :minutes) (d :seconds)))

(defn month
  "Random month name. :abbreviated for the short form."
  [&named abbreviated]
  (helpers/array-element (core/defs :date (if abbreviated :month-abbr :month))))

(defn weekday
  "Random weekday name. :abbreviated for the short form."
  [&named abbreviated]
  (helpers/array-element (core/defs :date (if abbreviated :weekday-abbr :weekday))))

(defn birthdate
  "Random birth date for an age between :min-age (18) and :max-age (80)."
  [&named min-age max-age ref]
  (def r (now ref))
  (between :from (- r (math/floor (* (inc (or max-age 80)) year)))
           :to (- r (math/ceil (* (or min-age 18) year)))))

(defn anytime
  "Random time within 100 years around :ref."
  [&named ref]
  (def r (now ref))
  (between :from (- r (math/floor (* 100 year))) :to (+ r (math/floor (* 100 year)))))
