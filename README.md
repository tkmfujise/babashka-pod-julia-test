# babashka-pod-julia-test

This is a simple example of executing Julia code using [Babashka pods](https://github.com/babashka/pods/tree/master).

## Usage

```clojure
(require '[babashka.pods :as pods])
(pods/load-pod "./pod_julia.jl")

(require '[pod.julia.test :as julia])

(julia/execute! "sin.([0, π/2, 2π/3])") ; => [0.0 1.0 0.8660254037844387]

;; Exiting to avoid error
(try (julia/exit) (catch Exception _ nil))
```
