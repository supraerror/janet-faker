(import ./core :prefix "" :export true)
(import ./number :export true)
(import ./helpers :export true)
(import ./datatype :export true)
(import ./string :export true)
(import ./person :export true)
(import ./lorem :export true)
(import ./word :export true)
(import ./internet :export true)
(import ./location :export true)
(import ./phone :export true)
(import ./date :export true)
(import ./company :export true)
(import ./color :export true)
(import ./finance :export true)
(import ./commerce :export true)
(import ./image :export true)
(import ./git :export true)
(import ./system :export true)

(def- env (curenv))

(defn- call-generator [name]
  (def trimmed (string/trim name))
  # only module.function: a bare core name like seed! would change the generator
  (def f (when (string/find "." trimmed)
           (get-in env [(symbol (string/replace "." "/" trimmed)) :value])))
  (unless (function? f) (errorf "faker/fake: unknown generator %s" name))
  (string (f)))

(def- template-grammar
  (peg/compile ~(% (any (+ (/ (* "{{" (<- (to "}}")) "}}") ,call-generator)
                           (<- (some (if-not "{{" 1)))
                           (<- 1))))))

(defn fake
  "Fill a template: each {{module.function}} is replaced by a fresh value.
  (fake \"{{person.first-name}} {{person.last-name}}\")"
  [template]
  (first (peg/match template-grammar template)))
