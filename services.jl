# This file contains the functions to launch services for the phd dissertation project.

using Pkg
Pkg.activate(@__DIR__) # Activates the directory where the script lives
Pkg.instantiate()      # Installs any missing dependencies

precompile 
#precompile(YAML.load_file)
# the main constants to use for the operations of this script to the SurrealDB database.

using YAML


# the default configuration file path for the project.
const _DEFAULT_CONFIG_FILE_PATH::String = "./config.yml"



const _FILE_ERROR_TYPE_ERROR::String = "FileError"

# These are the configuration variables for the services to be used in the project.


# This function launches the surrealdb service for the given service type.
function launch_surrealdb_service(service_type::String)::Bool

    _internal_bash_script = """
    #!/bin/bash
    set -x 
    PATH=\$PATH:/home/romxero/Documents/code/phd_research_project/surrealdb-linux-amd64-v2.0.0-beta.12
    MY_PORT=$(service_type["port"])
    MY_DB_NAME=$(service_type["database"])
    LOG_FILE_NAME="surreal_init_$(service_type["model_name"]).log"
    SLEEP_TIME=10
    pushd /tmp
    surreal start --host $(service_type["host"]) --port $MY_PORT --user $(service_type["user"]) --pass $(service_type["pass"]) --namespace $(service_type["namespace"]) --database $MY_DB_NAME > $LOG_FILE_NAME 2>&1
    sleep $SLEEP_TIME
    return true
    """
    _script_file_name = "launch_surrealdb_service_$(service_type["model_name"]).sh";
    io = open(_script_file_name, "w");
    write(io, _internal_bash_script);
    close(io);

    return true

end




function parse_and_return_yaml_config(config_file_path::String)::Dict{String, Any}

    try
        if isempty(config_file_path)
            throw(ErrorException(_FILE_ERROR_TYPE_ERROR))
       
        else
            _config_dict::Dict{String, Any} = YAML.load_file(config_file_path)
        end

        return _config_dict
    catch e
        if isa(e, ErrorException) && e.msg == _FILE_ERROR_TYPE_ERROR
            throw(ErrorException(_FILE_ERROR_TYPE_ERROR))
        end
    end

end