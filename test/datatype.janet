(import ../faker/datatype)

(assert (= true (datatype/boolean :probability 1)) "always true")
(assert (= false (datatype/boolean :probability 0)) "always false")
(assert (boolean? (datatype/boolean)) "boolean")
