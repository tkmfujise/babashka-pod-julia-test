#!/usr/bin/env bb

(require '[babashka.pods :as pods])
(pods/load-pod "./pod_julia.jl")

(require '[pod.julia.test :as julia])


(println (julia/execute! "sin.([0, π/2, 2π/3])"))

(try (julia/exit) (catch Exception _ nil))
