#!/usr/bin/env julia --startup-file=no --banner=no --project=@__DIR__

using BEncode
using JSON


NAMESPACE = "pod.julia.test"
VARS = ["execute!", "exit"]


logger = open("log/debug.log", "a")
terminating = false


function debug(str::Any)
    println(logger, str)
    flush(logger)
end


function delete_namespace(str::String)
    prefix = NAMESPACE * "/"
    if startswith(str, prefix)
        len = length(str)
        str[length(prefix)+1:len]
    else
        str
    end
end


function terminate()
    close(logger)
    exit()
end


function perform(var::String, args::Array)
    if var == "execute!"
        eval(args[1] |> Meta.parse)
    elseif var == "exit"
        terminate()
    end
end


function handle_message(msg::Dict)
    if msg["op"] == "describe"
        Dict(
            "format" => "json",
            "namespaces" => [
                Dict(
                    "name" => "pod.julia.test",
                    "vars" => map(var -> Dict("name" => var), VARS)
                )
            ]
        )
    elseif msg["op"] == "invoke"
        var  = delete_namespace(msg["var"])
        args = JSON.parse(msg["args"]) 
        args = ifelse(isnothing(args), [], args)
        Dict(
            "id"     => msg["id"],
            "value"  => perform(var, args) |> json,
            "status" => ["done"],
        )
    else
        Dict("err" => "Unknown op: $(msg["op"])")
    end
end


try
    while true
        buffer  = readavailable(stdin)
        isempty(buffer) && break
        message = bdecode(buffer |> String |> chomp)
        debug(message)
        result  = handle_message(message) |> bencode
        debug(result)
        write(stdout, result)
        terminating && terminate()
    end
catch e
    if isa(e, InterruptException)
        terminate()
    else
        rethrow(e)
    end
end

