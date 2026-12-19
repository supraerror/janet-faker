(import ../faker/core)
(import ../faker/person)

(core/seed! 11)
(def female (get-in (core/defs :person :first-name) [:female]))
(loop [_ :range [0 100]]
  (assert (index-of (person/first-name :gender :female) female) "female first name"))
(def nonbinary (get-in (core/defs :person :first-name) [:nonbinary]))
(loop [_ :range [0 100]]
  (assert (index-of (person/first-name :gender :nonbinary) nonbinary) "nonbinary first name"))
(assert (index-of (person/prefix :gender :nonbinary) ["Mx." "Dr."]) "nonbinary prefix")
(assert (string? (person/last-name)) "last name")
(def first-names (mapcat identity (values (core/defs :person :first-name))))
(loop [_ :range [0 200]]
  (def [f l] (string/split " " (person/full-name) 0 2))
  (assert (index-of f first-names) "full name starts with a first name")
  (assert (index-of l (core/defs :person :last-name)) "full name ends with a last name"))
(assert (string? (person/prefix :gender :male)) "prefix")
(assert (string? (person/suffix)) "suffix")
(assert (index-of (person/gender) [:female :male :nonbinary]) "gender")

(assert (= 3 (length (string/split " " (person/job-title)))) "job title has 3 words")
(assert (string? (person/zodiac-sign)) "zodiac")

(core/with-locale :fr
  (def fr-last (core/defs :person :last-name))
  (loop [_ :range [0 50]]
    (assert (index-of (person/last-name) fr-last) "french last name"))
  (def types (core/defs :person :job-type))
  (loop [g :in [:female :male :nonbinary]
         _ :range [0 30]]
    (def title (person/job-title :gender g))
    (assert (some |(string/has-prefix? (string $ " ") title) (types g)) "fr job title agrees")))
(core/with-locale :fr
  (assert (string? (person/suffix)) "empty fr list falls back to en"))

(assert (index-of (person/pronouns :gender :nonbinary)
                  ["they/them" "xe/xem" "ze/zir" "she/they" "he/they" "any pronouns"]) "pronouns")
(assert (string? (person/pronouns)) "pronouns without gender")
(core/with-locale :fr
  (assert (index-of (person/pronouns :gender :nonbinary)
                    ["iel" "ael" "elle/iel" "il/iel" "tous pronoms"]) "fr pronouns"))

(core/with-locale :fr
  (def fr-first (mapcat identity (values (core/defs :person :first-name))))
  (loop [_ :range [0 200]]
    (def [f l] (string/split " " (person/full-name) 0 2))
    (assert (index-of f fr-first) "fr full name starts with a first name")
    (assert (index-of l (core/defs :person :last-name)) "fr full name ends with a last name")))

(def [ok err] (protect (person/first-name :gender :nonbinay)))
(assert (and (not ok) (string/find "unknown gender :nonbinay" err)) "typo in gender gets a clear error")
