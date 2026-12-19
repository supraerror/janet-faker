(import ./core)
(import ./helpers)

(def- genders [:female :male :nonbinary])

(defn- pick-gender [gender]
  (when gender
    (assert (index-of gender genders)
            (string/format "person: unknown gender %q, expected :female, :male or :nonbinary" gender)))
  (or gender (helpers/array-element genders)))

(defn gender
  "Random gender keyword: :female, :male or :nonbinary."
  []
  (pick-gender nil))

(defn first-name
  "Random first name. :gender :female, :male or :nonbinary."
  [&named gender]
  (helpers/array-element (get (core/defs :person :first-name) (pick-gender gender))))

(defn last-name
  "Random last name."
  []
  (helpers/array-element (core/defs :person :last-name)))

(defn full-name
  "First and last name. :gender as in first-name."
  [&named gender]
  (string (first-name :gender gender) " " (last-name)))

(defn prefix
  "Name prefix such as Mr. or Dr."
  [&named gender]
  (helpers/array-element (get (core/defs :person :prefix) (pick-gender gender))))

(defn pronouns
  "Pronouns, e.g. she/her, they/them (iel in French). :gender as in first-name."
  [&named gender]
  (helpers/array-element (get (core/defs :person :pronouns) (pick-gender gender))))

(defn suffix
  "Name suffix such as Jr. or PhD."
  []
  (helpers/array-element (core/defs :person :suffix)))

(defn- by-gender
  # some locales split a list by gender (French job titles agree with it)
  [key gender]
  (def d (core/defs :person key))
  (helpers/array-element (if (dictionary? d) (d (pick-gender gender)) d)))

(defn job-descriptor
  "Random job descriptor, e.g. Senior. :gender for languages where it agrees."
  [&named gender]
  (by-gender :job-descriptor gender))

(defn job-area "Random job area, e.g. Marketing." []
  (helpers/array-element (core/defs :person :job-area)))

(defn job-type
  "Random job type, e.g. Engineer. :gender as in job-descriptor."
  [&named gender]
  (by-gender :job-type gender))

(defn job-title
  "Random job title, e.g. Senior Marketing Engineer (Ingénieure Marketing Senior
  in French). :gender makes the words agree."
  [&named gender]
  (def g (pick-gender gender))
  (def parts {:descriptor (job-descriptor :gender g)
              :area (job-area)
              :type (job-type :gender g)})
  (string/join (map parts (core/defs :person :job-title-order)) " "))

(defn zodiac-sign "Random zodiac sign." []
  (helpers/array-element (core/defs :person :zodiac-sign)))
